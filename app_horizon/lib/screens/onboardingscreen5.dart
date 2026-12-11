
import 'package:app_horizon/models/onboarding_flow_data.dart';
import 'package:app_horizon/screens/onboardingscreen6.dart';
import 'package:app_horizon/widgets/horizon_background.dart';
import 'package:flutter/material.dart';

// ======================================================
// ONBOARDING 5 — NEUROSCIENCE / PROGRESS
// ======================================================

class Onboarding5 extends StatelessWidget {
  final VoidCallback? onContinue;
  final OnboardingFlowData flowData;

  const Onboarding5({
    super.key,
    this.onContinue,
    this.flowData = const OnboardingFlowData(),
  });

  static const Color secondaryText = HorizonColors.secondaryText;

  void _continue(BuildContext context) {
    if (onContinue != null) {
      onContinue!();
      return;
    }

    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (_) => Onboarding6(flowData: flowData),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return HorizonBackground(
      child: SafeArea(
        child: Column(
          children: [
            // Logo
            const Padding(
              padding: EdgeInsets.only(top: 16),
              child: HorizonLogo(),
            ),

                // Main content
                Expanded(
                  child: SingleChildScrollView(
                    physics: const BouncingScrollPhysics(),
                    padding: const EdgeInsets.fromLTRB(
                      24, 32, 24, 20,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        // Heading
                        const Text(
                          'Horizon rewires your\nnervous system fast',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 27,
                            fontFamily: 'Inter',
                            fontWeight: FontWeight.w700,
                            height: 1.25,
                            letterSpacing: -0.8,
                          ),
                        ),

                        const SizedBox(height: 32),

                        // Graph card
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.fromLTRB(
                            18, 18, 18, 22,
                          ),
                          decoration: BoxDecoration(
                            color: const Color(0xFF0E1630),
                            borderRadius: BorderRadius.circular(26),
                            border: Border.all(
                              color: Colors.white.withValues(
                                alpha: 0.10,
                              ),
                            ),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              SizedBox(
                                height: 190,
                                width: double.infinity,
                                child: CustomPaint(
                                  painter: _ProgressGraphPainter(),
                                ),
                              ),

                              const SizedBox(height: 8),

                              // Days
                              const Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Text(
                                    'Day 1',
                                    style: TextStyle(
                                      color: Color(0xFF8582B7),
                                      fontSize: 11,
                                      fontFamily: 'Inter',
                                      fontWeight: FontWeight.w500,
                                    ),
                                  ),
                                  Text(
                                    'Day 7',
                                    style: TextStyle(
                                      color: Color(0xFF8582B7),
                                      fontSize: 11,
                                      fontFamily: 'Inter',
                                      fontWeight: FontWeight.w500,
                                    ),
                                  ),
                                ],
                              ),

                              const SizedBox(height: 20),

                              // Description
                              const Text(
                                'Heart Rate Variability (HRV) is an '
                                'indicator of autonomic nervous system '
                                'health, overall resilience to stress, '
                                'and mood.',
                                style: TextStyle(
                                  color: secondaryText,
                                  fontSize: 14,
                                  fontFamily: 'Inter',
                                  fontWeight: FontWeight.w400,
                                  height: 1.5,
                                  letterSpacing: -0.1,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),

                // Bottom section
                Padding(
                  padding: const EdgeInsets.fromLTRB(
                    24, 8, 24, 20,
                  ),
                  child: Column(
                    children: [
                      const Text(
                        'Consistent daily breathwork supports calm and recovery',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: Color(0xFF8582B7),
                          fontSize: 11,
                          fontFamily: 'Inter',
                          fontWeight: FontWeight.w500,
                        ),
                      ),

                      const SizedBox(height: 24),

                      // Continue button
                      SizedBox(
                        width: double.infinity,
                        height: 56,
                        child: ElevatedButton(
                          onPressed: () => _continue(context),
                          style: ElevatedButton.styleFrom(
                            elevation: 0,
                            backgroundColor: Colors.white,
                            foregroundColor: const Color(0xFF080719),
                            shape: const StadiumBorder(),
                          ),
                          child: const Text(
                            'Let’s Go',
                            style: TextStyle(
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
              ],
        ),
      ),
    );
  }
}

// ======================================================
// PROGRESS GRAPH PAINTER
// ======================================================

class _ProgressGraphPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    const pink = Color(0xFFEF67AC);
    const blue = Color(0xFF36B8EA);
    const orange = Color(0xFFFFA13C);

    final w = size.width;
    final h = size.height;

    // Horizontal grid lines
    final gridPaint = Paint()
      ..color = Colors.white.withValues(alpha: 0.10)
      ..strokeWidth = 1;

    for (int i = 0; i < 4; i++) {
      final y = 10 + (h - 20) * i / 3;

      canvas.drawLine(
        Offset(0, y),
        Offset(w, y),
        gridPaint,
      );
    }

    // Deep sleep curve
    final pinkPath = Path()
      ..moveTo(0, h * 0.92)
      ..cubicTo(
        w * 0.16, h * 0.91,
        w * 0.22, h * 0.65,
        w * 0.34, h * 0.67,
      )
      ..cubicTo(
        w * 0.48, h * 0.65,
        w * 0.50, h * 0.37,
        w * 0.64, h * 0.32,
      )
      ..cubicTo(
        w * 0.80, h * 0.31,
        w * 0.84, h * 0.15,
        w, h * 0.08,
      );

    // HRV curve
    final bluePath = Path()
      ..moveTo(0, h * 0.78)
      ..cubicTo(
        w * 0.15, h * 0.77,
        w * 0.19, h * 0.57,
        w * 0.34, h * 0.57,
      )
      ..cubicTo(
        w * 0.49, h * 0.56,
        w * 0.50, h * 0.46,
        w * 0.65, h * 0.46,
      )
      ..cubicTo(
        w * 0.80, h * 0.44,
        w * 0.86, h * 0.37,
        w, h * 0.34,
      );

    // Time to fall asleep curve
    final orangePath = Path()
      ..moveTo(0, h * 0.13)
      ..cubicTo(
        w * 0.17, h * 0.13,
        w * 0.20, h * 0.32,
        w * 0.33, h * 0.32,
      )
      ..cubicTo(
        w * 0.48, h * 0.32,
        w * 0.52, h * 0.65,
        w * 0.65, h * 0.65,
      )
      ..cubicTo(
        w * 0.81, h * 0.65,
        w * 0.84, h * 0.86,
        w, h * 0.88,
      );

    void drawCurve(Path path, Color color) {
      canvas.drawPath(
        path,
        Paint()
          ..color = color
          ..style = PaintingStyle.stroke
          ..strokeWidth = 3
          ..strokeCap = StrokeCap.round
          ..strokeJoin = StrokeJoin.round,
      );
    }

    drawCurve(pinkPath, pink);
    drawCurve(bluePath, blue);
    drawCurve(orangePath, orange);

    // End points
    final endpoints = [
      (pink, Offset(w, h * 0.08)),
      (blue, Offset(w, h * 0.34)),
      (orange, Offset(w, h * 0.88)),
    ];

    for (final item in endpoints) {
      canvas.drawCircle(
        item.$2,
        5,
        Paint()..color = item.$1,
      );
    }

    // Labels
    _drawLabel(
      canvas,
      'Deep Sleep',
      Offset((w * 0.72).clamp(0.0, w - 100), h * 0.16),
      pink,
    );

    _drawLabel(
      canvas,
      'HRV',
      Offset((w * 0.84).clamp(0.0, w - 55), h * 0.43),
      blue,
    );

    _drawLabel(
      canvas,
      'Time to fall asleep',
      Offset((w - 165).clamp(0.0, w), h * 0.70),
      orange,
    );
  }

  void _drawLabel(
    Canvas canvas,
    String text,
    Offset position,
    Color color,
  ) {
    final textPainter = TextPainter(
      text: TextSpan(
        text: text,
        style: TextStyle(
          color: color,
          fontSize: 10,
          fontFamily: 'Inter',
          fontWeight: FontWeight.w500,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();

    final rect = RRect.fromRectAndRadius(
      Rect.fromLTWH(
        position.dx,
        position.dy,
        textPainter.width + 16,
        23,
      ),
      const Radius.circular(14),
    );

    canvas.drawRRect(
      rect,
      Paint()..color = const Color(0xFF0E1630),
    );

    canvas.drawRRect(
      rect,
      Paint()
        ..color = color
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1,
    );

    textPainter.paint(
      canvas,
      Offset(position.dx + 8, position.dy + 4),
    );
  }

  @override
  bool shouldRepaint(covariant _ProgressGraphPainter oldDelegate) {
    return false;
  }
}
