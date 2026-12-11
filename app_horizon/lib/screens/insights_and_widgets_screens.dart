import 'dart:math' as math;
import 'package:app_horizon/screens/breathingtest.dart';
import 'package:app_horizon/screens/horizon_primary_button.dart';
import 'package:app_horizon/services/supabase_service.dart';
import 'package:app_horizon/services/widget_bridge_service.dart';
import 'package:app_horizon/widgets/horizon_background.dart';
import 'package:app_horizon/widgets/horizon_lucide_icons.dart';
import 'package:flutter/material.dart';
import 'package:lucide_icons/lucide_icons.dart';

/// Weekly practice & stress-delta highlight card leading into [InsightsScreen].
class WeeklySummaryRevealScreen extends StatelessWidget {
  const WeeklySummaryRevealScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final progress = HorizonSupabaseService.instance.progress;
    final stressAvg = progress.averageStressReduction;
    final hasStressData = stressAvg != null && progress.totalSessions > 0;
    final headlineMetric = hasStressData
        ? '${stressAvg >= 0 ? '-' : '+'}${stressAvg.abs().toStringAsFixed(1)}'
        : '${progress.totalMinutes}';
    final headlineUnit = hasStressData ? 'STRESS PTS' : 'MIN PRACTICED';
    final headlineTitle = progress.totalSessions == 0
        ? 'Your baseline\nis ready'
        : (hasStressData && stressAvg > 0
            ? 'Calmer after\nsessions'
            : 'Building steady\nbreath habits');

    return HorizonBackground(
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(24, 12, 24, 20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Align(
                alignment: Alignment.centerRight,
                child: InkWell(
                  onTap: () => Navigator.pop(context),
                  customBorder: const CircleBorder(),
                  child: Container(
                    width: 34,
                    height: 34,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: HorizonColors.cardFill.withValues(alpha: 0.9),
                      border: Border.all(
                        color: Colors.white.withValues(alpha: 0.14),
                      ),
                    ),
                    child: const Icon(
                      LucideIcons.x,
                      color: Color(0xFFD5EB78),
                      size: 17,
                    ),
                  ),
                ),
              ),
              const Spacer(),
              const Center(child: HorizonGlassOrbCard(scale: 1.04)),
              const Spacer(),
              const Text(
                'YOUR WEEK IN BREATH',
                style: TextStyle(
                  color: HorizonColors.mutedText,
                  fontSize: 10.5,
                  fontFamily: 'Inter',
                  fontWeight: FontWeight.w700,
                  letterSpacing: 0.8,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                headlineTitle,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 30,
                  fontFamily: 'Inter',
                  fontWeight: FontWeight.w700,
                  height: 1.15,
                  letterSpacing: -0.7,
                ),
              ),
              const SizedBox(height: 6),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    headlineMetric,
                    style: const TextStyle(
                      color: HorizonColors.accentCyan,
                      fontSize: 38,
                      fontFamily: 'Inter',
                      fontWeight: FontWeight.w500,
                      height: 1.0,
                      letterSpacing: -1.0,
                    ),
                  ),
                  const SizedBox(width: 6),
                  Padding(
                    padding: const EdgeInsets.only(top: 6),
                    child: Text(
                      headlineUnit,
                      style: const TextStyle(
                        color: HorizonColors.mutedText,
                        fontSize: 10,
                        fontFamily: 'Inter',
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 24),
              HorizonPrimaryButton(
                label: 'See Insights',
                onPressed: () {
                  Navigator.pushReplacement(
                    context,
                    MaterialPageRoute(builder: (_) => const InsightsScreen()),
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Detailed weekly practice, breath-control, and stress-delta insights screen.
class InsightsScreen extends StatefulWidget {
  const InsightsScreen({super.key});

  @override
  State<InsightsScreen> createState() => _InsightsScreenState();
}

class _InsightsScreenState extends State<InsightsScreen> {
  int _metricTab = 0; // 0: Stress, 1: Consistency, 2: Lung Score
  bool _compareThisWeek = true;

  @override
  Widget build(BuildContext context) {
    final progress = HorizonSupabaseService.instance.progress;
    final avgDelta = progress.averageStressReduction;
    final now = DateTime.now();
    final weekAgo = now.subtract(const Duration(days: 7));
    final twoWeeksAgo = now.subtract(const Duration(days: 14));
    final thisWeekCount = progress.sessionDates
        .where((d) => d.isAfter(weekAgo))
        .length;
    final lastWeekCount = progress.sessionDates
        .where((d) => d.isAfter(twoWeeksAgo) && !d.isAfter(weekAgo))
        .length;

    final String metricValue;
    final String metricUnit;
    final String metricSubtitle;

    if (_metricTab == 0) {
      if (avgDelta != null) {
        final pctReduction = ((avgDelta / 5.0) * 100).round().clamp(-100, 100);
        metricValue = '$pctReduction';
        metricUnit = '%';
        metricSubtitle = 'Average self-reported stress drop per session';
      } else {
        metricValue = '--';
        metricUnit = '';
        metricSubtitle = 'Rate stress before & after sessions to populate trends';
      }
    } else if (_metricTab == 1) {
      metricValue = '${progress.totalSessions}';
      metricUnit = 'SESSIONS';
      metricSubtitle = '${progress.totalMinutes} total minutes practiced';
    } else {
      metricValue = progress.lungScore != null ? '${progress.lungScore}' : '--';
      metricUnit = '/100';
      metricSubtitle = progress.exhaleSeconds != null
          ? 'Latest controlled exhale: ${progress.exhaleSeconds!.toStringAsFixed(1)}s'
          : 'Complete a Lung Test in You tab to measure baseline';
    }

    final levelProgress =
        (progress.minutesIntoCurrentLevel / progress.levelGoalMinutes)
            .clamp(0.0, 1.0);
    final thisWeekGoalPct = ((thisWeekCount / 7.0) * 100).round().clamp(0, 100);
    final lastWeekGoalPct = ((lastWeekCount / 7.0) * 100).round().clamp(0, 100);

    return HorizonBackground(
      child: SafeArea(
        child: ListView(
          physics: const BouncingScrollPhysics(),
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 28),
          children: [
            Stack(
              alignment: Alignment.center,
              children: [
                Align(
                  alignment: Alignment.centerLeft,
                  child: IconButton(
                    onPressed: () => Navigator.pop(context),
                    icon: const Icon(
                      LucideIcons.chevronLeft,
                      color: Colors.white,
                      size: 20,
                    ),
                  ),
                ),
                const Text(
                  'Insights',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 16,
                    fontFamily: 'Inter',
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),
            const Text(
              'How your breathwork metrics\nare progressing',
              style: TextStyle(
                color: Colors.white,
                fontSize: 22,
                fontFamily: 'Inter',
                fontWeight: FontWeight.w700,
                height: 1.24,
                letterSpacing: -0.5,
              ),
            ),
            const SizedBox(height: 16),

            // Stress / Consistency / Breath Score pill selector
            Container(
              padding: const EdgeInsets.all(4),
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.06),
                borderRadius: BorderRadius.circular(999),
                border: Border.all(color: Colors.white.withValues(alpha: 0.12)),
              ),
              child: Row(
                children: [
                  for (final item in [
                    (0, 'Stress'),
                    (1, 'Sessions'),
                    (2, 'Lung Score'),
                  ])
                    Expanded(
                      child: GestureDetector(
                        onTap: () => setState(() => _metricTab = item.$1),
                        child: Container(
                          padding: const EdgeInsets.symmetric(vertical: 9),
                          decoration: BoxDecoration(
                            color: _metricTab == item.$1
                                ? HorizonColors.accentBlue
                                : Colors.transparent,
                            borderRadius: BorderRadius.circular(999),
                          ),
                          alignment: Alignment.center,
                          child: Text(
                            item.$2,
                            style: TextStyle(
                              color: _metricTab == item.$1
                                  ? Colors.white
                                  : HorizonColors.mutedText,
                              fontSize: 12.5,
                              fontFamily: 'Inter',
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // Metric bar chart card backed by real session history
            Container(
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: HorizonColors.cardFill,
                borderRadius: BorderRadius.circular(22),
                border: Border.all(color: Colors.white.withValues(alpha: 0.14)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        metricValue,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 42,
                          fontFamily: 'Inter',
                          fontWeight: FontWeight.w500,
                          height: 1.0,
                        ),
                      ),
                      if (metricUnit.isNotEmpty)
                        Padding(
                          padding: const EdgeInsets.only(top: 6, left: 4),
                          child: Text(
                            metricUnit,
                            style: const TextStyle(
                              color: HorizonColors.mutedText,
                              fontSize: 13,
                              fontFamily: 'Inter',
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    metricSubtitle,
                    style: const TextStyle(
                      color: HorizonColors.mutedText,
                      fontSize: 12.5,
                      fontFamily: 'Inter',
                    ),
                  ),
                  const SizedBox(height: 18),
                  SizedBox(
                    height: 92,
                    width: double.infinity,
                    child: CustomPaint(
                      painter: _InsightsBarChartPainter(
                        sessionDates: progress.sessionDates,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),

            Row(
              children: [
                Expanded(
                  child: _LevelChipCard(
                    title: 'Level ${progress.level}',
                    subtitle: '${progress.minutesIntoCurrentLevel} / 20 min',
                    progress: levelProgress,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: _LevelChipCard(
                    title: 'Level ${progress.level + 1}',
                    subtitle: 'Next milestone',
                    progress: 0.0,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 24),

            const Text(
              'Compare this week with last\nweek',
              style: TextStyle(
                color: Colors.white,
                fontSize: 20,
                fontFamily: 'Inter',
                fontWeight: FontWeight.w700,
                height: 1.24,
                letterSpacing: -0.4,
              ),
            ),
            const SizedBox(height: 14),

            Container(
              padding: const EdgeInsets.all(4),
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.06),
                borderRadius: BorderRadius.circular(999),
                border: Border.all(color: Colors.white.withValues(alpha: 0.12)),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: GestureDetector(
                      onTap: () => setState(() => _compareThisWeek = false),
                      child: Container(
                        padding: const EdgeInsets.symmetric(vertical: 9),
                        decoration: BoxDecoration(
                          color: !_compareThisWeek
                              ? HorizonColors.accentBlue
                              : Colors.transparent,
                          borderRadius: BorderRadius.circular(999),
                        ),
                        alignment: Alignment.center,
                        child: Text(
                          'Last week ($lastWeekCount)',
                          style: TextStyle(
                            color: !_compareThisWeek
                                ? Colors.white
                                : HorizonColors.mutedText,
                            fontSize: 12.5,
                            fontFamily: 'Inter',
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ),
                  ),
                  Expanded(
                    child: GestureDetector(
                      onTap: () => setState(() => _compareThisWeek = true),
                      child: Container(
                        padding: const EdgeInsets.symmetric(vertical: 9),
                        decoration: BoxDecoration(
                          color: _compareThisWeek
                              ? HorizonColors.accentBlue
                              : Colors.transparent,
                          borderRadius: BorderRadius.circular(999),
                        ),
                        alignment: Alignment.center,
                        child: Text(
                          'This week ($thisWeekCount)',
                          style: TextStyle(
                            color: _compareThisWeek
                                ? Colors.white
                                : HorizonColors.mutedText,
                            fontSize: 12.5,
                            fontFamily: 'Inter',
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14),

            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: HorizonColors.cardFill,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: Colors.white.withValues(alpha: 0.14)),
              ),
              child: Column(
                children: [
                  _CompareProgressRow(
                    label: 'Last week',
                    percent: lastWeekGoalPct,
                    colors: const [Color(0xFF42D674), Color(0xFF83F396)],
                  ),
                  const SizedBox(height: 12),
                  _CompareProgressRow(
                    label: 'This week',
                    percent: thisWeekGoalPct,
                    colors: const [Color(0xFF3878F7), Color(0xFF90BDFF)],
                  ),
                  const SizedBox(height: 12),
                  const _CompareProgressRow(
                    label: '7d goal',
                    percent: 100,
                    colors: [Color(0xFFE9A342), Color(0xFFF3C677)],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Lung Health trend detail screen with radial score dial and exhale trend curve.
class LungHealthScreen extends StatelessWidget {
  final int? score;
  final double? exhaleSeconds;

  const LungHealthScreen({
    super.key,
    this.score,
    this.exhaleSeconds,
  });

  @override
  Widget build(BuildContext context) {
    final progress = HorizonSupabaseService.instance.progress;
    final resolvedScore = score ?? progress.lungScore ?? 0;
    final resolvedExhale = exhaleSeconds ?? progress.exhaleSeconds ?? 0.0;
    final history = progress.exhaleHistory.isNotEmpty
        ? progress.exhaleHistory
        : (resolvedExhale > 0 ? [resolvedExhale] : <double>[]);

    return HorizonBackground(
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 20),
          child: Column(
            children: [
              Stack(
                alignment: Alignment.center,
                children: [
                  Align(
                    alignment: Alignment.centerLeft,
                    child: IconButton(
                      onPressed: () => Navigator.pop(context),
                      icon: const Icon(
                        LucideIcons.chevronLeft,
                        color: Colors.white,
                        size: 20,
                      ),
                    ),
                  ),
                  const Text(
                    'Lung Health',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 16,
                      fontFamily: 'Inter',
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
              const Spacer(),

              SizedBox(
                width: 196,
                height: 196,
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    CustomPaint(
                      size: const Size(196, 196),
                      painter: _LungDialPainter(score: resolvedScore),
                    ),
                    Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          resolvedScore > 0 ? '$resolvedScore' : '--',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 48,
                            fontFamily: 'Inter',
                            fontWeight: FontWeight.w700,
                            height: 1.0,
                          ),
                        ),
                        const SizedBox(height: 4),
                        const Text(
                          'lung score',
                          style: TextStyle(
                            color: HorizonColors.secondaryText,
                            fontSize: 12,
                            fontFamily: 'Inter',
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const Spacer(),

              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: HorizonColors.cardFill,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                    color: Colors.white.withValues(alpha: 0.14),
                  ),
                ),
                child: Column(
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          'Exhale time',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 14,
                            fontFamily: 'Inter',
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              resolvedExhale > 0
                                  ? resolvedExhale.toStringAsFixed(1)
                                  : '--',
                              style: const TextStyle(
                                color: HorizonColors.accentPink,
                                fontSize: 22,
                                fontFamily: 'Inter',
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            const SizedBox(width: 3),
                            const Padding(
                              padding: EdgeInsets.only(top: 3),
                              child: Text(
                                'SEC',
                                style: TextStyle(
                                  color: HorizonColors.accentPink,
                                  fontSize: 9,
                                  fontFamily: 'Inter',
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    SizedBox(
                      height: 82,
                      width: double.infinity,
                      child: CustomPaint(
                        painter: _ExhaleTrendPainter(samples: history),
                      ),
                    ),
                    const SizedBox(height: 10),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          history.isEmpty ? 'No baseline yet' : 'Test 1',
                          style: const TextStyle(
                            color: HorizonColors.mutedText,
                            fontSize: 10,
                          ),
                        ),
                        Text(
                          '${history.length} ${history.length == 1 ? 'reading' : 'readings'}',
                          style: const TextStyle(
                            color: HorizonColors.mutedText,
                            fontSize: 10,
                          ),
                        ),
                        if (history.length > 1)
                          Text(
                            'Test ${history.length}',
                            style: const TextStyle(
                              color: HorizonColors.mutedText,
                              fontSize: 10,
                            ),
                          ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 18),

              SizedBox(
                width: double.infinity,
                height: 54,
                child: ElevatedButton(
                  onPressed: () {
                    Navigator.pushReplacement(
                      context,
                      MaterialPageRoute(builder: (_) => const BreathingTest()),
                    );
                  },
                  style: ElevatedButton.styleFrom(
                    elevation: 0,
                    backgroundColor: HorizonColors.cardFill,
                    foregroundColor: Colors.white,
                    shape: const StadiumBorder(
                      side: BorderSide(color: Color(0xFF2D335B)),
                    ),
                  ),
                  child: const Text(
                    'Retake Lung Test',
                    style: TextStyle(
                      fontSize: 14.5,
                      fontFamily: 'Inter',
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Horizon widgets gallery & native iOS WidgetKit / Android AppWidget sync screen.
class WidgetsPreviewScreen extends StatefulWidget {
  final int? score;
  final int? streak;

  const WidgetsPreviewScreen({
    super.key,
    this.score,
    this.streak,
  });

  @override
  State<WidgetsPreviewScreen> createState() => _WidgetsPreviewScreenState();
}

class _WidgetsPreviewScreenState extends State<WidgetsPreviewScreen> {
  String _selectedSize = 'Medium';
  bool _synced = false;

  @override
  Widget build(BuildContext context) {
    final progress = HorizonSupabaseService.instance.progress;
    final displayScore = widget.score ?? progress.lungScore ?? 0;
    final displayStreak = widget.streak ?? progress.streakDays;

    return HorizonBackground(
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 20),
          child: Column(
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const SizedBox(width: 36),
                  const Text(
                    'Horizon widgets',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 16,
                      fontFamily: 'Inter',
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  InkWell(
                    onTap: () => Navigator.pop(context),
                    customBorder: const CircleBorder(),
                    child: Container(
                      width: 34,
                      height: 34,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: HorizonColors.cardFill,
                        border: Border.all(
                          color: Colors.white.withValues(alpha: 0.14),
                        ),
                      ),
                      child: const Icon(
                        LucideIcons.x,
                        color: Color(0xFFD5EB78),
                        size: 16,
                      ),
                    ),
                  ),
                ],
              ),
              const Spacer(),

              // Widget preview card
              Container(
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(22),
                  gradient: const LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [Color(0xFF3E63F5), Color(0xFF1A245E)],
                  ),
                  border:
                      Border.all(color: Colors.white.withValues(alpha: 0.18)),
                ),
                child: Row(
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            const HorizonLucideIcon(
                              HorizonCustomGlyph.lungs,
                              size: 13,
                              color: Colors.white,
                            ),
                            const SizedBox(width: 6),
                            Text(
                              'BREATH SCORE · ${displayStreak}D STREAK',
                              style: TextStyle(
                                color: Colors.white.withValues(alpha: 0.85),
                                fontSize: 10,
                                fontFamily: 'Inter',
                                fontWeight: FontWeight.w700,
                                letterSpacing: 0.6,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              '$displayScore',
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 34,
                                fontFamily: 'Inter',
                                fontWeight: FontWeight.w700,
                                height: 1.0,
                              ),
                            ),
                            const SizedBox(width: 4),
                            const Text(
                              '/100',
                              style: TextStyle(
                                color: HorizonColors.secondaryText,
                                fontSize: 11,
                                fontFamily: 'Inter',
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                    const Spacer(),
                    Container(
                      width: 46,
                      height: 46,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        gradient: RadialGradient(
                          colors: [
                            Colors.white.withValues(alpha: 0.95),
                            HorizonColors.portalIce.withValues(alpha: 0.35),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 28),

              const Text(
                'Breath Score',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 24,
                  fontFamily: 'Inter',
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 8),
              const Text(
                'See your score and today’s goal at a\nglance, right from your lock screen.',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: HorizonColors.mutedText,
                  fontSize: 13.5,
                  fontFamily: 'Inter',
                  height: 1.4,
                ),
              ),
              const SizedBox(height: 24),

              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: ['Small', 'Medium', 'Large'].map((size) {
                  final selected = size == _selectedSize;
                  return Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 5),
                    child: GestureDetector(
                      onTap: () => setState(() => _selectedSize = size),
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 8,
                        ),
                        decoration: BoxDecoration(
                          color: selected
                              ? Colors.white
                              : HorizonColors.cardFill,
                          borderRadius: BorderRadius.circular(999),
                          border: Border.all(
                            color: selected
                                ? Colors.white
                                : Colors.white.withValues(alpha: 0.16),
                          ),
                        ),
                        child: Text(
                          size,
                          style: TextStyle(
                            color: selected
                                ? const Color(0xFF0E0D28)
                                : Colors.white,
                            fontSize: 12.5,
                            fontFamily: 'Inter',
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ),
                  );
                }).toList(),
              ),
              const Spacer(),

              HorizonPrimaryButton(
                label: _synced ? 'Widget Synced ($_selectedSize)' : 'Sync to Home Screen',
                onPressed: () async {
                  final reminders = HorizonSupabaseService.instance.reminders;
                  await HorizonWidgetBridge.syncMetrics(
                    breathScore: displayScore,
                    streakDays: displayStreak,
                    todayMinutes: progress.todayMinutes,
                    dailyGoalMinutes: 5,
                    nextReminder: reminders.isNotEmpty
                        ? '${reminders.first.label} ${reminders.first.timeLabel}'
                        : 'No reminder',
                    themeMode: horizonThemeNotifier.value.name,
                  );
                  if (mounted) {
                    setState(() => _synced = true);
                  }
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _LevelChipCard extends StatelessWidget {
  final String title;
  final String subtitle;
  final double progress;

  const _LevelChipCard({
    required this.title,
    required this.subtitle,
    required this.progress,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: HorizonColors.cardFill,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.white.withValues(alpha: 0.12)),
      ),
      child: Row(
        children: [
          SizedBox(
            width: 24,
            height: 24,
            child: CircularProgressIndicator(
              value: progress,
              strokeWidth: 2.5,
              backgroundColor: Colors.white.withValues(alpha: 0.12),
              valueColor:
                  const AlwaysStoppedAnimation(HorizonColors.accentAmber),
            ),
          ),
          const SizedBox(width: 10),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 13.5,
                  fontFamily: 'Inter',
                  fontWeight: FontWeight.w600,
                ),
              ),
              Text(
                subtitle,
                style: const TextStyle(
                  color: HorizonColors.mutedText,
                  fontSize: 10.5,
                  fontFamily: 'Inter',
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _CompareProgressRow extends StatelessWidget {
  final String label;
  final int percent;
  final List<Color> colors;

  const _CompareProgressRow({
    required this.label,
    required this.percent,
    required this.colors,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        SizedBox(
          width: 72,
          child: Text(
            label,
            style: const TextStyle(
              color: HorizonColors.mutedText,
              fontSize: 11.5,
              fontFamily: 'Inter',
            ),
          ),
        ),
        Expanded(
          child: Container(
            height: 18,
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.06),
              borderRadius: BorderRadius.circular(999),
            ),
            alignment: Alignment.centerLeft,
            child: FractionallySizedBox(
              widthFactor: (percent / 100).clamp(0.1, 1.0),
              child: Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(colors: colors),
                  borderRadius: BorderRadius.circular(999),
                ),
              ),
            ),
          ),
        ),
        const SizedBox(width: 10),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: 0.08),
            borderRadius: BorderRadius.circular(999),
          ),
          child: Text(
            '$percent%',
            style: const TextStyle(
              color: Colors.white,
              fontSize: 11,
              fontFamily: 'Inter',
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ],
    );
  }
}

class _InsightsBarChartPainter extends CustomPainter {
  final List<DateTime> sessionDates;

  const _InsightsBarChartPainter({required this.sessionDates});

  @override
  void paint(Canvas canvas, Size size) {
    // Aggregate real session counts across the last 14 days (oldest left -> today right).
    const int days = 14;
    final today = DateTime.now();
    final counts = List<int>.filled(days, 0);
    for (final d in sessionDates) {
      final diff = DateTime(today.year, today.month, today.day)
          .difference(DateTime(d.year, d.month, d.day))
          .inDays;
      if (diff >= 0 && diff < days) {
        counts[(days - 1) - diff]++;
      }
    }
    final maxCount = counts.fold<int>(1, (a, b) => a > b ? a : b);
    final barW = size.width / (days * 1.7);

    for (int i = 0; i < days; i++) {
      final ratio = counts[i] == 0 ? 0.12 : (0.28 + 0.72 * (counts[i] / maxCount));
      final h = size.height * ratio;
      final x = i * (size.width / days);
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(x, size.height - h, barW, h),
          const Radius.circular(3),
        ),
        Paint()
          ..shader = LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: counts[i] > 0
                ? const [Color(0xFF90BDFF), Color(0xFF1D4EE8)]
                : [
                    Colors.white.withValues(alpha: 0.18),
                    Colors.white.withValues(alpha: 0.06),
                  ],
          ).createShader(Rect.fromLTWH(x, size.height - h, barW, h)),
      );
    }
  }

  @override
  bool shouldRepaint(covariant _InsightsBarChartPainter oldDelegate) =>
      oldDelegate.sessionDates != sessionDates;
}

class _LungDialPainter extends CustomPainter {
  final int score;

  const _LungDialPainter({required this.score});

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final outer = size.width / 2 - 4;
    const count = 60;
    final active = ((score / 100.0) * count).round();

    for (int i = 0; i < count; i++) {
      final angle = -math.pi / 2 + (i / count) * math.pi * 2;
      final major = i % 5 == 0;
      final inner = outer - (major ? 14 : 9);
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
          ..strokeWidth = major ? 2.4 : 1.5
          ..strokeCap = StrokeCap.round,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _LungDialPainter oldDelegate) =>
      oldDelegate.score != score;
}

class _ExhaleTrendPainter extends CustomPainter {
  final List<double> samples;

  const _ExhaleTrendPainter({required this.samples});

  @override
  void paint(Canvas canvas, Size size) {
    if (samples.isEmpty) {
      final basePaint = Paint()
        ..color = Colors.white.withValues(alpha: 0.16)
        ..strokeWidth = 1.5;
      canvas.drawLine(
        Offset(0, size.height * 0.65),
        Offset(size.width, size.height * 0.65),
        basePaint,
      );
      return;
    }

    final pts = <Offset>[];
    final maxVal = math.max(15.0, samples.reduce(math.max));
    if (samples.length == 1) {
      final y = size.height * (1.0 - (samples.first / maxVal).clamp(0.15, 0.9));
      pts.add(Offset(0, y));
      pts.add(Offset(size.width, y));
    } else {
      for (int i = 0; i < samples.length; i++) {
        final x = (i / (samples.length - 1)) * size.width;
        final y = size.height * (1.0 - (samples[i] / maxVal).clamp(0.12, 0.92));
        pts.add(Offset(x, y));
      }
    }

    final path = Path()..moveTo(pts.first.dx, pts.first.dy);
    for (int i = 1; i < pts.length; i++) {
      final midX = (pts[i - 1].dx + pts[i].dx) / 2;
      path.cubicTo(
        midX,
        pts[i - 1].dy,
        midX,
        pts[i].dy,
        pts[i].dx,
        pts[i].dy,
      );
    }

    final fillPath = Path.from(path)
      ..lineTo(size.width, size.height)
      ..lineTo(0, size.height)
      ..close();

    canvas.drawPath(
      fillPath,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            HorizonColors.accentPink.withValues(alpha: 0.35),
            Colors.transparent,
          ],
        ).createShader(Offset.zero & size),
    );

    canvas.drawPath(
      path,
      Paint()
        ..color = HorizonColors.accentPink
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.4
        ..strokeCap = StrokeCap.round,
    );

    canvas.drawCircle(
      pts.last,
      4.5,
      Paint()..color = Colors.white,
    );
  }

  @override
  bool shouldRepaint(covariant _ExhaleTrendPainter oldDelegate) =>
      oldDelegate.samples != samples;
}
