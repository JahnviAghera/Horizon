import 'package:app_horizon/screens/horizon_primary_button.dart';
import 'package:app_horizon/services/supabase_service.dart';
import 'package:app_horizon/widgets/horizon_background.dart';
import 'package:flutter/material.dart';
import 'package:lucide_icons/lucide_icons.dart';

/// Level Up celebration screen backed by `assets/images/Light Portal.png`.
class LevelUpScreen extends StatelessWidget {
  final int? level;

  const LevelUpScreen({super.key, this.level});

  @override
  Widget build(BuildContext context) {
    final progress = HorizonSupabaseService.instance.progress;
    final resolvedLevel = level ?? progress.level;

    return Scaffold(
      backgroundColor: HorizonColors.skyBottom,
      body: Stack(
        fit: StackFit.expand,
        children: [
          Positioned.fill(
            child: Image.asset(
              'assets/images/Light Portal.png',
              fit: BoxFit.cover,
            ),
          ),
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(24, 24, 24, 20),
              child: Column(
                children: [
                  const Spacer(),
                  const Text(
                    'LEVEL UP',
                    style: TextStyle(
                      color: HorizonColors.secondaryText,
                      fontSize: 10.5,
                      fontFamily: 'Inter',
                      fontWeight: FontWeight.w700,
                      letterSpacing: 1.2,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Level $resolvedLevel',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 38,
                      fontFamily: 'Inter',
                      fontWeight: FontWeight.w700,
                      letterSpacing: -1.0,
                    ),
                  ),
                  const Spacer(),
                  Text(
                    'You’ve practiced ${progress.totalMinutes} minutes across\n${progress.totalSessions} sessions.',
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      color: HorizonColors.secondaryText,
                      fontSize: 13.5,
                      fontFamily: 'Inter',
                      height: 1.4,
                    ),
                  ),
                  const SizedBox(height: 22),
                  HorizonPrimaryButton(
                    label: 'Continue',
                    onPressed: () => Navigator.pop(context),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Real-progress achievements badge grid computed from [HorizonSupabaseService].
class AchievementsScreen extends StatelessWidget {
  final int? level;
  final int? streakDays;

  const AchievementsScreen({
    super.key,
    this.level,
    this.streakDays,
  });

  @override
  Widget build(BuildContext context) {
    final progress = HorizonSupabaseService.instance.progress;
    final resolvedLevel = level ?? progress.level;
    final resolvedStreak = streakDays ?? progress.streakDays;

    final badges = [
      (
        title: 'First Breath',
        icon: LucideIcons.sparkles,
        color: const Color(0xFF3878F7),
        earned: progress.totalSessions >= 1,
      ),
      (
        title: '3-Day Streak',
        icon: LucideIcons.flame,
        color: const Color(0xFFF2612E),
        earned: resolvedStreak >= 3,
      ),
      (
        title: 'Lung Calibrated',
        icon: LucideIcons.wind,
        color: const Color(0xFF28B5C9),
        earned: progress.lungScore != null,
      ),
      (
        title: '5 Sessions',
        icon: LucideIcons.activity,
        color: const Color(0xFFEF508D),
        earned: progress.totalSessions >= 5,
      ),
      (
        title: '7-Day Streak',
        icon: LucideIcons.trophy,
        color: const Color(0xFFF5B731),
        earned: resolvedStreak >= 7,
      ),
      (
        title: '100 Breaths',
        icon: LucideIcons.waves,
        color: const Color(0xFFD67B2E),
        earned: progress.totalBreaths >= 100,
      ),
      (
        title: 'Hour of Calm',
        icon: LucideIcons.moon,
        color: const Color(0xFF1D3525),
        earned: progress.totalMinutes >= 60,
      ),
      (
        title: '14-Day Streak',
        icon: LucideIcons.sun,
        color: const Color(0xFF3E2219),
        earned: resolvedStreak >= 14,
      ),
      (
        title: 'Research Ally',
        icon: LucideIcons.flaskConical,
        color: const Color(0xFF161F3E),
        earned: HorizonSupabaseService.instance.consent.researchOptIn,
      ),
    ];
    final earnedCount = badges.where((b) => b.earned).length;

    return HorizonBackground(
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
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
                    'Achievements',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 16,
                      fontFamily: 'Inter',
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),

              // Level progress pill
              Container(
                height: 26,
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.08),
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 14),
                      decoration: BoxDecoration(
                        color: HorizonColors.accentBlue,
                        borderRadius: BorderRadius.circular(999),
                      ),
                      alignment: Alignment.center,
                      child: Text(
                        'Level $resolvedLevel',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 11.5,
                          fontFamily: 'Inter',
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                    const Spacer(),
                    Padding(
                      padding: const EdgeInsets.only(right: 12),
                      child: Text(
                        '${progress.minutesIntoCurrentLevel} / ${progress.levelGoalMinutes} min',
                        style: const TextStyle(
                          color: HorizonColors.mutedText,
                          fontSize: 11,
                          fontFamily: 'Inter',
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 10),

              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    '$earnedCount of ${badges.length} earned',
                    style: const TextStyle(
                      color: HorizonColors.mutedText,
                      fontSize: 12,
                      fontFamily: 'Inter',
                    ),
                  ),
                  TextButton(
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) =>
                              StreakShareScreen(streakDays: resolvedStreak),
                        ),
                      );
                    },
                    child: const Text('Streak Share'),
                  ),
                ],
              ),
              const SizedBox(height: 10),

              Expanded(
                child: GridView.builder(
                  physics: const BouncingScrollPhysics(),
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 3,
                    mainAxisSpacing: 16,
                    crossAxisSpacing: 14,
                    childAspectRatio: 0.80,
                  ),
                  itemCount: badges.length,
                  itemBuilder: (_, i) {
                    final b = badges[i];
                    return GestureDetector(
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => LevelUpScreen(level: resolvedLevel),
                          ),
                        );
                      },
                      child: Column(
                        children: [
                          Expanded(
                            child: Container(
                              decoration: BoxDecoration(
                                color: HorizonColors.cardFill,
                                borderRadius: BorderRadius.circular(20),
                                border: Border.all(
                                  color: b.earned
                                      ? b.color.withValues(alpha: 0.75)
                                      : Colors.white.withValues(alpha: 0.08),
                                  width: b.earned ? 1.5 : 1.0,
                                ),
                              ),
                              alignment: Alignment.center,
                              child: Container(
                                width: 52,
                                height: 52,
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  gradient: b.earned
                                      ? LinearGradient(
                                          begin: Alignment.topLeft,
                                          end: Alignment.bottomRight,
                                          colors: [
                                            b.color,
                                            b.color.withValues(alpha: 0.55),
                                          ],
                                        )
                                      : null,
                                  color: b.earned
                                      ? null
                                      : Colors.white.withValues(alpha: 0.05),
                                  border: Border.all(
                                    color: b.earned
                                        ? Colors.white.withValues(alpha: 0.65)
                                        : Colors.white.withValues(alpha: 0.14),
                                    width: 2,
                                  ),
                                  boxShadow: b.earned
                                      ? [
                                          BoxShadow(
                                            color: b.color.withValues(alpha: 0.45),
                                            blurRadius: 14,
                                          ),
                                        ]
                                      : null,
                                ),
                                alignment: Alignment.center,
                                child: Icon(
                                  b.earned ? b.icon : LucideIcons.lock,
                                  color: b.earned
                                      ? Colors.white
                                      : Colors.white.withValues(alpha: 0.35),
                                  size: 22,
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            b.title,
                            textAlign: TextAlign.center,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              color: b.earned
                                  ? Colors.white
                                  : HorizonColors.mutedText,
                              fontSize: 11,
                              fontWeight: b.earned ? FontWeight.w600 : FontWeight.w400,
                              fontFamily: 'Inter',
                            ),
                          ),
                        ],
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Streak milestone + Light Portal share card screen backed by real session dates.
class StreakShareScreen extends StatefulWidget {
  final int? streakDays;

  const StreakShareScreen({super.key, this.streakDays});

  @override
  State<StreakShareScreen> createState() => _StreakShareScreenState();
}

class _StreakShareScreenState extends State<StreakShareScreen> {
  bool _shareMode = false;

  @override
  Widget build(BuildContext context) {
    final progress = HorizonSupabaseService.instance.progress;
    final resolvedStreak = widget.streakDays ?? progress.streakDays;

    if (_shareMode) {
      return HorizonBackground(
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(24, 12, 24, 20),
            child: Column(
              children: [
                Align(
                  alignment: Alignment.centerRight,
                  child: IconButton(
                    onPressed: () => Navigator.pop(context),
                    icon: const Icon(
                      LucideIcons.x,
                      color: Color(0xFFD5EB78),
                    ),
                  ),
                ),
                const Spacer(),
                Container(
                  width: 256,
                  height: 356,
                  clipBehavior: Clip.antiAlias,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(28),
                    border: Border.all(
                      color: Colors.white.withValues(alpha: 0.24),
                      width: 1.4,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: HorizonColors.accentAmber.withValues(alpha: 0.22),
                        blurRadius: 34,
                        spreadRadius: 2,
                      ),
                    ],
                  ),
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      Image.asset(
                        'assets/images/Light Portal.png',
                        fit: BoxFit.cover,
                      ),
                      DecoratedBox(
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                            colors: [
                              HorizonColors.skyTop.withValues(alpha: 0.35),
                              Colors.black.withValues(alpha: 0.38),
                            ],
                          ),
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 20,
                          vertical: 22,
                        ),
                        child: Column(
                          children: [
                            const HorizonLogo(fontSize: 15),
                            const Spacer(),
                            Container(
                              width: 68,
                              height: 68,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                gradient: const LinearGradient(
                                  begin: Alignment.topLeft,
                                  end: Alignment.bottomRight,
                                  colors: [
                                    HorizonColors.accentAmber,
                                    Color(0xFFD67B2E),
                                  ],
                                ),
                                border: Border.all(
                                  color: Colors.white.withValues(alpha: 0.8),
                                  width: 2,
                                ),
                              ),
                              alignment: Alignment.center,
                              child: const Icon(
                                LucideIcons.flame,
                                color: Colors.white,
                                size: 30,
                              ),
                            ),
                            const SizedBox(height: 14),
                            Text(
                              '$resolvedStreak',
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
                              'DAY STREAK',
                              style: TextStyle(
                                color: HorizonColors.portalWarm,
                                fontSize: 11.5,
                                fontWeight: FontWeight.w700,
                                letterSpacing: 1.1,
                                fontFamily: 'Inter',
                              ),
                            ),
                            const Spacer(),
                            Text(
                              progress.displayName,
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 12.5,
                                fontWeight: FontWeight.w600,
                                fontFamily: 'Inter',
                              ),
                            ),
                            const SizedBox(height: 2),
                            const Text(
                              'Breathwork calibrated to your lungs',
                              style: TextStyle(
                                color: HorizonColors.secondaryText,
                                fontSize: 10,
                                fontFamily: 'Inter',
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                const Spacer(),
                const Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    _ShareOption(icon: LucideIcons.share2, label: 'Share'),
                    _ShareOption(icon: LucideIcons.mail, label: 'Message'),
                    _ShareOption(icon: LucideIcons.sparkles, label: 'Story'),
                    _ShareOption(icon: LucideIcons.heart, label: 'Save'),
                  ],
                ),
                const Spacer(),
                SizedBox(
                  width: double.infinity,
                  height: 52,
                  child: ElevatedButton(
                    onPressed: () => Navigator.pop(context),
                    style: ElevatedButton.styleFrom(
                      elevation: 0,
                      backgroundColor: HorizonColors.cardFill,
                      foregroundColor: Colors.white,
                      shape: const StadiumBorder(),
                    ),
                    child: const Text('Done'),
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    }

    // Highlight weekdays within the current Sunday..Saturday window that have recorded sessions.
    final now = DateTime.now();
    final weekStart = now.subtract(Duration(days: now.weekday % 7));
    final practicedIndices = <int>{};
    for (final d in progress.sessionDates) {
      final diff = DateTime(d.year, d.month, d.day)
          .difference(DateTime(weekStart.year, weekStart.month, weekStart.day))
          .inDays;
      if (diff >= 0 && diff < 7) {
        practicedIndices.add(diff);
      }
    }

    const dayLetters = ['S', 'M', 'T', 'W', 'T', 'F', 'S'];

    return HorizonBackground(
      warmHorizonGlow: true,
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(24, 24, 24, 20),
          child: Column(
            children: [
              const Spacer(),
              const Icon(
                LucideIcons.flame,
                size: 84,
                color: HorizonColors.accentAmber,
              ),
              const Spacer(),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '$resolvedStreak',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 64,
                      fontFamily: 'Inter',
                      fontWeight: FontWeight.w700,
                      height: 1.0,
                    ),
                  ),
                  const SizedBox(width: 6),
                  const Padding(
                    padding: EdgeInsets.only(top: 10),
                    child: Text(
                      'DAY STREAK',
                      style: TextStyle(
                        color: HorizonColors.accentAmber,
                        fontSize: 10,
                        fontFamily: 'Inter',
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 18),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                decoration: BoxDecoration(
                  color: HorizonColors.cardFill,
                  borderRadius: BorderRadius.circular(999),
                  border:
                      Border.all(color: Colors.white.withValues(alpha: 0.14)),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: List.generate(7, (idx) {
                    final active = practicedIndices.contains(idx);
                    return Container(
                      width: 28,
                      height: 28,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        border: active
                            ? Border.all(color: const Color(0xFF52E5A8))
                            : null,
                      ),
                      alignment: Alignment.center,
                      child: Text(
                        dayLetters[idx],
                        style: TextStyle(
                          color: active
                              ? Colors.white
                              : HorizonColors.mutedText,
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    );
                  }),
                ),
              ),
              const SizedBox(height: 16),
              Text(
                resolvedStreak > 0
                    ? 'Keep your daily breathing momentum\ngoing tomorrow.'
                    : 'Complete your first session today\nto start a streak.',
                textAlign: TextAlign.center,
                style: const TextStyle(
                  color: HorizonColors.mutedText,
                  fontSize: 13,
                  fontFamily: 'Inter',
                  height: 1.4,
                ),
              ),
              const Spacer(),
              HorizonPrimaryButton(
                label: 'Share Streak',
                onPressed: () => setState(() => _shareMode = true),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ShareOption extends StatelessWidget {
  final IconData icon;
  final String label;

  const _ShareOption({required this.icon, required this.label});

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 44,
          height: 44,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: HorizonColors.cardFill,
            border: Border.all(color: Colors.white.withValues(alpha: 0.14)),
          ),
          child: Icon(icon, color: Colors.white, size: 18),
        ),
        const SizedBox(height: 6),
        Text(
          label,
          style: const TextStyle(
            color: HorizonColors.mutedText,
            fontSize: 11,
            fontFamily: 'Inter',
          ),
        ),
      ],
    );
  }
}
