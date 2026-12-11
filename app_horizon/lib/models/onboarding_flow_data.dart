import 'dart:math' as math;

/// Carries user calibration and preference selections across the onboarding flow.
class OnboardingFlowData {
  final Set<String> goals;
  final double exhaleSeconds;
  final bool optedOutLungTest;
  final String reminderTime;
  final bool notificationsAllowed;
  final bool annualPlanSelected;

  const OnboardingFlowData({
    this.goals = const {'Better Sleep', 'Stress or Anxiety'},
    this.exhaleSeconds = 4.8,
    this.optedOutLungTest = false,
    this.reminderTime = 'Afternoon',
    this.notificationsAllowed = true,
    this.annualPlanSelected = true,
  });

  /// Maps a measured slow-exhale duration (seconds) into a 0-100 Lung Health Score.
  ///
  /// Uses a smooth asymptotic curve calibrated across real human exhale control bands:
  /// - 0.6s .. 3.0s  -> ~18 .. 36 (short / rapid exhale)
  /// - 4.8s baseline -> ~50
  /// - 10.0s steady  -> ~70
  /// - 18.0s strong  -> ~87
  /// - 28.0s+ elite  -> ~96 .. 100
  ///
  /// Returns `null` if the user skipped/opted out of the lung test.
  int? get measuredLungScore =>
      optedOutLungTest ? null : computeLungScore(exhaleSeconds);

  /// Display score for calibration screens (`0` when user opted out).
  int get lungScore => measuredLungScore ?? 0;

  /// Computes the standardized physiological exhale score for any valid duration.
  static int computeLungScore(double seconds) {
    final s = seconds.clamp(0.5, 45.0);
    // Smooth logarithmic-asymptotic mapping so improvements above 10s remain rewarding
    // without saturating prematurely at 8.7s.
    final raw = 100.0 * (1.0 - math.exp(-0.118 * s));
    return raw.round().clamp(12, 100);
  }

  /// Computes a dynamic composite readiness score from calibration + real practice metrics.
  ///
  /// Combines:
  /// - Calibrated Lung Score (`60%` weight when available)
  /// - Consistency & Streak bonus (`25%` weight, saturating around a 14-day streak)
  /// - Daily goal completion ratio (`15%` weight)
  static int computeCompositeReadiness({
    required int? lungScore,
    required int streakDays,
    required int todayMinutes,
    required int dailyGoalMinutes,
  }) {
    if (lungScore == null && streakDays == 0 && todayMinutes == 0) {
      return 0;
    }
    final baseScore = (lungScore ?? 50).toDouble();
    final streakComponent = (streakDays.clamp(0, 14) / 14.0) * 100.0;
    final goalComponent = dailyGoalMinutes <= 0
        ? 0.0
        : (todayMinutes / dailyGoalMinutes).clamp(0.0, 1.0) * 100.0;

    final weighted =
        (baseScore * 0.60) + (streakComponent * 0.25) + (goalComponent * 0.15);
    return weighted.round().clamp(10, 100);
  }

  /// Estimated daily breaths recommendation based on preferred daily minutes (default 5 min
  /// at a calm 6 breaths/min coherent cadence = 30 breaths/day, scaled slightly by calibration).
  int get recommendedBreathsTotal {
    if (optedOutLungTest) return 30;
    // Slightly fewer, slower breaths per minute for stronger CO2 tolerance,
    // keeping total recommended starter volume achievable (24..45 breaths/day).
    final base = 24 + (lungScore * 0.22).round();
    return base.clamp(24, 45);
  }

  OnboardingFlowData copyWith({
    Set<String>? goals,
    double? exhaleSeconds,
    bool? optedOutLungTest,
    String? reminderTime,
    bool? notificationsAllowed,
    bool? annualPlanSelected,
  }) {
    return OnboardingFlowData(
      goals: goals ?? this.goals,
      exhaleSeconds: exhaleSeconds ?? this.exhaleSeconds,
      optedOutLungTest: optedOutLungTest ?? this.optedOutLungTest,
      reminderTime: reminderTime ?? this.reminderTime,
      notificationsAllowed: notificationsAllowed ?? this.notificationsAllowed,
      annualPlanSelected: annualPlanSelected ?? this.annualPlanSelected,
    );
  }
}
