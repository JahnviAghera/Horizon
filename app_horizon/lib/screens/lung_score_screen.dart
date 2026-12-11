import 'dart:math' as math;
import 'package:app_horizon/models/onboarding_flow_data.dart';
import 'package:app_horizon/screens/breathingtest.dart';
import 'package:app_horizon/screens/horizon_primary_button.dart';
import 'package:app_horizon/screens/reminder_time_screen.dart';
import 'package:app_horizon/widgets/horizon_background.dart';
import 'package:flutter/material.dart';

/// Screen 4 of the flow: Lung health score & exhale duration summary.
class LungScoreScreen extends StatelessWidget {
  final OnboardingFlowData flowData;

  const LungScoreScreen({
    super.key,
    this.flowData = const OnboardingFlowData(),
  });

  @override
  Widget build(BuildContext context) {
    final secondsText = flowData.exhaleSeconds.toStringAsFixed(1);
    final score = flowData.lungScore;
    final totalBreaths = flowData.recommendedBreathsTotal;

    return HorizonBackground(
      child: HorizonResponsiveColumn(
        padding: const EdgeInsets.fromLTRB(24, 18, 24, 18),
        children: [
              const Spacer(),
              // Exhale duration headline
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    secondsText,
                    style: const TextStyle(
                      color: HorizonColors.accentPink,
                      fontSize: 44,
                      fontFamily: 'Inter',
                      fontWeight: FontWeight.w700,
                      height: 1.0,
                      letterSpacing: -1.2,
                    ),
                  ),
                  const SizedBox(width: 6),
                  const Padding(
                    padding: EdgeInsets.only(top: 6),
                    child: Text(
                      'SECONDS',
                      style: TextStyle(
                        color: HorizonColors.accentPink,
                        fontSize: 11,
                        fontFamily: 'Inter',
                        fontWeight: FontWeight.w700,
                        letterSpacing: 0.6,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              const Text(
                'Your Lung Health Score is',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: HorizonColors.secondaryText,
                  fontSize: 15,
                  fontFamily: 'Inter',
                  fontWeight: FontWeight.w500,
                ),
              ),
              const SizedBox(height: 22),

              // Radial score gauge
              SizedBox(
                width: 194,
                height: 194,
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    CustomPaint(
                      size: const Size(194, 194),
                      painter: _RadialScoreGaugePainter(score: score),
                    ),
                    Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          '$score',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 48,
                            fontFamily: 'Inter',
                            fontWeight: FontWeight.w700,
                            height: 1.0,
                            letterSpacing: -1.5,
                          ),
                        ),
                        const SizedBox(height: 4),
                        const Text(
                          'out of 100',
                          style: TextStyle(
                            color: HorizonColors.secondaryText,
                            fontSize: 12,
                            fontFamily: 'Inter',
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 28),

              // Two side-by-side metric cards
              Row(
                children: [
                  Expanded(
                    child: _MetricCard(
                      label: 'LUNG TEST',
                      value: secondsText,
                      unit: 'SEC',
                      gradientColors: const [
                        Color(0xFF28CBD2),
                        Color(0xFF0E6C80),
                      ],
                      graphic: CustomPaint(
                        size: const Size(64, 34),
                        painter: _ArcMeterPainter(),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _MetricCard(
                      label: 'BREATHS',
                      value: '$totalBreaths',
                      unit: 'TOTAL',
                      gradientColors: const [
                        Color(0xFFF65695),
                        Color(0xFFAC1B5A),
                      ],
                      graphic: CustomPaint(
                        size: const Size(64, 34),
                        painter: _WaveGraphicPainter(),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 20),

              const Text(
                'We’ll show you what this means and how\nto improve it after sign up',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: HorizonColors.mutedText,
                  fontSize: 13,
                  fontFamily: 'Inter',
                  fontWeight: FontWeight.w500,
                  height: 1.4,
                ),
              ),
              const Spacer(flex: 2),

              HorizonPrimaryButton(
                label: 'Save and Continue',
                onPressed: () {
                  Navigator.pushReplacement(
                    context,
                    MaterialPageRoute(
                      builder: (_) => ReminderTimeScreen(flowData: flowData),
                    ),
                  );
                },
              ),
              const SizedBox(height: 12),

              GestureDetector(
                onTap: () {
                  Navigator.pushReplacement(
                    context,
                    MaterialPageRoute(
                      builder: (_) => BreathingTest(flowData: flowData),
                    ),
                  );
                },
                child: const Text.rich(
                  TextSpan(
                    children: [
                      TextSpan(
                        text: 'Want to retest? ',
                        style: TextStyle(
                          color: HorizonColors.mutedText,
                          fontSize: 12,
                          fontFamily: 'Inter',
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      TextSpan(
                        text: 'Click here',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 12,
                          fontFamily: 'Inter',
                          fontWeight: FontWeight.w600,
                        ),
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

class _MetricCard extends StatelessWidget {
  final String label;
  final String value;
  final String unit;
  final List<Color> gradientColors;
  final Widget graphic;

  const _MetricCard({
    required this.label,
    required this.value,
    required this.unit,
    required this.gradientColors,
    required this.graphic,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 88,
      padding: const EdgeInsets.fromLTRB(14, 12, 12, 12),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(18),
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: gradientColors,
        ),
        border: Border.all(
          color: Colors.white.withValues(alpha: 0.16),
          width: 1,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: TextStyle(
              color: Colors.white.withValues(alpha: 0.85),
              fontSize: 10,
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
                  letterSpacing: -0.8,
                ),
              ),
              const SizedBox(width: 4),
              Padding(
                padding: const EdgeInsets.only(bottom: 3),
                child: Text(
                  unit,
                  style: TextStyle(
                    color: Colors.white.withValues(alpha: 0.8),
                    fontSize: 9,
                    fontFamily: 'Inter',
                    fontWeight: FontWeight.w700,
                    letterSpacing: 0.3,
                  ),
                ),
              ),
              const Spacer(),
              graphic,
            ],
          ),
        ],
      ),
    );
  }
}

class _RadialScoreGaugePainter extends CustomPainter {
  final int score;

  const _RadialScoreGaugePainter({required this.score});

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final outerRadius = size.width / 2 - 4;
    const int tickCount = 60;
    final int activeTicks = ((score / 100.0) * tickCount).round().clamp(1, tickCount);

    for (int i = 0; i < tickCount; i++) {
      final angle = -math.pi / 2 + (i / tickCount) * math.pi * 2;
      final bool isMajor = i % 5 == 0;
      final double innerRadius = outerRadius - (isMajor ? 14 : 9);

      final start = Offset(
        center.dx + innerRadius * math.cos(angle),
        center.dy + innerRadius * math.sin(angle),
      );
      final end = Offset(
        center.dx + outerRadius * math.cos(angle),
        center.dy + outerRadius * math.sin(angle),
      );

      final Color tickColor;
      if (i < activeTicks) {
        final t = i / math.max(1, activeTicks - 1);
        if (t < 0.45) {
          tickColor = Color.lerp(
            const Color(0xFFF5A04A),
            const Color(0xFF7BE495),
            t / 0.45,
          )!;
        } else {
          tickColor = Color.lerp(
            const Color(0xFF7BE495),
            const Color(0xFF36C8F4),
            (t - 0.45) / 0.55,
          )!;
        }
      } else {
        tickColor = Colors.white.withValues(alpha: 0.14);
      }

      canvas.drawLine(
        start,
        end,
        Paint()
          ..color = tickColor
          ..strokeWidth = isMajor ? 2.4 : 1.6
          ..strokeCap = StrokeCap.round,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _RadialScoreGaugePainter oldDelegate) =>
      oldDelegate.score != score;
}

class _ArcMeterPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final rect = Rect.fromLTWH(4, 6, size.width - 8, (size.height - 6) * 2);
    canvas.drawArc(
      rect,
      math.pi,
      math.pi,
      false,
      Paint()
        ..color = Colors.white.withValues(alpha: 0.85)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.2
        ..strokeCap = StrokeCap.round,
    );

    final angle = -math.pi * 0.25;
    final center = Offset(size.width / 2, size.height);
    final r = (size.width - 8) / 2;
    final dot = Offset(
      center.dx + r * math.cos(angle),
      center.dy + r * math.sin(angle),
    );
    canvas.drawCircle(dot, 4.5, Paint()..color = Colors.white);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _WaveGraphicPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final path = Path()
      ..moveTo(0, size.height * 0.58)
      ..cubicTo(
        size.width * 0.18,
        size.height * 0.15,
        size.width * 0.34,
        size.height * 0.15,
        size.width * 0.50,
        size.height * 0.55,
      )
      ..cubicTo(
        size.width * 0.66,
        size.height * 0.92,
        size.width * 0.82,
        size.height * 0.92,
        size.width,
        size.height * 0.48,
      );

    canvas.drawPath(
      path,
      Paint()
        ..color = Colors.white.withValues(alpha: 0.9)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.2
        ..strokeCap = StrokeCap.round,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
