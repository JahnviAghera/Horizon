import 'dart:convert';
import 'package:app_horizon/models/horizon_app_state.dart';
import 'package:app_horizon/models/onboarding_flow_data.dart';
import 'package:app_horizon/services/wearable_service.dart';
import 'package:app_horizon/services/widget_bridge_service.dart';
import 'package:app_horizon/widgets/horizon_background.dart';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

/// Immutable record of the user's required legal acceptances and optional research opt-in.
class HorizonConsentState {
  final bool termsAccepted;
  final bool privacyAccepted;
  final bool researchOptIn;
  final DateTime? consentedAt;

  const HorizonConsentState({
    this.termsAccepted = false,
    this.privacyAccepted = false,
    this.researchOptIn = false,
    this.consentedAt,
  });

  bool get hasRequiredAcceptance => termsAccepted && privacyAccepted;
}

/// Community leaderboard row returned by `get_opted_in_leaderboard`.
class LeaderboardEntry {
  final int rank;
  final String alias;
  final int totalMinutes;
  final int totalSessions;
  final bool isMe;

  const LeaderboardEntry({
    required this.rank,
    required this.alias,
    required this.totalMinutes,
    required this.totalSessions,
    required this.isMe,
  });
}

/// Real user progress, calibration metrics, and research-grade session deltas.
class HorizonUserProgress {
  final String displayName;
  final String email;
  final String referralCode;
  final bool leaderboardOptIn;
  final String leaderboardAlias;
  final int totalSessions;
  final int totalBreaths;
  final int totalMinutes;
  final int todayMinutes;
  final int streakDays;
  final int? lungScore;
  final double? exhaleSeconds;
  final List<DateTime> sessionDates;
  final List<int> stressDeltas;
  final List<double> exhaleHistory;

  const HorizonUserProgress({
    this.displayName = 'Horizon Member',
    this.email = '',
    this.referralCode = '',
    this.leaderboardOptIn = false,
    this.leaderboardAlias = '',
    this.totalSessions = 0,
    this.totalBreaths = 0,
    this.totalMinutes = 0,
    this.todayMinutes = 0,
    this.streakDays = 0,
    this.lungScore,
    this.exhaleSeconds,
    this.sessionDates = const [],
    this.stressDeltas = const [],
    this.exhaleHistory = const [],
  });

  /// Level scales linearly from accumulated breathing minutes (20 min per level).
  int get level => 1 + (totalMinutes ~/ 20);

  /// Minutes required per level milestone.
  int get levelGoalMinutes => 20;

  /// Remainder minutes inside the active level.
  int get minutesIntoCurrentLevel => totalMinutes % 20;

  /// Average pre-to-post session stress reduction across rated sessions.
  double? get averageStressReduction {
    if (stressDeltas.isEmpty) return null;
    final sum = stressDeltas.reduce((a, b) => a + b);
    return sum / stressDeltas.length;
  }

  HorizonUserProgress copyWith({
    String? displayName,
    String? email,
    String? referralCode,
    bool? leaderboardOptIn,
    String? leaderboardAlias,
    int? totalSessions,
    int? totalBreaths,
    int? totalMinutes,
    int? todayMinutes,
    int? streakDays,
    int? lungScore,
    double? exhaleSeconds,
    List<DateTime>? sessionDates,
    List<int>? stressDeltas,
    List<double>? exhaleHistory,
  }) {
    return HorizonUserProgress(
      displayName: displayName ?? this.displayName,
      email: email ?? this.email,
      referralCode: referralCode ?? this.referralCode,
      leaderboardOptIn: leaderboardOptIn ?? this.leaderboardOptIn,
      leaderboardAlias: leaderboardAlias ?? this.leaderboardAlias,
      totalSessions: totalSessions ?? this.totalSessions,
      totalBreaths: totalBreaths ?? this.totalBreaths,
      totalMinutes: totalMinutes ?? this.totalMinutes,
      todayMinutes: todayMinutes ?? this.todayMinutes,
      streakDays: streakDays ?? this.streakDays,
      lungScore: lungScore ?? this.lungScore,
      exhaleSeconds: exhaleSeconds ?? this.exhaleSeconds,
      sessionDates: sessionDates ?? this.sessionDates,
      stressDeltas: stressDeltas ?? this.stressDeltas,
      exhaleHistory: exhaleHistory ?? this.exhaleHistory,
    );
  }
}

/// Offline-first production Supabase repository with persistent sync queue.
///
/// Configure credentials at build/run time with:
/// `flutter run --dart-define=SUPABASE_URL=... --dart-define=SUPABASE_ANON_KEY=...`
///
/// Every user write updates local state & OS widgets immediately (0ms UI latency)
/// and enqueues an idempotent sync job into `SharedPreferences` so the app runs
/// smoothly with or without internet connectivity.
class HorizonSupabaseService {
  HorizonSupabaseService._();

  static final HorizonSupabaseService instance = HorizonSupabaseService._();

  static const String _supabaseUrl = String.fromEnvironment(
    'SUPABASE_URL',
    defaultValue: 'https://wyuyhcuucslruazybahj.supabase.co',
  );
  static const String _supabaseAnonKey = String.fromEnvironment(
    'SUPABASE_ANON_KEY',
  );

  static const String _localStateKey = 'horizon_local_user_state_v1';
  static const String _syncQueueKey = 'horizon_sync_queue_v1';

  bool _supabaseReady = false;
  bool _flushing = false;
  HorizonUserProgress _progress = const HorizonUserProgress();
  HorizonConsentState _consent = const HorizonConsentState();
  HorizonCustomization _customization = const HorizonCustomization();
  List<ReminderItem> _reminders = const [];
  final Set<String> _favoriteExercises = {};
  final Set<String> _favoriteClasses = {};
  final List<Map<String, dynamic>> _pendingQueue = [];

  bool get isConfigured => _supabaseReady;
  int get pendingSyncCount => _pendingQueue.length;
  User? get currentUser =>
      _supabaseReady ? Supabase.instance.client.auth.currentUser : null;

  HorizonUserProgress get progress => _progress;
  HorizonConsentState get consent => _consent;
  HorizonCustomization get customization => _customization;
  List<ReminderItem> get reminders => List.unmodifiable(_reminders);
  Set<String> get favoriteExercises => Set.unmodifiable(_favoriteExercises);
  Set<String> get favoriteClasses => Set.unmodifiable(_favoriteClasses);

  /// Initializes Supabase (when `SUPABASE_ANON_KEY` is supplied) and loads local state.
  Future<void> initialize() async {
    await _loadLocalState();
    if (_supabaseAnonKey.isNotEmpty && !_supabaseReady) {
      try {
        await Supabase.initialize(
          url: _supabaseUrl,
          publishableKey: _supabaseAnonKey,
        );
        _supabaseReady = true;
        await flushPendingSyncQueue();
        await refreshFromRemote();
      } catch (e) {
        debugPrint('HorizonSupabaseService init skipped: $e');
      }
    }
    await _syncNativeWidgets();
  }

  /// Flushes any queued offline mutations to Supabase Postgres in FIFO order.
  Future<void> flushPendingSyncQueue() async {
    final user = currentUser;
    if (!_supabaseReady || user == null || _flushing || _pendingQueue.isEmpty) {
      return;
    }

    _flushing = true;
    try {
      final client = Supabase.instance.client;
      while (_pendingQueue.isNotEmpty) {
        final job = _pendingQueue.first;
        final kind = job['kind'] as String;
        final payload = Map<String, dynamic>.from(job['payload'] as Map);

        switch (kind) {
          case 'upsert_consent':
            await client.from('user_consents').upsert({
              ...payload,
              'user_id': user.id,
            });
          case 'insert_lung_test':
            await client.from('lung_tests').insert({
              ...payload,
              'user_id': user.id,
            });
          case 'insert_session':
            await client.from('breathing_sessions').insert({
              ...payload,
              'user_id': user.id,
            });
            await client.from('suite_activities').insert({
              'user_id': user.id,
              'app_id': 'horizon_breath',
              'activity_kind': payload['exercise_title'],
              'duration_seconds': payload['duration_seconds'],
            });
          case 'update_profile':
            await client.from('profiles').upsert({
              ...payload,
              'id': user.id,
            });
          case 'insert_wearable':
            await client.from('wearable_biometrics').insert({
              ...payload,
              'user_id': user.id,
            });
        }

        _pendingQueue.removeAt(0);
        await _saveQueue();
      }
    } catch (e) {
      debugPrint('Sync queue paused (offline or transient): $e');
    } finally {
      _flushing = false;
    }
  }

  Future<void> _enqueueOrSync(String kind, Map<String, dynamic> payload) async {
    _pendingQueue.add({'kind': kind, 'payload': payload});
    await _saveQueue();
    await flushPendingSyncQueue();
  }

  /// Persists required Terms/Privacy acceptance and optional Research Opt-In.
  Future<void> saveConsent(HorizonConsentState state) async {
    _consent = state;
    await _saveLocalState();
    await _enqueueOrSync('upsert_consent', {
      'terms_accepted': state.termsAccepted,
      'privacy_accepted': state.privacyAccepted,
      'research_opt_in': state.researchOptIn,
      'terms_version': '1.0',
      'privacy_version': '1.0',
      'research_protocol_version': '1.0',
      'consented_at': DateTime.now().toUtc().toIso8601String(),
      'withdrawn_at':
          state.researchOptIn ? null : DateTime.now().toUtc().toIso8601String(),
    });
  }

  /// Authenticates an existing user via Supabase Auth or saves local profile when offline.
  Future<void> signInWithEmail({
    required String email,
    required String password,
  }) async {
    if (_supabaseReady) {
      await Supabase.instance.client.auth.signInWithPassword(
        email: email.trim(),
        password: password,
      );
      await flushPendingSyncQueue();
      await refreshFromRemote();
      await sendTransactionalEmail(
        template: 'confirm_signup',
        to: email.trim(),
        data: {'displayName': _nameFromEmail(email)},
      );
    } else {
      _progress = _progress.copyWith(
        email: email.trim(),
        displayName: _nameFromEmail(email),
        referralCode: _ensureLocalReferralCode(),
      );
      await _saveLocalState();
    }
  }

  /// Registers a new user account via Supabase Auth or saves local profile when offline.
  Future<void> signUpWithEmail({
    required String email,
    required String password,
    OnboardingFlowData? flowData,
  }) async {
    if (_supabaseReady) {
      await Supabase.instance.client.auth.signUp(
        email: email.trim(),
        password: password,
      );
      await saveConsent(_consent);
      if (flowData != null) {
        await saveOnboardingCalibration(flowData);
      }
      await flushPendingSyncQueue();
      await refreshFromRemote();
      await sendTransactionalEmail(
        template: 'confirm_signup',
        to: email.trim(),
        data: {'displayName': _nameFromEmail(email)},
      );
    } else {
      _progress = _progress.copyWith(
        email: email.trim(),
        displayName: _nameFromEmail(email),
        referralCode: _ensureLocalReferralCode(),
      );
      if (flowData != null) {
        await saveOnboardingCalibration(flowData);
      } else {
        await _saveLocalState();
      }
    }
  }

  /// Sends a password reset email when Supabase Auth is active.
  Future<void> sendPasswordReset(String email) async {
    if (_supabaseReady && email.trim().isNotEmpty) {
      await Supabase.instance.client.auth.resetPasswordForEmail(email.trim());
    }
  }

  /// Invokes the `send-email` Supabase Edge Function for HTML transactional emails.
  Future<bool> sendTransactionalEmail({
    required String template,
    required String to,
    Map<String, dynamic> data = const {},
  }) async {
    if (!_supabaseReady || currentUser == null) return false;
    try {
      final resp = await Supabase.instance.client.functions.invoke(
        'send-email',
        body: {'template': template, 'to': to, 'data': data},
      );
      return resp.status >= 200 && resp.status < 300;
    } catch (_) {
      return false;
    }
  }

  /// Saves onboarding goals, reminder preference, and initial lung calibration.
  Future<void> saveOnboardingCalibration(OnboardingFlowData flowData) async {
    final score = flowData.optedOutLungTest ? null : flowData.lungScore;
    final exhale = flowData.optedOutLungTest ? null : flowData.exhaleSeconds;
    final updatedExhales = List<double>.from(_progress.exhaleHistory);
    if (exhale != null) {
      updatedExhales.add(exhale);
    }

    _progress = _progress.copyWith(
      lungScore: score ?? _progress.lungScore,
      exhaleSeconds: exhale ?? _progress.exhaleSeconds,
      exhaleHistory: updatedExhales,
      referralCode: _ensureLocalReferralCode(),
    );

    if (flowData.notificationsAllowed && _reminders.isEmpty) {
      _reminders = [
        ReminderItem(
          label: flowData.reminderTime,
          icon: ReminderItem.iconForLabel(flowData.reminderTime),
          timeLabel: flowData.reminderTime == 'Morning'
              ? '9:00 AM'
              : (flowData.reminderTime == 'Afternoon' ? '2:30 PM' : '9:30 PM'),
        ),
      ];
    }

    await _saveLocalState();
    await _syncNativeWidgets();

    await _enqueueOrSync('update_profile', {
      'goals': flowData.goals.toList(),
      'preferred_window': flowData.reminderTime,
      'notifications_enabled': flowData.notificationsAllowed,
      'subscription_tier': flowData.annualPlanSelected ? 'annual' : 'monthly',
    });

    if (!flowData.optedOutLungTest) {
      await _enqueueOrSync('insert_lung_test', {
        'exhale_seconds': flowData.exhaleSeconds,
        'lung_score': flowData.lungScore,
        'opted_out': false,
        'baseline_type': 'onboarding',
        'device_platform': defaultTargetPlatform.name,
        'timezone_offset_minutes': DateTime.now().timeZoneOffset.inMinutes,
        'is_valid_sample': flowData.exhaleSeconds >= 0.6,
      });
    }
  }

  /// Records a completed breathing session offline-first and syncs to Supabase + widgets.
  Future<void> recordCompletedSession({
    required String title,
    required int durationSeconds,
    required int targetDurationSeconds,
    required int breathsCount,
    int inhaleSeconds = 4,
    int exhaleSeconds = 6,
    int? preStressRating,
    int? postStressRating,
    String sessionType = 'timed',
  }) async {
    final now = DateTime.now();
    final addedMinutes = (durationSeconds / 60).round().clamp(1, 180);
    final updatedDates = List<DateTime>.from(_progress.sessionDates)..add(now);
    final updatedDeltas = List<int>.from(_progress.stressDeltas);
    if (preStressRating != null && postStressRating != null) {
      updatedDeltas.add(preStressRating - postStressRating);
    }

    final completionRatio =
        (durationSeconds / targetDurationSeconds.clamp(1, 7200))
            .clamp(0.0, 1.0);
    final adherenceStatus = completionRatio >= 0.85 ? 'completed' : 'partial';

    _progress = _progress.copyWith(
      totalSessions: _progress.totalSessions + 1,
      totalBreaths: _progress.totalBreaths + breathsCount,
      totalMinutes: _progress.totalMinutes + addedMinutes,
      todayMinutes: _progress.todayMinutes + addedMinutes,
      streakDays: _calculateStreak(updatedDates),
      sessionDates: updatedDates,
      stressDeltas: updatedDeltas,
    );

    await _saveLocalState();
    await _syncNativeWidgets();

    await _enqueueOrSync('insert_session', {
      'exercise_title': title,
      'session_type': sessionType,
      'target_duration_seconds': targetDurationSeconds,
      'duration_seconds': durationSeconds,
      'completion_ratio': double.parse(completionRatio.toStringAsFixed(3)),
      'adherence_status': adherenceStatus,
      'breaths_count': breathsCount,
      'inhale_seconds': inhaleSeconds,
      'exhale_seconds': exhaleSeconds,
      'pre_stress_rating': preStressRating,
      'post_stress_rating': postStressRating,
      'timezone_offset_minutes': now.timeZoneOffset.inMinutes,
    });
  }

  /// Queues a wearable watch biometric sample (HR, HRV, Respiratory Rate, SpO2).
  Future<void> recordWearableSample(WearableSample sample) async {
    await _enqueueOrSync('insert_wearable', {
      'source_provider': sample.sourceProvider,
      'device_name': sample.deviceName,
      'heart_rate_bpm': sample.heartRateBpm,
      'hrv_rmssd_ms': sample.hrvRmssdMs,
      'respiratory_rate_rpm': sample.respiratoryRateRpm,
      'spo2_percent': sample.spo2Percent,
      'sampled_at': sample.sampledAt.toUtc().toIso8601String(),
    });
  }

  /// Saves customization settings and theme mode offline-first + syncs native widgets.
  Future<void> saveCustomization(HorizonCustomization config) async {
    _customization = config;
    await _saveLocalState();
    await _syncNativeWidgets();
    await _enqueueOrSync('update_profile', {
      'theme_mode': horizonThemeNotifier.value.name,
      'soundscape': config.soundscape,
      'inhale_exhale_tone': config.tone,
      'vibration_enabled': config.vibration,
      'voice_guide': config.voiceGuide,
    });
  }

  /// Saves opt-in leaderboard visibility & alias.
  Future<void> updateLeaderboardOptIn({
    required bool optIn,
    required String alias,
  }) async {
    _progress = _progress.copyWith(
      leaderboardOptIn: optIn,
      leaderboardAlias: alias.trim(),
    );
    await _saveLocalState();
    await _enqueueOrSync('update_profile', {
      'leaderboard_opt_in': optIn,
      'leaderboard_alias': alias.trim(),
    });
  }

  /// Fetches opted-in leaderboard rankings from Supabase RPC (or local entry when offline).
  Future<List<LeaderboardEntry>> fetchOptedInLeaderboard() async {
    final user = currentUser;
    if (_supabaseReady && user != null) {
      try {
        final rows = await Supabase.instance.client
            .rpc('get_opted_in_leaderboard', params: {'p_limit': 25})
            as List<dynamic>?;
        if (rows != null) {
          return rows.map((row) {
            final map = row as Map<String, dynamic>;
            return LeaderboardEntry(
              rank: (map['rank_position'] as num).toInt(),
              alias: map['alias'] as String,
              totalMinutes: (map['total_minutes'] as num).toInt(),
              totalSessions: (map['total_sessions'] as num).toInt(),
              isMe: map['is_me'] as bool? ?? false,
            );
          }).toList();
        }
      } catch (_) {
        // Fall through to local self-entry when offline.
      }
    }

    if (!_progress.leaderboardOptIn) return const [];
    return [
      LeaderboardEntry(
        rank: 1,
        alias: _progress.leaderboardAlias.isNotEmpty
            ? _progress.leaderboardAlias
            : _progress.displayName,
        totalMinutes: _progress.totalMinutes,
        totalSessions: _progress.totalSessions,
        isMe: true,
      ),
    ];
  }

  /// Redeems another member's referral code via Supabase RPC.
  Future<bool> redeemReferralCode(String code) async {
    if (!_supabaseReady || currentUser == null) return false;
    try {
      final result = await Supabase.instance.client.rpc(
        'redeem_referral_code',
        params: {'p_code': code.trim()},
      );
      return result == true;
    } catch (_) {
      return false;
    }
  }

  /// Replaces saved reminders and refreshes native widgets.
  Future<void> saveReminders(List<ReminderItem> items) async {
    _reminders = List<ReminderItem>.from(items);
    await _saveLocalState();
    await _syncNativeWidgets();

    final user = currentUser;
    if (_supabaseReady && user != null) {
      try {
        final client = Supabase.instance.client;
        await client.from('reminders').delete().eq('user_id', user.id);
        if (items.isNotEmpty) {
          await client.from('reminders').insert(
                items
                    .map(
                      (r) => {
                        'user_id': user.id,
                        'label': r.label,
                        'time_of_day': _toSqlTime(r.timeLabel),
                        'frequency': r.frequency,
                        'is_automatic': r.automatic,
                      },
                    )
                    .toList(),
              );
        }
      } catch (_) {
        // Retained locally when offline.
      }
    }
  }

  /// Toggles an exercise or guided class favorite locally and in Supabase.
  Future<void> toggleFavorite({
    required String kind,
    required String title,
  }) async {
    final target = kind == 'exercise' ? _favoriteExercises : _favoriteClasses;
    final added = !target.remove(title);
    if (added) {
      target.add(title);
    }
    await _saveLocalState();

    final user = currentUser;
    if (_supabaseReady && user != null) {
      try {
        final client = Supabase.instance.client;
        if (added) {
          await client.from('favorites').upsert({
            'user_id': user.id,
            'item_kind': kind,
            'item_title': title,
          });
        } else {
          await client
              .from('favorites')
              .delete()
              .eq('user_id', user.id)
              .eq('item_kind', kind)
              .eq('item_title', title);
        }
      } catch (_) {
        // Retained locally when offline.
      }
    }
  }

  /// Refreshes profile & aggregated progress from Supabase Postgres via RPC.
  Future<void> refreshFromRemote() async {
    final user = currentUser;
    if (!_supabaseReady || user == null) return;

    final client = Supabase.instance.client;
    final profile = await client
        .from('profiles')
        .select('referral_code, leaderboard_opt_in, leaderboard_alias')
        .eq('id', user.id)
        .maybeSingle();

    final summary = await client.rpc('get_user_progress_summary')
        as Map<String, dynamic>?;
    if (summary != null) {
      final rawDates = (summary['session_dates'] as List<dynamic>? ?? [])
          .map((d) => DateTime.tryParse(d.toString()))
          .whereType<DateTime>()
          .toList();

      _progress = _progress.copyWith(
        email: user.email ?? _progress.email,
        displayName: _nameFromEmail(user.email ?? ''),
        referralCode: (profile?['referral_code'] as String?) ??
            _ensureLocalReferralCode(),
        leaderboardOptIn: profile?['leaderboard_opt_in'] as bool? ?? false,
        leaderboardAlias: (profile?['leaderboard_alias'] as String?) ?? '',
        totalSessions: (summary['total_sessions'] as num?)?.toInt() ?? 0,
        totalBreaths: (summary['total_breaths'] as num?)?.toInt() ?? 0,
        totalMinutes: (summary['total_minutes'] as num?)?.toInt() ?? 0,
        todayMinutes: (summary['today_minutes'] as num?)?.toInt() ?? 0,
        lungScore: (summary['latest_lung_score'] as num?)?.toInt(),
        exhaleSeconds:
            (summary['latest_exhale_seconds'] as num?)?.toDouble(),
        streakDays: _calculateStreak(rawDates),
        sessionDates: rawDates,
      );
      await _saveLocalState();
      await _syncNativeWidgets();
    }
  }

  /// Deletes the current user's cloud rows (via RPC) and clears local state.
  Future<void> deleteAccountAndClearLocal() async {
    final user = currentUser;
    if (_supabaseReady && user != null) {
      await Supabase.instance.client.rpc('delete_my_account_data');
      await Supabase.instance.client.auth.signOut();
    }
    _progress = const HorizonUserProgress();
    _consent = const HorizonConsentState();
    _customization = const HorizonCustomization();
    _reminders = const [];
    _favoriteExercises.clear();
    _favoriteClasses.clear();
    _pendingQueue.clear();
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_localStateKey);
    await prefs.remove(_syncQueueKey);
    await _syncNativeWidgets();
  }

  String _ensureLocalReferralCode() {
    if (_progress.referralCode.isNotEmpty) return _progress.referralCode;
    return 'HRZ${DateTime.now().millisecondsSinceEpoch.toRadixString(36).toUpperCase().substring(0, 5)}';
  }

  Future<void> _syncNativeWidgets() {
    return HorizonWidgetBridge.syncMetrics(
      breathScore: _progress.lungScore ?? 0,
      streakDays: _progress.streakDays,
      todayMinutes: _progress.todayMinutes,
      dailyGoalMinutes: 5,
      nextReminder:
          _reminders.isNotEmpty ? _reminders.first.timeLabel : 'Not set',
      themeMode: horizonThemeNotifier.value.name,
    );
  }

  Future<void> _loadLocalState() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final queueRaw = prefs.getString(_syncQueueKey);
      if (queueRaw != null) {
        final list = jsonDecode(queueRaw) as List<dynamic>;
        _pendingQueue
          ..clear()
          ..addAll(list.map((e) => Map<String, dynamic>.from(e as Map)));
      }

      final raw = prefs.getString(_localStateKey);
      if (raw == null) return;
      final map = jsonDecode(raw) as Map<String, dynamic>;
      final dates = (map['sessionDates'] as List<dynamic>? ?? [])
          .map((e) => DateTime.tryParse(e.toString()))
          .whereType<DateTime>()
          .toList();
      _progress = HorizonUserProgress(
        displayName: (map['displayName'] as String?) ?? 'Horizon Member',
        email: (map['email'] as String?) ?? '',
        referralCode: (map['referralCode'] as String?) ?? '',
        leaderboardOptIn: map['leaderboardOptIn'] as bool? ?? false,
        leaderboardAlias: (map['leaderboardAlias'] as String?) ?? '',
        totalSessions: (map['totalSessions'] as num?)?.toInt() ?? 0,
        totalBreaths: (map['totalBreaths'] as num?)?.toInt() ?? 0,
        totalMinutes: (map['totalMinutes'] as num?)?.toInt() ?? 0,
        todayMinutes: (map['todayMinutes'] as num?)?.toInt() ?? 0,
        streakDays: _calculateStreak(dates),
        lungScore: (map['lungScore'] as num?)?.toInt(),
        exhaleSeconds: (map['exhaleSeconds'] as num?)?.toDouble(),
        sessionDates: dates,
        stressDeltas: List<int>.from(map['stressDeltas'] as List? ?? []),
        exhaleHistory: (map['exhaleHistory'] as List? ?? [])
            .map((e) => (e as num).toDouble())
            .toList(),
      );
      _consent = HorizonConsentState(
        termsAccepted: map['termsAccepted'] as bool? ?? false,
        privacyAccepted: map['privacyAccepted'] as bool? ?? false,
        researchOptIn: map['researchOptIn'] as bool? ?? false,
      );
      _favoriteExercises
        ..clear()
        ..addAll(List<String>.from(map['favoriteExercises'] as List? ?? []));
      _favoriteClasses
        ..clear()
        ..addAll(List<String>.from(map['favoriteClasses'] as List? ?? []));
    } catch (_) {
      // Corrupt or unavailable local preferences should not block startup.
    }
  }

  Future<void> _saveLocalState() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(
        _localStateKey,
        jsonEncode({
          'displayName': _progress.displayName,
          'email': _progress.email,
          'referralCode': _progress.referralCode,
          'leaderboardOptIn': _progress.leaderboardOptIn,
          'leaderboardAlias': _progress.leaderboardAlias,
          'totalSessions': _progress.totalSessions,
          'totalBreaths': _progress.totalBreaths,
          'totalMinutes': _progress.totalMinutes,
          'todayMinutes': _progress.todayMinutes,
          'lungScore': _progress.lungScore,
          'exhaleSeconds': _progress.exhaleSeconds,
          'sessionDates':
              _progress.sessionDates.map((d) => d.toIso8601String()).toList(),
          'stressDeltas': _progress.stressDeltas,
          'exhaleHistory': _progress.exhaleHistory,
          'termsAccepted': _consent.termsAccepted,
          'privacyAccepted': _consent.privacyAccepted,
          'researchOptIn': _consent.researchOptIn,
          'favoriteExercises': _favoriteExercises.toList(),
          'favoriteClasses': _favoriteClasses.toList(),
        }),
      );
    } catch (_) {
      // Ignore persistence errors during ephemeral widget tests.
    }
  }

  Future<void> _saveQueue() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_syncQueueKey, jsonEncode(_pendingQueue));
    } catch (_) {
      // Ignore during ephemeral widget tests.
    }
  }

  static int _calculateStreak(List<DateTime> dates) {
    if (dates.isEmpty) return 0;
    final daySet =
        dates.map((d) => DateTime(d.year, d.month, d.day)).toSet();
    final today = DateTime.now();
    var cursor = DateTime(today.year, today.month, today.day);
    if (!daySet.contains(cursor)) {
      cursor = cursor.subtract(const Duration(days: 1));
    }
    var streak = 0;
    while (daySet.contains(cursor)) {
      streak++;
      cursor = cursor.subtract(const Duration(days: 1));
    }
    return streak;
  }

  static String _nameFromEmail(String email) {
    final prefix = email.split('@').first.trim();
    if (prefix.isEmpty) return 'Horizon Member';
    return prefix[0].toUpperCase() + prefix.substring(1);
  }

  static String _toSqlTime(String label) {
    if (label.contains('2:30 PM')) return '14:30:00';
    if (label.contains('9:30 PM')) return '21:30:00';
    return '09:00:00';
  }
}
