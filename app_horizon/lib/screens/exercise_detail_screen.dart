import 'dart:math' as math;
import 'package:app_horizon/screens/breathing_exercises_screen.dart';
import 'package:app_horizon/screens/breathing_session_screen.dart';
import 'package:app_horizon/widgets/horizon_background.dart';
import 'package:flutter/material.dart';

/// Detail view for an individual breathing exercise (e.g. Calm, 4-7-8).
class ExerciseDetailScreen extends StatefulWidget {
  final BreathingExerciseItem exercise;
  final bool initiallyFavorited;
  final int currentStreak;
  final int totalSessions;
  final VoidCallback? onOpenCustomization;

  const ExerciseDetailScreen({
    super.key,
    required this.exercise,
    this.initiallyFavorited = false,
    this.currentStreak = 2,
    this.totalSessions = 0,
    this.onOpenCustomization,
  });

  @override
  State<ExerciseDetailScreen> createState() => _ExerciseDetailScreenState();
}

class _ExerciseDetailScreenState extends State<ExerciseDetailScreen> {
  late bool _favorited;
  late int _minutes;
  int _pageIndex = 0;

  late final List<String> _pages;

  @override
  void initState() {
    super.initState();
    _favorited = widget.initiallyFavorited;
    _minutes = widget.exercise.minutes;
    final name = widget.exercise.title;
    _pages = [
      '$name was designed to reduce stress and soothe the mind while lowering your heart rate and blood pressure.',
      'Sit up straight or lie down flat. On the inhale, expand your belly and lower ribs. Slowly deflate your belly on the exhale.',
      'Stay relaxed through your shoulders and jaw. Follow the glowing orb rhythm for $_minutes minutes.',
    ];
  }

  Future<void> _start() async {
    final completed = await Navigator.push<bool>(
      context,
      MaterialPageRoute(
        builder: (_) => BreathingSessionScreen(
          minutes: _minutes,
          inhaleSeconds: widget.exercise.inhaleSeconds,
          exhaleSeconds: widget.exercise.exhaleSeconds,
          currentStreak: widget.currentStreak,
          totalSessions: widget.totalSessions,
          title: widget.exercise.title,
        ),
      ),
    );
    if (!mounted) return;
    Navigator.pop(context, (favorited: _favorited, completed: completed == true));
  }

  @override
  Widget build(BuildContext context) {
    return HorizonBackground(
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 20),
          child: Column(
            children: [
              // Top bar: favorite heart, cadence pill, close button
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  _CircleIconButton(
                    icon: _favorited
                        ? Icons.favorite_rounded
                        : Icons.favorite_border_rounded,
                    iconColor: _favorited
                        ? HorizonColors.accentPink
                        : Colors.white,
                    onTap: () => setState(() => _favorited = !_favorited),
                  ),
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(
                        Icons.water_drop_outlined,
                        size: 14,
                        color: HorizonColors.accentAmber,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        '${widget.exercise.inhaleSeconds}',
                        style: const TextStyle(
                          color: HorizonColors.accentAmber,
                          fontSize: 20,
                          fontFamily: 'Inter',
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(width: 2),
                      const Text(
                        'IN',
                        style: TextStyle(
                          color: HorizonColors.accentAmber,
                          fontSize: 9,
                          fontFamily: 'Inter',
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(width: 14),
                      const Icon(
                        Icons.air_rounded,
                        size: 14,
                        color: HorizonColors.accentPink,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        '${widget.exercise.exhaleSeconds}',
                        style: const TextStyle(
                          color: HorizonColors.accentPink,
                          fontSize: 20,
                          fontFamily: 'Inter',
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(width: 2),
                      const Text(
                        'OUT',
                        style: TextStyle(
                          color: HorizonColors.accentPink,
                          fontSize: 9,
                          fontFamily: 'Inter',
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                  _CircleIconButton(
                    icon: Icons.close_rounded,
                    iconColor: const Color(0xFFD5EB78),
                    onTap: () => Navigator.pop(
                      context,
                      (favorited: _favorited, completed: false),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),

              Text(
                widget.exercise.title,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 30,
                  fontFamily: 'Inter',
                  fontWeight: FontWeight.w700,
                  letterSpacing: -0.7,
                ),
              ),
              const SizedBox(height: 12),

              // Swipeable / tappable 3-page instruction text
              SizedBox(
                height: 70,
                child: PageView.builder(
                  itemCount: _pages.length,
                  onPageChanged: (i) => setState(() => _pageIndex = i),
                  itemBuilder: (_, i) => Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    child: Text(
                      _pages[i],
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        color: HorizonColors.secondaryText,
                        fontSize: 13.5,
                        fontFamily: 'Inter',
                        height: 1.4,
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 6),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: List.generate(_pages.length, (i) {
                  final active = i == _pageIndex;
                  return AnimatedContainer(
                    duration: const Duration(milliseconds: 160),
                    width: active ? 14 : 5,
                    height: 5,
                    margin: const EdgeInsets.symmetric(horizontal: 3),
                    decoration: BoxDecoration(
                      color: active
                          ? Colors.white
                          : Colors.white.withValues(alpha: 0.3),
                      borderRadius: BorderRadius.circular(3),
                    ),
                  );
                }),
              ),
              const Spacer(),

              // Start orb + dotted ring + side controls
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  _CircleIconButton(
                    icon: Icons.graphic_eq_rounded,
                    size: 44,
                    onTap: widget.onOpenCustomization ?? () {},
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
                          painter: _DetailRingPainter(),
                        ),
                        GestureDetector(
                          onTap: _start,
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
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 14),
                  _CircleIconButton(
                    icon: Icons.tune_rounded,
                    size: 44,
                    onTap: widget.onOpenCustomization ?? () {},
                  ),
                ],
              ),
              const Spacer(),

              // Duration pill + tick ruler
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 14, vertical: 5),
                decoration: BoxDecoration(
                  color: HorizonColors.cardFill,
                  borderRadius: BorderRadius.circular(999),
                  border: Border.all(
                    color: Colors.white.withValues(alpha: 0.16),
                  ),
                ),
                child: Text(
                  '$_minutes min',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 12.5,
                    fontFamily: 'Inter',
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              const SizedBox(height: 10),
              SizedBox(
                height: 36,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: List.generate(15, (index) {
                    final m = index + 1;
                    final selected = m == _minutes;
                    return GestureDetector(
                      onTap: () => setState(() => _minutes = m),
                      behavior: HitTestBehavior.opaque,
                      child: Container(
                        width: 18,
                        alignment: Alignment.center,
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 140),
                          width: selected ? 14 : 2,
                          height: selected ? 30 : 12,
                          decoration: BoxDecoration(
                            color: selected
                                ? const Color(0xFF454664)
                                    .withValues(alpha: 0.9)
                                : (m < _minutes
                                    ? HorizonColors.accentBlue
                                    : Colors.white.withValues(alpha: 0.2)),
                            borderRadius:
                                BorderRadius.circular(selected ? 7 : 2),
                            border: selected
                                ? Border.all(
                                    color: Colors.white.withValues(alpha: 0.35),
                                  )
                                : null,
                          ),
                        ),
                      ),
                    );
                  }),
                ),
              ),
              const SizedBox(height: 8),
            ],
          ),
        ),
      ),
    );
  }
}

class _CircleIconButton extends StatelessWidget {
  final IconData icon;
  final Color iconColor;
  final double size;
  final VoidCallback onTap;

  const _CircleIconButton({
    required this.icon,
    this.iconColor = Colors.white,
    this.size = 36,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      customBorder: const CircleBorder(),
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: HorizonColors.cardFill.withValues(alpha: 0.88),
          border: Border.all(color: Colors.white.withValues(alpha: 0.14)),
        ),
        child: Icon(icon, color: iconColor, size: size * 0.48),
      ),
    );
  }
}

class _DetailRingPainter extends CustomPainter {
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
