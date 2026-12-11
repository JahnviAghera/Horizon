import 'dart:math' as math;
import 'package:app_horizon/models/onboarding_flow_data.dart';
import 'package:app_horizon/screens/auth_screen.dart';
import 'package:app_horizon/screens/horizon_primary_button.dart';
// Paywall temporarily disconnected per product launch setting; kept import commented for quick restore.
// import 'package:app_horizon/screens/paywall_screen.dart';
import 'package:app_horizon/widgets/horizon_background.dart';
import 'package:flutter/material.dart';

/// Screen 10 of the flow: Personalized custom plan reveal.
class CustomPlanScreen extends StatelessWidget {
  final OnboardingFlowData flowData;

  const CustomPlanScreen({
    super.key,
    this.flowData = const OnboardingFlowData(),
  });

  @override
  Widget build(BuildContext context) {
    return HorizonBackground(
      warmHorizonGlow: true,
      child: HorizonResponsiveColumn(
        padding: const EdgeInsets.fromLTRB(24, 16, 24, 18),
        children: [
          const HorizonLogo(),
          const SizedBox(height: 28),
          const Text(
            'Your custom plan\nis ready',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: Colors.white,
              fontSize: 30,
              fontFamily: 'Inter',
              fontWeight: FontWeight.w700,
              height: 1.18,
              letterSpacing: -0.8,
            ),
          ),
          const Spacer(),

          // Orbital dashed arc + benefit pills
          SizedBox(
            width: double.infinity,
            child: Stack(
              alignment: Alignment.center,
              children: [
                Positioned.fill(
                  child: CustomPaint(painter: _OrbitalDashedArcPainter()),
                ),
                const Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        _PlanChip(label: 'Fall Asleep Faster'),
                        SizedBox(width: 8),
                        _PlanChip(label: 'Wake Up Refreshed'),
                      ],
                    ),
                    SizedBox(height: 16),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        _PlanChip(
                          label: 'Get Amazing Sleep',
                          highlighted: true,
                        ),
                        _PlanChip(label: 'Increase HRV'),
                      ],
                    ),
                  ],
                ),
              ],
            ),
          ),
          const Spacer(),

          // Purple summary card ("YOUR PLAN" / "5 MIN A DAY" + tick meter)
          Container(
            width: 244,
            padding: const EdgeInsets.fromLTRB(18, 16, 18, 18),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(20),
              gradient: const LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  Color(0xFFE9A342),
                  Color(0xFFB45A1C),
                ],
              ),
              border: Border.all(
                color: Colors.white.withValues(alpha: 0.24),
              ),
              boxShadow: [
                BoxShadow(
                  color: const Color(0xFFE9A342).withValues(alpha: 0.35),
                  blurRadius: 32,
                  offset: const Offset(0, 12),
                ),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'YOUR PLAN',
                  style: TextStyle(
                    color: Colors.white.withValues(alpha: 0.85),
                    fontSize: 10,
                    fontFamily: 'Inter',
                    fontWeight: FontWeight.w700,
                    letterSpacing: 0.8,
                  ),
                ),
                const SizedBox(height: 10),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    const Text(
                      '5',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 30,
                        fontFamily: 'Inter',
                        fontWeight: FontWeight.w700,
                        height: 1.0,
                      ),
                    ),
                    const SizedBox(width: 6),
                    Text(
                      'MIN A DAY',
                      style: TextStyle(
                        color: Colors.white.withValues(alpha: 0.85),
                        fontSize: 9.5,
                        fontFamily: 'Inter',
                        fontWeight: FontWeight.w700,
                        letterSpacing: 0.4,
                      ),
                    ),
                    const Spacer(),
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: List.generate(13, (i) {
                        final active = i < 8;
                        return Container(
                          width: 2.5,
                          height: 13,
                          margin: const EdgeInsets.symmetric(horizontal: 1.5),
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(1.5),
                            color: active
                                ? Colors.white
                                : Colors.white.withValues(alpha: 0.3),
                          ),
                        );
                      }),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),

          const HorizonLaurelBadge(
            title: 'Personalized Plan',
            subtitle: 'Tailored to your daily goal',
          ),

          const Spacer(),

          SizedBox(
            height: 28,
            width: double.infinity,
            child: CustomPaint(painter: _HorizonArcPainter()),
          ),
          const SizedBox(height: 12),

          HorizonPrimaryButton(
            label: 'Let’s Go',
            onPressed: () {
              // Paywall bypassed for now so users proceed directly to Auth/Practice setup:
              // Navigator.pushReplacement(
              //   context,
              //   MaterialPageRoute(
              //     builder: (_) => PaywallScreen(flowData: flowData),
              //   ),
              // );
              Navigator.pushReplacement(
                context,
                MaterialPageRoute(
                  builder: (_) => AuthScreen(flowData: flowData),
                ),
              );
            },
          ),
        ],
      ),
    );
  }
}

class _PlanChip extends StatelessWidget {
  final String label;
  final bool highlighted;

  const _PlanChip({
    required this.label,
    this.highlighted = false,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
      decoration: BoxDecoration(
        color: highlighted
            ? Colors.white
            : const Color(0xFF1A1937).withValues(alpha: 0.82),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(
          color: highlighted
              ? Colors.white
              : Colors.white.withValues(alpha: 0.24),
        ),
      ),
      child: Text(
        label,
        style: TextStyle(
          color: highlighted ? const Color(0xFF0E0D28) : Colors.white,
          fontSize: 12.5,
          fontFamily: 'Inter',
          fontWeight: FontWeight.w600,
          letterSpacing: -0.2,
        ),
      ),
    );
  }
}

class _OrbitalDashedArcPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height * 1.45);
    final radius = size.width * 0.56;
    final paint = Paint()
      ..color = Colors.white.withValues(alpha: 0.16)
      ..strokeWidth = 1.0
      ..style = PaintingStyle.stroke;

    const int dashes = 48;
    for (int i = 0; i < dashes; i++) {
      final angle = math.pi + (i / dashes) * math.pi;
      if (i % 2 == 0) {
        final p1 = Offset(
          center.dx + radius * math.cos(angle),
          center.dy + radius * math.sin(angle),
        );
        final p2 = Offset(
          center.dx + radius * math.cos(angle + 0.03),
          center.dy + radius * math.sin(angle + 0.03),
        );
        canvas.drawLine(p1, p2, paint);
      }
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _HorizonArcPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, -size.height * 3.8);
    final radius = size.width * 0.62;
    final paint = Paint()
      ..color = Colors.white.withValues(alpha: 0.18)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.0;

    const int dashes = 38;
    for (int i = 0; i < dashes; i++) {
      if (i % 2 != 0) continue;
      final a1 = math.pi * 0.22 + (i / dashes) * (math.pi * 0.56);
      final a2 = a1 + 0.025;
      canvas.drawLine(
        Offset(center.dx + radius * math.cos(a1), center.dy + radius * math.sin(a1)),
        Offset(center.dx + radius * math.cos(a2), center.dy + radius * math.sin(a2)),
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
