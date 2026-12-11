import 'dart:math' as math;
import 'package:app_horizon/models/horizon_app_state.dart';
import 'package:app_horizon/models/onboarding_flow_data.dart';
import 'package:app_horizon/screens/achievements_and_streak_screens.dart';
import 'package:app_horizon/screens/breathing_exercises_screen.dart';
import 'package:app_horizon/screens/breathing_session_screen.dart';
import 'package:app_horizon/screens/class_collection_screen.dart';
import 'package:app_horizon/screens/customization_sheet.dart';
import 'package:app_horizon/screens/exercise_detail_screen.dart';
import 'package:app_horizon/screens/favorites_sheet.dart';
import 'package:app_horizon/screens/guided_audio_player_screen.dart';
import 'package:app_horizon/screens/insights_and_widgets_screens.dart';
import 'package:app_horizon/screens/referral_leaderboard_screen.dart';
import 'package:app_horizon/screens/reminders_sheet.dart';
import 'package:app_horizon/screens/settings_screens.dart';
import 'package:app_horizon/screens/wind_down_screens.dart';
import 'package:app_horizon/services/supabase_service.dart';
import 'package:app_horizon/widgets/horizon_background.dart';
import 'package:app_horizon/widgets/horizon_lucide_icons.dart';
import 'package:flutter/material.dart';
import 'package:lucide_icons/lucide_icons.dart';

/// Screen 13 of the flow: Main Horizon practice app (`Home`, `Discover`, `You`).
class PracticeHomeScreen extends StatefulWidget {
  final OnboardingFlowData flowData;
  final bool isReturningUser;

  const PracticeHomeScreen({
    super.key,
    this.flowData = const OnboardingFlowData(),
    this.isReturningUser = false,
  });

  @override
  State<PracticeHomeScreen> createState() => _PracticeHomeScreenState();
}

class _PracticeHomeScreenState extends State<PracticeHomeScreen> {
  static const List<String> _techniques = ['Coherent', 'Box Breath', '4-7-8'];

  int _selectedTab = 0; // 0: Home, 1: Discover, 2: You
  int _selectedMinutes = 5;
  int _techniqueIndex = 0;

  final Set<String> _favoriteExercises = {};
  final Set<String> _favoriteClasses = {};
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';

  HorizonCustomization _customization = const HorizonCustomization();
  List<ReminderItem> _reminders = const [];

  @override
  void initState() {
    super.initState();
    final service = HorizonSupabaseService.instance;
    _favoriteExercises.addAll(service.favoriteExercises);
    _favoriteClasses.addAll(service.favoriteClasses);
    _customization = service.customization;
    _reminders = List<ReminderItem>.from(service.reminders);

    if (widget.flowData.notificationsAllowed && _reminders.isEmpty) {
      _reminders = [
        ReminderItem(
          label: widget.flowData.reminderTime,
          icon: ReminderItem.iconForLabel(widget.flowData.reminderTime),
          timeLabel: '9:00 AM',
        ),
      ];
    }
  }

  HorizonUserProgress get _progress => HorizonSupabaseService.instance.progress;

  bool get _hasSessionToday {
    final now = DateTime.now();
    return _progress.sessionDates.any(
      (d) => d.year == now.year && d.month == now.month && d.day == now.day,
    );
  }

  String _initialsFromName(String name) {
    final parts = name
        .trim()
        .split(RegExp(r'\s+'))
        .where((p) => p.isNotEmpty)
        .toList();
    if (parts.isEmpty) return 'H';
    if (parts.length == 1) return parts.first[0].toUpperCase();
    return '${parts.first[0]}${parts.last[0]}'.toUpperCase();
  }

  /// Resolves either a standard Lucide icon or a custom Lucide-matched [HorizonLucideIcon].
  static Widget _moodIconForLabel(String label, {double size = 14}) {
    switch (label) {
      case 'Calm':
      case 'Anxiety Ease':
      case 'Stress Relief':
        return HorizonLucideIcon(
          HorizonCustomGlyph.calmRelief,
          size: size,
          color: Colors.white,
        );
      case 'Sleep':
        return Icon(LucideIcons.moon, size: size, color: Colors.white);
      case 'Fall Asleep':
        return HorizonLucideIcon(
          HorizonCustomGlyph.sleepyFace,
          size: size,
          color: Colors.white,
        );
      case 'Awake':
        return Icon(LucideIcons.sun, size: size, color: Colors.white);
      case 'Balance':
        return HorizonLucideIcon(
          HorizonCustomGlyph.balanceScale,
          size: size,
          color: Colors.white,
        );
      case 'Energize':
        return Icon(
          LucideIcons.zap,
          size: size,
          color: HorizonColors.accentAmber,
        );
      case 'Pain Relief':
        return Icon(
          LucideIcons.heartPulse,
          size: size,
          color: HorizonColors.accentPink,
        );
      default:
        return HorizonLucideIcon(
          HorizonCustomGlyph.breathWave,
          size: size,
          color: Colors.white,
        );
    }
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _launchSession({
    int? minutes,
    int? techIndex,
    int inhale = 4,
    int exhale = 6,
  }) async {
    final sessionMinutes = minutes ?? _selectedMinutes;
    final sessionTech = techIndex ?? _techniqueIndex;
    final completed = await Navigator.push<bool>(
      context,
      MaterialPageRoute(
        builder: (_) => BreathingSessionScreen(
          minutes: sessionMinutes,
          inhaleSeconds: inhale,
          exhaleSeconds: exhale,
          currentStreak: _progress.streakDays,
          totalSessions: _progress.totalSessions,
          title: _techniques[sessionTech],
        ),
      ),
    );
    if (!mounted) return;
    if (completed == true) {
      setState(() {});
    }
  }

  Future<void> _openCustomization() async {
    final updated = await showCustomizationSheet(
      context,
      current: _customization,
    );
    if (updated != null && mounted) {
      setState(() => _customization = updated);
      await HorizonSupabaseService.instance.saveCustomization(updated);
    }
  }

  Future<void> _openReminders() async {
    final updated = await showRemindersSheet(context, current: _reminders);
    if (updated != null && mounted) {
      setState(() => _reminders = updated);
      await HorizonSupabaseService.instance.saveReminders(updated);
    }
  }

  Future<void> _openFavorites() async {
    await showFavoritesSheet(
      context,
      favoriteExercises: _favoriteExercises,
      favoriteClasses: _favoriteClasses,
      onAddExercise: _openBreathingExercises,
      onAddClass: () => setState(() => _selectedTab = 1),
      onOpenExercise: _openExerciseByTitle,
      onOpenClass: _openGuidedClass,
    );
  }

  Future<void> _openBreathingExercises() async {
    final result = await Navigator.push<Object?>(
      context,
      MaterialPageRoute(
        builder: (_) => BreathingExercisesScreen(
          initialFavorites: _favoriteExercises,
        ),
      ),
    );
    if (!mounted) return;
    if (result is Set<String>) {
      setState(() {
        _favoriteExercises
          ..clear()
          ..addAll(result);
      });
    } else if (result is BreathingExerciseItem) {
      _openExerciseDetail(result);
    }
  }

  void _openExerciseByTitle(String title) {
    final item = kBreathingExercises.firstWhere(
      (e) => e.title.toLowerCase() == title.toLowerCase(),
      orElse: () => BreathingExerciseItem(title: title),
    );
    _openExerciseDetail(item);
  }

  Future<void> _openExerciseDetail(BreathingExerciseItem item) async {
    final res = await Navigator.push<({bool favorited, bool completed})>(
      context,
      MaterialPageRoute(
        builder: (_) => ExerciseDetailScreen(
          exercise: item,
          initiallyFavorited: _favoriteExercises.contains(item.title),
          currentStreak: _progress.streakDays,
          totalSessions: _progress.totalSessions,
          onOpenCustomization: _openCustomization,
        ),
      ),
    );
    if (!mounted || res == null) return;
    setState(() {
      if (res.favorited) {
        _favoriteExercises.add(item.title);
      } else {
        _favoriteExercises.remove(item.title);
      }
    });
    if (res.favorited != HorizonSupabaseService.instance.favoriteExercises.contains(item.title)) {
      await HorizonSupabaseService.instance
          .toggleFavorite(kind: 'exercise', title: item.title);
    }
  }

  Future<void> _openClassCollection() async {
    final updated = await Navigator.push<Set<String>>(
      context,
      MaterialPageRoute(
        builder: (_) => ClassCollectionScreen(
          favoriteClasses: _favoriteClasses,
        ),
      ),
    );
    if (!mounted || updated == null) return;
    setState(() {
      _favoriteClasses
        ..clear()
        ..addAll(updated);
    });
  }

  Future<void> _openGuidedClass(GuidedClassItem item) async {
    final fav = await Navigator.push<bool>(
      context,
      MaterialPageRoute(
        builder: (_) => GuidedAudioPlayerScreen(
          item: item,
          initiallyFavorited: _favoriteClasses.contains(item.title),
        ),
      ),
    );
    if (!mounted || fav == null) return;
    setState(() {
      if (fav) {
        _favoriteClasses.add(item.title);
      } else {
        _favoriteClasses.remove(item.title);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return HorizonBackground(
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 10, 20, 14),
          child: Column(
            children: [
              // Top bar
              Row(
                children: [
                  if (_selectedTab == 2)
                    _TopCircleIconButton(
                      icon: Icons.menu_rounded,
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => SettingsScreen(
                              customization: _customization,
                              reminders: _reminders,
                              onCustomizationChanged: (c) =>
                                  setState(() => _customization = c),
                              onRemindersChanged: (r) =>
                                  setState(() => _reminders = r),
                            ),
                          ),
                        );
                      },
                    )
                  else
                    GestureDetector(
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => StreakShareScreen(
                              streakDays: _progress.streakDays,
                            ),
                          ),
                        );
                      },
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 6,
                        ),
                        decoration: BoxDecoration(
                          color: HorizonColors.cardFill.withValues(alpha: 0.85),
                          borderRadius: BorderRadius.circular(999),
                          border: Border.all(
                            color: Colors.white.withValues(alpha: 0.14),
                          ),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(
                              LucideIcons.flame,
                              color: HorizonColors.accentAmber,
                              size: 16,
                            ),
                            const SizedBox(width: 4),
                            Text(
                              '${_progress.streakDays}',
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 12.5,
                                fontFamily: 'Inter',
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  const Spacer(),
                  const HorizonLogo(),
                  const Spacer(),
                  _TopCircleIconButton(
                    icon: Icons.notifications_none_rounded,
                    onTap: _openReminders,
                  ),
                  const SizedBox(width: 8),
                  _TopCircleIconButton(
                    icon: Icons.favorite_border_rounded,
                    onTap: _openFavorites,
                  ),
                ],
              ),

              Expanded(
                child: switch (_selectedTab) {
                  0 => _buildHomeTab(),
                  1 => _buildDiscoverTab(),
                  _ => _buildYouTab(),
                },
              ),

              // Floating bottom pill navigation
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 8,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: const Color(0xFF151430).withValues(alpha: 0.94),
                  borderRadius: BorderRadius.circular(999),
                  border: Border.all(
                    color: Colors.white.withValues(alpha: 0.12),
                  ),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    _NavTabItem(
                      icon: Icons.radio_button_checked_rounded,
                      label: 'Home',
                      isSelected: _selectedTab == 0,
                      onTap: () => setState(() => _selectedTab = 0),
                    ),
                    _NavTabItem(
                      icon: Icons.search_rounded,
                      label: 'Discover',
                      isSelected: _selectedTab == 1,
                      onTap: () => setState(() => _selectedTab = 1),
                    ),
                    _NavTabItem(
                      icon: Icons.bar_chart_rounded,
                      label: 'You',
                      isSelected: _selectedTab == 2,
                      onTap: () => setState(() => _selectedTab = 2),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHomeTab() {
    final greeting = widget.isReturningUser
        ? 'Hello! Ease your stress with\neach breath. Let’s hit our daily\n5 minutes.'
        : 'Welcome to Horizon! Let’s\nquickly teach you the basics in\nless than 90 seconds. Just tap\nstart.';

    return LayoutBuilder(
      builder: (context, constraints) {
        return SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          child: Column(
            children: [
              SizedBox(
                height: constraints.maxHeight,
                child: Column(
                  children: [
                    if (widget.isReturningUser) ...[
                      const SizedBox(height: 12),
                      _WeeklyStreakBar(
                        todayCompleted: _hasSessionToday,
                        sessionDates: _progress.sessionDates,
                      ),
                    ],
                    const SizedBox(height: 18),
                    Text(
                      greeting,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 16.5,
                        fontFamily: 'Inter',
                        fontWeight: FontWeight.w600,
                        height: 1.38,
                        letterSpacing: -0.3,
                      ),
                    ),
                    const Spacer(),

                    // "Tap Start" badge (new user) + orb row
                    Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        if (!widget.isReturningUser)
                          Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 12,
                                  vertical: 5,
                                ),
                                decoration: BoxDecoration(
                                  color: const Color(0xFFD5EB78),
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: const Text(
                                  'Tap Start',
                                  style: TextStyle(
                                    color: Color(0xFF14152B),
                                    fontSize: 11,
                                    fontFamily: 'Inter',
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ),
                              Container(
                                width: 2,
                                height: 26,
                                color: const Color(0xFFD5EB78),
                              ),
                            ],
                          ),

                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            _SideCircleAction(
                              icon: Icons.graphic_eq_rounded,
                              onTap: _openCustomization,
                            ),
                            const SizedBox(width: 14),
                            SizedBox(
                              width: 194,
                              height: 194,
                              child: Stack(
                                alignment: Alignment.center,
                                children: [
                                  CustomPaint(
                                    size: const Size(192, 192),
                                    painter: _PracticeRingPainter(),
                                  ),
                                  GestureDetector(
                                    onTap: () => _launchSession(),
                                    child: Container(
                                      width: 118,
                                      height: 118,
                                      decoration: BoxDecoration(
                                        shape: BoxShape.circle,
                                        color: Colors.white,
                                        boxShadow: [
                                          BoxShadow(
                                            color: const Color(0xFFB7C4FF)
                                                .withValues(alpha: 0.42),
                                            blurRadius: 36,
                                            spreadRadius: 6,
                                          ),
                                        ],
                                      ),
                                      alignment: Alignment.center,
                                      child: const Text(
                                        'Start',
                                        style: TextStyle(
                                          color: Color(0xFF121329),
                                          fontSize: 16,
                                          fontFamily: 'Inter',
                                          fontWeight: FontWeight.w600,
                                          letterSpacing: -0.2,
                                        ),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(width: 14),
                            _SideCircleAction(
                              icon: Icons.tune_rounded,
                              onTap: _openCustomization,
                            ),
                          ],
                        ),
                      ],
                    ),

                    const Spacer(),

                    // Duration pill + tick ruler slider
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 5,
                      ),
                      decoration: BoxDecoration(
                        color: HorizonColors.cardFill,
                        borderRadius: BorderRadius.circular(999),
                        border: Border.all(
                          color: Colors.white.withValues(alpha: 0.16),
                        ),
                      ),
                      child: Text(
                        '$_selectedMinutes min',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 12.5,
                          fontFamily: 'Inter',
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                    const SizedBox(height: 10),
                    _DurationTickRuler(
                      selectedMinutes: _selectedMinutes,
                      onChanged: (minutes) =>
                          setState(() => _selectedMinutes = minutes),
                    ),
                    const SizedBox(height: 18),
                  ],
                ),
              ),

              // Recommended
              const Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  'Recommended',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 16,
                    fontFamily: 'Inter',
                    fontWeight: FontWeight.w600,
                    letterSpacing: -0.2,
                  ),
                ),
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: _RecommendedCard(
                      title: 'Wake Up',
                      durationLabel: '4 mins',
                      gradientColors: const [
                        Color(0xFFE7954E),
                        Color(0xFF473054),
                        Color(0xFF171530),
                      ],
                      onPlay: () => _startPreset(minutes: 4, techIndex: 1),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _RecommendedCard(
                      title: 'Calm Down',
                      durationLabel: '7 mins',
                      gradientColors: const [
                        Color(0xFFEA5FA9),
                        Color(0xFF532D72),
                        Color(0xFF171530),
                      ],
                      onPlay: () => _startPreset(minutes: 7, techIndex: 2),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 24),

              // Breathing Exercises
              _SectionHeader(
                title: 'Breathing Exercises',
                onViewAll: _openBreathingExercises,
              ),
              const SizedBox(height: 12),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final label in const [
                    'Calm',
                    'Sleep',
                    'Anxiety Ease',
                    'Awake',
                    'Balance',
                    'Energize',
                    'Pain Relief',
                    'Stress Relief',
                  ])
                    _ExercisePill(
                      iconWidget: _moodIconForLabel(label),
                      label: label,
                      onTap: () => _openExerciseByTitle(label),
                    ),
                ],
              ),
              const SizedBox(height: 24),

              // Based on your goals
              _SectionHeader(
                title: 'Based on your goals',
                onViewAll: _openBreathingExercises,
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: _GoalQuickCard(
                      iconWidget: _moodIconForLabel('Fall Asleep', size: 22),
                      title: 'Fall Asleep',
                      showDot: true,
                      isFavorite: _favoriteExercises.contains('Fall Asleep'),
                      onToggleFavorite: () {
                        setState(() {
                          if (!_favoriteExercises.remove('Fall Asleep')) {
                            _favoriteExercises.add('Fall Asleep');
                          }
                        });
                        HorizonSupabaseService.instance.toggleFavorite(
                          kind: 'exercise',
                          title: 'Fall Asleep',
                        );
                      },
                      onTap: () => _openExerciseByTitle('Fall Asleep'),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _GoalQuickCard(
                      iconWidget: _moodIconForLabel('4-7-8', size: 22),
                      title: '4-7-8',
                      isFavorite: _favoriteExercises.contains('4-7-8'),
                      onToggleFavorite: () {
                        setState(() {
                          if (!_favoriteExercises.remove('4-7-8')) {
                            _favoriteExercises.add('4-7-8');
                          }
                        });
                        HorizonSupabaseService.instance.toggleFavorite(
                          kind: 'exercise',
                          title: '4-7-8',
                        );
                      },
                      onTap: () => _openExerciseByTitle('4-7-8'),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 24),

              // Classes card
              _SectionHeader(
                title: 'Classes',
                onViewAll: _openClassCollection,
              ),
              const SizedBox(height: 12),
              _ClassBannerCard(
                title: 'Calming Body and Mind',
                subtitle: '21 Classes',
                onOpen: _openClassCollection,
              ),
              const SizedBox(height: 24),

              // Explore by Category
              const Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  'Explore by Category',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 16,
                    fontFamily: 'Inter',
                    fontWeight: FontWeight.w600,
                    letterSpacing: -0.2,
                  ),
                ),
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: _CategoryTile(
                      icon: Icons.nightlight_round,
                      label: 'Sleep',
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => const WindDownScreen(),
                          ),
                        );
                      },
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: _CategoryTile(
                      icon: Icons.waves_rounded,
                      label: 'Calm',
                      onTap: () => _openExerciseByTitle('Calm'),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: _CategoryTile(
                      icon: Icons.wb_sunny_outlined,
                      label: 'Awake',
                      onTap: () => _startPreset(minutes: 4, techIndex: 1),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 24),

              // This week summary cards
              const Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  'This week',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 16,
                    fontFamily: 'Inter',
                    fontWeight: FontWeight.w600,
                    letterSpacing: -0.2,
                  ),
                ),
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: _WeeklyStatCard(
                      label: 'STREAK',
                      value: '${_progress.streakDays}',
                      unit: 'DAYS',
                      gradientColors: const [
                        Color(0xFFEA934E),
                        Color(0xFFA73D2B),
                      ],
                      trailing: Icon(
                        LucideIcons.flame,
                        color: Colors.white.withValues(alpha: 0.9),
                        size: 30,
                      ),
                      onTap: () => setState(() => _selectedTab = 2),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _WeeklyStatCard(
                      label: 'BREATH SCORE',
                      value: '${_progress.lungScore ?? widget.flowData.lungScore}',
                      unit: '/100',
                      gradientColors: const [
                        Color(0xFF4267F6),
                        Color(0xFF1F2764),
                      ],
                      trailing: Container(
                        width: 34,
                        height: 34,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          gradient: RadialGradient(
                            colors: [
                              Colors.white.withValues(alpha: 0.9),
                              const Color(0xFF8FA6FF).withValues(alpha: 0.35),
                            ],
                          ),
                        ),
                      ),
                      onTap: () => setState(() => _selectedTab = 2),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 24),
            ],
          ),
        );
      },
    );
  }

  void _startPreset({required int minutes, required int techIndex}) {
    setState(() {
      _selectedMinutes = minutes;
      _techniqueIndex = techIndex;
    });
    _launchSession(minutes: minutes, techIndex: techIndex);
  }

  Widget _buildDiscoverTab() {
    final q = _searchQuery.trim().toLowerCase();
    final filteredExercises = q.isEmpty
        ? <BreathingExerciseItem>[]
        : kBreathingExercises
            .where((e) => e.title.toLowerCase().contains(q))
            .toList();
    final filteredClasses = q.isEmpty
        ? kGuidedClasses
        : kGuidedClasses
            .where(
              (c) =>
                  c.title.toLowerCase().contains(q) ||
                  c.coach.toLowerCase().contains(q) ||
                  q.contains('calm'),
            )
            .toList();

    return ListView(
      physics: const BouncingScrollPhysics(),
      padding: const EdgeInsets.symmetric(vertical: 14),
      children: [
        // Search bar
        TextField(
          controller: _searchController,
          onChanged: (v) => setState(() => _searchQuery = v),
          style: const TextStyle(color: Colors.white, fontFamily: 'Inter'),
          decoration: InputDecoration(
            hintText: 'Search',
            hintStyle: const TextStyle(color: HorizonColors.mutedText),
            prefixIcon: const Icon(
              Icons.search_rounded,
              color: HorizonColors.mutedText,
              size: 19,
            ),
            suffixIcon: _searchQuery.isNotEmpty
                ? IconButton(
                    onPressed: () {
                      _searchController.clear();
                      setState(() => _searchQuery = '');
                    },
                    icon: const Icon(
                      Icons.close_rounded,
                      color: HorizonColors.mutedText,
                      size: 17,
                    ),
                  )
                : null,
            filled: true,
            fillColor: HorizonColors.cardFill,
            contentPadding: const EdgeInsets.symmetric(vertical: 12),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(18),
              borderSide: BorderSide(
                color: Colors.white.withValues(alpha: 0.14),
              ),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(18),
              borderSide: const BorderSide(color: HorizonColors.accentBlue),
            ),
          ),
        ),
        const SizedBox(height: 18),

        _SectionHeader(
          title: 'Breathing Exercises',
          onViewAll: _openBreathingExercises,
        ),
        const SizedBox(height: 12),

        if (q.isEmpty) ...[
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final label in const [
                'Calm',
                'Sleep',
                'Anxiety Ease',
                'Awake',
                'Balance',
                'Energize',
              ])
                _ExercisePill(
                  iconWidget: _moodIconForLabel(label),
                  label: label,
                  onTap: () => _openExerciseByTitle(label),
                ),
            ],
          ),
          const SizedBox(height: 22),
          const Text(
            'Daily Classes',
            style: TextStyle(
              color: Colors.white,
              fontSize: 16,
              fontFamily: 'Inter',
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: _RecommendedCard(
                  title: 'Wake Up',
                  durationLabel: '4 mins',
                  gradientColors: const [
                    Color(0xFFE7954E),
                    Color(0xFF473054),
                    Color(0xFF171530),
                  ],
                  onPlay: () => _startPreset(minutes: 4, techIndex: 1),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _RecommendedCard(
                  title: 'Calm Down',
                  durationLabel: '7 mins',
                  gradientColors: const [
                    Color(0xFFEA5FA9),
                    Color(0xFF532D72),
                    Color(0xFF171530),
                  ],
                  onPlay: () => _startPreset(minutes: 7, techIndex: 2),
                ),
              ),
            ],
          ),
          const SizedBox(height: 22),
        ] else ...[
          Row(
            children: [
              for (final ex in (filteredExercises.isNotEmpty
                      ? filteredExercises
                      : kBreathingExercises.where(
                          (e) =>
                              e.title == 'Cool Down' ||
                              e.title == 'Lion’s Breath',
                        ))
                  .take(2))
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 4),
                    child: _GoalQuickCard(
                      title: ex.title,
                      isFavorite: _favoriteExercises.contains(ex.title),
                      onToggleFavorite: () => setState(() {
                        if (!_favoriteExercises.remove(ex.title)) {
                          _favoriteExercises.add(ex.title);
                        }
                      }),
                      onTap: () => _openExerciseDetail(ex),
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 20),
        ],

        const Text(
          'Guided Classes',
          style: TextStyle(
            color: Colors.white,
            fontSize: 16,
            fontFamily: 'Inter',
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 12),
        ...filteredClasses.map(
          (item) => Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: GuidedClassRowCard(
              item: item,
              onTap: () => _openGuidedClass(item),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildYouTab() {
    final progress = _progress;
    final score = progress.lungScore ?? widget.flowData.lungScore;
    final exhaleSecs = progress.exhaleSeconds ?? widget.flowData.exhaleSeconds;
    final exhaleText = exhaleSecs > 0 ? exhaleSecs.toStringAsFixed(1) : '--';
    final initials = _initialsFromName(progress.displayName);

    return ListView(
      physics: const BouncingScrollPhysics(),
      padding: const EdgeInsets.symmetric(vertical: 14),
      children: [
        // Profile summary header driven by real user metrics
        Row(
          children: [
            Stack(
              clipBehavior: Clip.none,
              children: [
                CircleAvatar(
                  radius: 22,
                  backgroundColor: const Color(0xFF3878F7),
                  child: Text(
                    initials,
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                Positioned(
                  right: -2,
                  bottom: -2,
                  child: Container(
                    width: 12,
                    height: 12,
                    decoration: BoxDecoration(
                      color: const Color(0xFF36B8EA),
                      shape: BoxShape.circle,
                      border: Border.all(color: HorizonColors.skyBottom, width: 2),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                    children: [
                      _MiniStatColumn(
                        value: '${progress.streakDays}',
                        label: 'Top Streak',
                        color: HorizonColors.accentAmber,
                      ),
                      _MiniStatColumn(
                        value: '${progress.totalBreaths}',
                        label: 'Breaths',
                        color: const Color(0xFF52E5A8),
                      ),
                      _MiniStatColumn(
                        value: '${progress.totalMinutes}',
                        label: 'Minutes',
                        color: HorizonColors.accentPink,
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  GestureDetector(
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => AchievementsScreen(
                            level: progress.level,
                            streakDays: progress.streakDays,
                          ),
                        ),
                      );
                    },
                    child: Container(
                      height: 22,
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.08),
                        borderRadius: BorderRadius.circular(999),
                      ),
                      child: Row(
                        children: [
                          Container(
                            padding:
                                const EdgeInsets.symmetric(horizontal: 12),
                            decoration: BoxDecoration(
                              color: HorizonColors.accentBlue,
                              borderRadius: BorderRadius.circular(999),
                            ),
                            alignment: Alignment.center,
                            child: Text(
                              'Level ${progress.level}',
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 10.5,
                                fontFamily: 'Inter',
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                          const Spacer(),
                          Padding(
                            padding: const EdgeInsets.only(right: 10),
                            child: Text(
                              '${progress.minutesIntoCurrentLevel}/${progress.levelGoalMinutes}m',
                              style: const TextStyle(
                                color: HorizonColors.mutedText,
                                fontSize: 10,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 18),

        // LUNG TEST + TODAY cards
        Row(
          children: [
            Expanded(
              child: GestureDetector(
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => LungHealthScreen(
                        score: score,
                        exhaleSeconds: exhaleSecs,
                      ),
                    ),
                  );
                },
                child: Container(
                  height: 84,
                  padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(18),
                    gradient: const LinearGradient(
                      colors: [Color(0xFF28CBD2), Color(0xFF0E6C80)],
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'LUNG TEST',
                        style: TextStyle(
                          color: Colors.white70,
                          fontSize: 9.5,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      Row(
                        children: [
                          Text(
                            exhaleText,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 26,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          const SizedBox(width: 4),
                          const Text(
                            'SEC',
                            style: TextStyle(
                              color: Colors.white70,
                              fontSize: 9,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Container(
                height: 84,
                padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(18),
                    gradient: const LinearGradient(
                      colors: [Color(0xFFE9A342), Color(0xFFB45A1C)],
                    ),
                  ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      'TODAY',
                      style: TextStyle(
                        color: Colors.white70,
                        fontSize: 9.5,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    Row(
                      children: [
                        Text(
                          '${progress.todayMinutes}',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 26,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(width: 4),
                        const Text(
                          'OF 5 MIN',
                          style: TextStyle(
                            color: Colors.white70,
                            fontSize: 8.5,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const Spacer(),
                        Row(
                          children: List.generate(
                            8,
                            (i) {
                              final filled =
                                  ((progress.todayMinutes / 5.0) * 8).round();
                              return Container(
                                width: 2.5,
                                height: 12,
                                margin:
                                    const EdgeInsets.symmetric(horizontal: 1),
                                color: i < filled
                                    ? Colors.white
                                    : Colors.white30,
                              );
                            },
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 22),

        // Breath Score radial dial
        GestureDetector(
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => LungHealthScreen(
                  score: score,
                  exhaleSeconds: exhaleSecs,
                ),
              ),
            );
          },
          child: Column(
            children: [
              SizedBox(
                width: 176,
                height: 176,
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    CustomPaint(
                      size: const Size(176, 176),
                      painter: _YouScoreDialPainter(score: score),
                    ),
                    Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          score > 0 ? '$score' : '--',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 44,
                            fontFamily: 'Inter',
                            fontWeight: FontWeight.w700,
                            height: 1.0,
                          ),
                        ),
                        const SizedBox(height: 4),
                        const Text(
                          'out of 100',
                          style: TextStyle(
                            color: HorizonColors.secondaryText,
                            fontSize: 11.5,
                            fontFamily: 'Inter',
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 10),
              const Text(
                'Breath Score',
                style: TextStyle(
                  color: HorizonColors.secondaryText,
                  fontSize: 13.5,
                  fontFamily: 'Inter',
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 22),

        // Quick actions for Weekly Insights, Widgets, & Community Referrals
        Row(
          children: [
            Expanded(
              child: OutlinedButton(
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => const WeeklySummaryRevealScreen(),
                    ),
                  );
                },
                style: OutlinedButton.styleFrom(
                  foregroundColor: Colors.white,
                  side: BorderSide(color: Colors.white.withValues(alpha: 0.2)),
                  shape: const StadiumBorder(),
                ),
                child: const Text('Insights'),
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: OutlinedButton(
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => WidgetsPreviewScreen(
                        score: score,
                        streak: progress.streakDays,
                      ),
                    ),
                  );
                },
                style: OutlinedButton.styleFrom(
                  foregroundColor: Colors.white,
                  side: BorderSide(color: Colors.white.withValues(alpha: 0.2)),
                  shape: const StadiumBorder(),
                ),
                child: const Text('Widgets'),
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: OutlinedButton(
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => const ReferralLeaderboardScreen(),
                    ),
                  );
                },
                style: OutlinedButton.styleFrom(
                  foregroundColor: Colors.white,
                  side: BorderSide(color: Colors.white.withValues(alpha: 0.2)),
                  shape: const StadiumBorder(),
                ),
                child: const Text('Ranks'),
              ),
            ),
          ],
        ),
        const SizedBox(height: 20),

        const Text(
          'Sessions',
          style: TextStyle(
            color: Colors.white,
            fontSize: 16,
            fontFamily: 'Inter',
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 10),
        _WeeklyStreakBar(
          todayCompleted: _hasSessionToday,
          sessionDates: progress.sessionDates,
        ),
        const SizedBox(height: 14),

        // Live Monthly Calendar card backed by current month & real sessionDates
        _MonthlyCalendarCard(sessionDates: progress.sessionDates),
      ],
    );
  }
}

class _MiniStatColumn extends StatelessWidget {
  final String value;
  final String label;
  final Color color;

  const _MiniStatColumn({
    required this.value,
    required this.label,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(
          value,
          style: TextStyle(
            color: color,
            fontSize: 18,
            fontFamily: 'Inter',
            fontWeight: FontWeight.w700,
          ),
        ),
        Text(
          label,
          style: const TextStyle(
            color: HorizonColors.mutedText,
            fontSize: 10,
            fontFamily: 'Inter',
          ),
        ),
      ],
    );
  }
}

class _MonthlyCalendarCard extends StatelessWidget {
  final List<DateTime> sessionDates;

  const _MonthlyCalendarCard({this.sessionDates = const []});

  static const _monthNames = [
    'January',
    'February',
    'March',
    'April',
    'May',
    'June',
    'July',
    'August',
    'September',
    'October',
    'November',
    'December',
  ];

  @override
  Widget build(BuildContext context) {
    const daysHeader = ['S', 'M', 'T', 'W', 'T', 'F', 'S'];
    final now = DateTime.now();
    final firstOfMonth = DateTime(now.year, now.month, 1);
    final daysInMonth = DateTime(now.year, now.month + 1, 0).day;
    final leadingBlanks = firstOfMonth.weekday % 7;

    final activeDays = sessionDates
        .where((d) => d.year == now.year && d.month == now.month)
        .map((d) => d.day)
        .toSet();
    final monthSessionsCount = sessionDates
        .where((d) => d.year == now.year && d.month == now.month)
        .length;

    final cells = <String>[
      for (int i = 0; i < leadingBlanks; i++) '',
      for (int d = 1; d <= daysInMonth; d++) '$d',
    ];
    while (cells.length % 7 != 0) {
      cells.add('');
    }
    final weeks = <List<String>>[
      for (int i = 0; i < cells.length; i += 7) cells.sublist(i, i + 7),
    ];

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: HorizonColors.cardFill,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.white.withValues(alpha: 0.14)),
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                '${_monthNames[now.month - 1]} ${now.year}',
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 13.5,
                  fontFamily: 'Inter',
                  fontWeight: FontWeight.w600,
                ),
              ),
              Row(
                children: [
                  Text(
                    '$monthSessionsCount',
                    style: const TextStyle(
                      color: HorizonColors.accentCyan,
                      fontSize: 18,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(width: 4),
                  const Text(
                    'SESSIONS',
                    style: TextStyle(
                      color: HorizonColors.accentCyan,
                      fontSize: 8.5,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: daysHeader
                .map(
                  (d) => Text(
                    d,
                    style: const TextStyle(
                      color: HorizonColors.mutedText,
                      fontSize: 10,
                    ),
                  ),
                )
                .toList(),
          ),
          const SizedBox(height: 8),
          for (final week in weeks)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 4),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: week.map((d) {
                  final dayNum = int.tryParse(d);
                  final active = dayNum != null && activeDays.contains(dayNum);
                  return Container(
                    width: 24,
                    height: 24,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: active
                          ? Border.all(color: const Color(0xFF52E5A8))
                          : null,
                    ),
                    alignment: Alignment.center,
                    child: Text(
                      d,
                      style: TextStyle(
                        color: active
                            ? Colors.white
                            : HorizonColors.secondaryText,
                        fontSize: 11,
                      ),
                    ),
                  );
                }).toList(),
              ),
            ),
        ],
      ),
    );
  }
}

class _YouScoreDialPainter extends CustomPainter {
  final int score;

  const _YouScoreDialPainter({required this.score});

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final outer = size.width / 2 - 4;
    const count = 60;
    final active = ((score / 100.0) * count).round();

    for (int i = 0; i < count; i++) {
      final angle = -math.pi / 2 + (i / count) * math.pi * 2;
      final major = i % 5 == 0;
      final inner = outer - (major ? 13 : 8);
      final color = i < active
          ? Color.lerp(
              HorizonColors.accentAmber,
              HorizonColors.accentCyan,
              i / math.max(1, active),
            )!
          : Colors.white.withValues(alpha: 0.14);

      canvas.drawLine(
        Offset(center.dx + inner * math.cos(angle),
            center.dy + inner * math.sin(angle)),
        Offset(center.dx + outer * math.cos(angle),
            center.dy + outer * math.sin(angle)),
        Paint()
          ..color = color
          ..strokeWidth = major ? 2.2 : 1.4
          ..strokeCap = StrokeCap.round,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _YouScoreDialPainter oldDelegate) =>
      oldDelegate.score != score;
}

class _TopCircleIconButton extends StatelessWidget {
  final IconData icon;
  final VoidCallback onTap;

  const _TopCircleIconButton({
    required this.icon,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      customBorder: const CircleBorder(),
      child: Container(
        width: 34,
        height: 34,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: HorizonColors.cardFill.withValues(alpha: 0.85),
          border: Border.all(color: Colors.white.withValues(alpha: 0.14)),
        ),
        child: Icon(icon, color: Colors.white, size: 17),
      ),
    );
  }
}

class _SideCircleAction extends StatelessWidget {
  final IconData icon;
  final VoidCallback onTap;

  const _SideCircleAction({
    required this.icon,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      customBorder: const CircleBorder(),
      child: Container(
        width: 44,
        height: 44,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: HorizonColors.cardFill.withValues(alpha: 0.85),
          border: Border.all(color: Colors.white.withValues(alpha: 0.16)),
        ),
        child: Icon(icon, color: HorizonColors.secondaryText, size: 20),
      ),
    );
  }
}

class _NavTabItem extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  const _NavTabItem({
    required this.icon,
    required this.label,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(999),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 8),
        decoration: BoxDecoration(
          color: isSelected
              ? Colors.white.withValues(alpha: 0.12)
              : Colors.transparent,
          borderRadius: BorderRadius.circular(999),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              icon,
              size: 18,
              color: isSelected ? Colors.white : HorizonColors.mutedText,
            ),
            const SizedBox(height: 2),
            Text(
              label,
              style: TextStyle(
                color: isSelected ? Colors.white : HorizonColors.mutedText,
                fontSize: 10.5,
                fontFamily: 'Inter',
                fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _DurationTickRuler extends StatelessWidget {
  final int selectedMinutes;
  final ValueChanged<int>? onChanged;

  const _DurationTickRuler({
    required this.selectedMinutes,
    required this.onChanged,
  });

  static const int minMinutes = 1;
  static const int maxMinutes = 15;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 36,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: List.generate(maxMinutes - minMinutes + 1, (index) {
          final minute = minMinutes + index;
          final isSelected = minute == selectedMinutes;
          return GestureDetector(
            onTap: onChanged == null ? null : () => onChanged!(minute),
            behavior: HitTestBehavior.opaque,
            child: Container(
              width: 18,
              alignment: Alignment.center,
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 150),
                width: isSelected ? 14 : 2,
                height: isSelected ? 30 : 12,
                decoration: BoxDecoration(
                  color: isSelected
                      ? const Color(0xFF454664).withValues(alpha: 0.9)
                      : (minute < selectedMinutes
                          ? HorizonColors.accentBlue
                          : Colors.white.withValues(alpha: 0.2)),
                  borderRadius: BorderRadius.circular(isSelected ? 7 : 2),
                  border: isSelected
                      ? Border.all(
                          color: Colors.white.withValues(alpha: 0.35),
                          width: 1,
                        )
                      : null,
                ),
              ),
            ),
          );
        }),
      ),
    );
  }
}

class _PracticeRingPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width / 2 - 6;
    const dotCount = 72;
    final paint = Paint()..color = Colors.white.withValues(alpha: 0.28);

    for (int i = 0; i < dotCount; i++) {
      final angle = (i / dotCount) * math.pi * 2;
      canvas.drawCircle(
        Offset(
          center.dx + radius * math.cos(angle),
          center.dy + radius * math.sin(angle),
        ),
        1.0,
        paint,
      );
    }

    const dotAngle = math.pi * 0.68;
    canvas.drawCircle(
      Offset(
        center.dx + radius * math.cos(dotAngle),
        center.dy + radius * math.sin(dotAngle),
      ),
      3.5,
      Paint()..color = const Color(0xFF8C97F5),
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _WeeklyStreakBar extends StatelessWidget {
  final bool todayCompleted;
  final List<DateTime> sessionDates;

  const _WeeklyStreakBar({
    this.todayCompleted = false,
    this.sessionDates = const [],
  });

  static const List<String> _days = ['S', 'M', 'T', 'W', 'T', 'F', 'S'];

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final todayIdx = now.weekday % 7;
    final weekStart = now.subtract(Duration(days: todayIdx));
    final completedIndices = <int>{};
    for (final d in sessionDates) {
      final diff = DateTime(d.year, d.month, d.day)
          .difference(DateTime(weekStart.year, weekStart.month, weekStart.day))
          .inDays;
      if (diff >= 0 && diff < 7) {
        completedIndices.add(diff);
      }
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: HorizonColors.cardFill.withValues(alpha: 0.72),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: Colors.white.withValues(alpha: 0.14)),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: List.generate(_days.length, (i) {
          final isCompleted =
              completedIndices.contains(i) || (todayCompleted && i == todayIdx);
          final isToday = i == todayIdx && !isCompleted;
          return Container(
            width: 28,
            height: 28,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: isCompleted
                  ? const Color(0xFF52E5A8).withValues(alpha: 0.2)
                  : (isToday
                      ? const Color(0xFF4C6FFF).withValues(alpha: 0.25)
                      : Colors.transparent),
              border: Border.all(
                color: isCompleted
                    ? const Color(0xFF52E5A8)
                    : (isToday ? const Color(0xFF6A85FF) : Colors.transparent),
                width: 1.4,
              ),
            ),
            alignment: Alignment.center,
            child: Text(
              _days[i],
              style: TextStyle(
                color: (isCompleted || isToday)
                    ? Colors.white
                    : HorizonColors.mutedText,
                fontSize: 11,
                fontFamily: 'Inter',
                fontWeight: FontWeight.w600,
              ),
            ),
          );
        }),
      ),
    );
  }
}

class _RecommendedCard extends StatelessWidget {
  final String title;
  final String durationLabel;
  final List<Color> gradientColors;
  final VoidCallback onPlay;

  const _RecommendedCard({
    required this.title,
    required this.durationLabel,
    required this.gradientColors,
    required this.onPlay,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 196,
      padding: const EdgeInsets.fromLTRB(14, 14, 14, 16),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(24),
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: gradientColors,
        ),
        border: Border.all(color: Colors.white.withValues(alpha: 0.14)),
      ),
      child: Column(
        children: [
          Text(
            'NEW',
            style: TextStyle(
              color: Colors.white.withValues(alpha: 0.8),
              fontSize: 9.5,
              fontFamily: 'Inter',
              fontWeight: FontWeight.w700,
              letterSpacing: 0.8,
            ),
          ),
          const Spacer(),
          Text(
            title,
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 20,
              fontFamily: 'Inter',
              fontWeight: FontWeight.w700,
              letterSpacing: -0.4,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            durationLabel,
            style: TextStyle(
              color: Colors.white.withValues(alpha: 0.78),
              fontSize: 12,
              fontFamily: 'Inter',
              fontWeight: FontWeight.w500,
            ),
          ),
          const Spacer(),
          SizedBox(
            height: 32,
            child: ElevatedButton(
              onPressed: onPlay,
              style: ElevatedButton.styleFrom(
                elevation: 0,
                backgroundColor: Colors.white,
                foregroundColor: const Color(0xFF101028),
                padding: const EdgeInsets.symmetric(horizontal: 20),
                shape: const StadiumBorder(),
              ),
              child: const Text(
                'Play',
                style: TextStyle(
                  fontSize: 12,
                  fontFamily: 'Inter',
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ExercisePill extends StatelessWidget {
  final Widget iconWidget;
  final String label;
  final VoidCallback onTap;

  const _ExercisePill({
    required this.iconWidget,
    required this.label,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(999),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          decoration: BoxDecoration(
            color: HorizonColors.cardFill,
            borderRadius: BorderRadius.circular(999),
            border: Border.all(color: Colors.white.withValues(alpha: 0.14)),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              iconWidget,
              const SizedBox(width: 6),
              Text(
                label,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 12.5,
                  fontFamily: 'Inter',
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  final String title;
  final VoidCallback onViewAll;

  const _SectionHeader({
    required this.title,
    required this.onViewAll,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          title,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 16,
            fontFamily: 'Inter',
            fontWeight: FontWeight.w600,
            letterSpacing: -0.2,
          ),
        ),
        GestureDetector(
          onTap: onViewAll,
          child: const Text(
            'View all',
            style: TextStyle(
              color: HorizonColors.mutedText,
              fontSize: 12.5,
              fontFamily: 'Inter',
              fontWeight: FontWeight.w500,
            ),
          ),
        ),
      ],
    );
  }
}

class _GoalQuickCard extends StatelessWidget {
  final Widget? iconWidget;
  final String title;
  final bool showDot;
  final bool isFavorite;
  final VoidCallback onToggleFavorite;
  final VoidCallback onTap;

  const _GoalQuickCard({
    this.iconWidget,
    required this.title,
    this.showDot = false,
    required this.isFavorite,
    required this.onToggleFavorite,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(20),
        child: Container(
          height: 132,
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: HorizonColors.cardFill,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: Colors.white.withValues(alpha: 0.14)),
          ),
          child: Stack(
            children: [
              if (showDot)
                const Align(
                  alignment: Alignment.topLeft,
                  child: CircleAvatar(
                    radius: 3.5,
                    backgroundColor: Color(0xFF36B8EA),
                  ),
                ),
              Align(
                alignment: Alignment.topRight,
                child: GestureDetector(
                  onTap: onToggleFavorite,
                  child: Icon(
                    LucideIcons.heart,
                    color: isFavorite
                        ? HorizonColors.accentPink
                        : HorizonColors.mutedText,
                    size: 16,
                  ),
                ),
              ),
              Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (iconWidget != null) ...[
                      iconWidget!,
                      const SizedBox(height: 8),
                    ],
                    Text(
                      title,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 17,
                        fontFamily: 'Inter',
                        fontWeight: FontWeight.w600,
                        letterSpacing: -0.3,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ClassBannerCard extends StatelessWidget {
  final String title;
  final String subtitle;
  final VoidCallback onOpen;

  const _ClassBannerCard({
    required this.title,
    required this.subtitle,
    required this.onOpen,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: HorizonColors.cardFill,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: Colors.white.withValues(alpha: 0.14)),
      ),
      child: Column(
        children: [
          SizedBox(
            height: 144,
            width: double.infinity,
            child: CustomPaint(painter: _MistyForestPainter()),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 14, 14),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 15,
                          fontFamily: 'Inter',
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        subtitle,
                        style: const TextStyle(
                          color: HorizonColors.mutedText,
                          fontSize: 11.5,
                          fontFamily: 'Inter',
                        ),
                      ),
                    ],
                  ),
                ),
                OutlinedButton(
                  onPressed: onOpen,
                  style: OutlinedButton.styleFrom(
                    foregroundColor: Colors.white,
                    side: BorderSide(
                      color: Colors.white.withValues(alpha: 0.25),
                    ),
                    shape: const StadiumBorder(),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 6,
                    ),
                    minimumSize: Size.zero,
                    tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  ),
                  child: const Text(
                    'Open',
                    style: TextStyle(
                      fontSize: 12,
                      fontFamily: 'Inter',
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _MistyForestPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawRect(
      Offset.zero & size,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            Color(0xFF42524E),
            Color(0xFF283432),
            Color(0xFF141B20),
          ],
        ).createShader(Offset.zero & size),
    );

    canvas.drawCircle(
      Offset(size.width * 0.52, size.height * 0.35),
      size.width * 0.45,
      Paint()
        ..shader = RadialGradient(
          colors: [
            Colors.white.withValues(alpha: 0.22),
            Colors.transparent,
          ],
        ).createShader(
          Rect.fromCircle(
            center: Offset(size.width * 0.52, size.height * 0.35),
            radius: size.width * 0.45,
          ),
        ),
    );

    final treePaint = Paint()..color = const Color(0xFF182422);
    for (int i = 0; i < 12; i++) {
      final cx = (i + 0.5) * (size.width / 12);
      final h = size.height * (0.45 + (i % 3) * 0.14);
      final path = Path()
        ..moveTo(cx, size.height - h)
        ..lineTo(cx - 20, size.height)
        ..lineTo(cx + 20, size.height)
        ..close();
      canvas.drawPath(path, treePaint);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _CategoryTile extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;

  const _CategoryTile({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(18),
        child: Container(
          height: 86,
          decoration: BoxDecoration(
            color: HorizonColors.cardFill,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: Colors.white.withValues(alpha: 0.14)),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, color: HorizonColors.secondaryText, size: 22),
              const SizedBox(height: 8),
              Text(
                label,
                style: const TextStyle(
                  color: HorizonColors.secondaryText,
                  fontSize: 12,
                  fontFamily: 'Inter',
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _WeeklyStatCard extends StatelessWidget {
  final String label;
  final String value;
  final String unit;
  final List<Color> gradientColors;
  final Widget trailing;
  final VoidCallback onTap;

  const _WeeklyStatCard({
    required this.label,
    required this.value,
    required this.unit,
    required this.gradientColors,
    required this.trailing,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(18),
        child: Container(
          height: 86,
          padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(18),
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: gradientColors,
            ),
            border: Border.all(color: Colors.white.withValues(alpha: 0.16)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                label,
                style: TextStyle(
                  color: Colors.white.withValues(alpha: 0.85),
                  fontSize: 9.5,
                  fontFamily: 'Inter',
                  fontWeight: FontWeight.w700,
                  letterSpacing: 0.5,
                ),
              ),
              Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    value,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 26,
                      fontFamily: 'Inter',
                      fontWeight: FontWeight.w700,
                      height: 1.0,
                    ),
                  ),
                  const SizedBox(width: 4),
                  Padding(
                    padding: const EdgeInsets.only(bottom: 3),
                    child: Text(
                      unit,
                      style: TextStyle(
                        color: Colors.white.withValues(alpha: 0.8),
                        fontSize: 9.5,
                        fontFamily: 'Inter',
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  const Spacer(),
                  trailing,
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
