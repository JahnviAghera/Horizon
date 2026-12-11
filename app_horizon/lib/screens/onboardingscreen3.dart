
import 'package:app_horizon/screens/horizon_primary_button.dart';
import 'package:app_horizon/screens/onboardingscreen4.dart';
import 'package:app_horizon/widgets/horizon_background.dart';
import 'package:flutter/material.dart';

class Onboardingscreen3 extends StatelessWidget {

  const Onboardingscreen3({
    super.key,
  });

  static const Color secondaryText = HorizonColors.secondaryText;
  static const Color tertiaryText = HorizonColors.mutedText;
  static const Color inhaleColor = HorizonColors.accentAmber;

  @override
  Widget build(BuildContext context) {
    return HorizonBackground(
      child: Stack(
        fit: StackFit.expand,
        children: [
          // Horizon logo
          const SafeArea(
            child: Align(
              alignment: Alignment.topCenter,
              child: Padding(
                padding: EdgeInsets.only(top: 20),
                child: HorizonLogo(),
              ),
            ),
          ),

          // Scrollable onboarding content
          Positioned(
            top: 168,
            left: 20,
            right: 20,
            bottom: 105,
            child: SingleChildScrollView(
              physics: const BouncingScrollPhysics(),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [

                  // CHAOS TO CALM VECTOR ILLUSTRATION
                  Container(
                    width: double.infinity,
                    height: 170,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(25),
                      border: Border.all(
                        color: Colors.white.withValues(alpha: 0.09),
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: const Color(0xFF536BCA)
                              .withValues(alpha: 0.10),
                          blurRadius: 35,
                          spreadRadius: 2,
                        ),
                      ],
                    ),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(25),
                      child: CustomPaint(
                        painter: ChaosCalmPainter(),
                        child: const SizedBox.expand(),
                      ),
                    ),
                  ),

                  const SizedBox(height: 12),

                  // Before / After labels
                  const Row(
                    children: [
                      Expanded(
                        child: Text(
                          'Before Horizon',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            color: tertiaryText,
                            fontSize: 10,
                            fontFamily: 'Inter',
                            fontWeight: FontWeight.w600,
                            letterSpacing: 0.20,
                          ),
                        ),
                      ),
                      Expanded(
                        child: Text(
                          'After Horizon',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            color: Color(0xFF9EACF5),
                            fontSize: 10,
                            fontFamily: 'Inter',
                            fontWeight: FontWeight.w600,
                            letterSpacing: 0.20,
                          ),
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 124),

                  
                  // Neuroscience introduction
                  const SizedBox(
                    width: 330,
                    child: Text(
                      'It’s not magic, it’s',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: secondaryText,
                        fontSize: 17,
                        fontFamily: 'Inter',
                        fontWeight: FontWeight.w600,
                        height: 1.29,
                        letterSpacing: -0.20,
                      ),
                    ),
                  ),

                  const SizedBox(height: 3),

                  // Neuroscience headline
                  const Text(
                    'Neuroscience',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 44,
                      fontFamily: 'Inter',
                      fontWeight: FontWeight.w700,
                      height: 1.18,
                      letterSpacing: -1,
                    ),
                  ),

                  const SizedBox(height: 8),

                  // Closing description
                  const SizedBox(
                    width: 300,
                    child: Text(
                      'Horizon rewires your nervous system in seconds.',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: secondaryText,
                        fontSize: 17,
                        fontFamily: 'Inter',
                        fontWeight: FontWeight.w600,
                        height: 1.29,
                        letterSpacing: -0.20,
                      ),
                    ),
                  ),

                  const SizedBox(height: 20),
                ],
              ),
            ),
          ),

          // Fixed Continue button
          // Fixed Continue button
Positioned(
  left: 24,
  right: 24,
  bottom: 20,
  child: SafeArea(
    top: false,
    child: SizedBox(
      width: double.infinity,
      height: 56,
      child: HorizonPrimaryButton(
        label: 'Continue',
        onPressed: () {
          Navigator.push(
  context,
  MaterialPageRoute(
    builder: (context) => const Onboarding4(),
  ),
);
        },
      ),
    ),
  ),
),
        ],
      ),
    );
  }
}


// ======================================================
// CHAOS → CALM VECTOR PAINTER
// ======================================================

class ChaosCalmPainter extends CustomPainter {

  @override
  void paint(Canvas canvas, Size size) {

    const double designWidth = 330;
    const double designHeight = 170;

    canvas.save();

    canvas.scale(
      size.width / designWidth,
      size.height / designHeight,
    );

    final bounds = const Rect.fromLTWH(
      0, 0, designWidth, designHeight,
    );

    final borderRadius = BorderRadius.circular(25);

    final outerRRect = borderRadius.toRRect(bounds);

    // Dark illustration background
    canvas.drawRRect(
      outerRRect,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Color(0xFF17182F),
            Color(0xFF0D1026),
            Color(0xFF111B39),
          ],
        ).createShader(bounds),
    );

    canvas.save();

    canvas.clipRRect(outerRRect);

    // --------------------------------------------------
    // LEFT SIDE: CHAOS
    // --------------------------------------------------

    // Warm amber atmospheric glow
    canvas.drawCircle(
      const Offset(76, 85),
      100,
      Paint()
        ..shader = RadialGradient(
          colors: [
            const Color(0xFFF5A04A).withValues(alpha: 0.24),
            const Color(0xFFD67B2E).withValues(alpha: 0.08),
            Colors.transparent,
          ],
        ).createShader(
          Rect.fromCircle(
            center: const Offset(76, 85),
            radius: 100,
          ),
        ),
    );

    final chaosPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.6
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    // Irregular tangled line 1 (warm amber)
    final chaos1 = Path()
      ..moveTo(8, 85)
      ..cubicTo(35, 12, 28, 145, 62, 65)
      ..cubicTo(87, 12, 33, 158, 99, 91)
      ..cubicTo(132, 48, 112, 24, 160, 69);

    chaosPaint.color = const Color(0xFFF5A04A)
        .withValues(alpha: 0.88);
    canvas.drawPath(chaos1, chaosPaint);

    // Irregular tangled line 2
    final chaos2 = Path()
      ..moveTo(3, 125)
      ..cubicTo(51, 157, 27, 20, 83, 71)
      ..cubicTo(135, 122, 76, 159, 157, 106);

    chaosPaint
      ..color = const Color(0xFF8FA4FF).withValues(alpha: 0.75)
      ..strokeWidth = 1.3;
    canvas.drawPath(chaos2, chaosPaint);

    // Irregular tangled line 3
    final chaos3 = Path()
      ..moveTo(15, 42)
      ..cubicTo(56, 94, 89, 5, 112, 53)
      ..cubicTo(134, 104, 84, 146, 151, 139);

    chaosPaint
      ..color = const Color(0xFFF5A04A).withValues(alpha: 0.65)
      ..strokeWidth = 1.1;
    canvas.drawPath(chaos3, chaosPaint);

    // Extra short chaotic strokes (portal ice blue)
    final chaos4 = Path()
      ..moveTo(26, 153)
      ..quadraticBezierTo(45, 90, 70, 110)
      ..quadraticBezierTo(105, 145, 128, 84);

    chaosPaint
      ..color = const Color(0xFF90BDFF).withValues(alpha: 0.65)
      ..strokeWidth = 1.2;
    canvas.drawPath(chaos4, chaosPaint);

    // Scattered chaotic particles
    final chaosDots = [
      const Offset(25, 32),
      const Offset(51, 115),
      const Offset(91, 26),
      const Offset(126, 46),
      const Offset(143, 122),
      const Offset(36, 143),
      const Offset(108, 135),
      const Offset(15, 91),
      const Offset(75, 90),
    ];

    for (int i = 0; i < chaosDots.length; i++) {
      canvas.drawCircle(
        chaosDots[i],
        i % 3 == 0 ? 2.2 : 1.4,
        Paint()
          ..color = i % 2 == 0
              ? const Color(0xFF90BDFF).withValues(alpha: 0.9)
              : const Color(0xFFF5A04A).withValues(alpha: 0.75),
      );
    }

    // --------------------------------------------------
    // CENTRAL TRANSITION
    // --------------------------------------------------

    canvas.drawLine(
      const Offset(165, 20),
      const Offset(165, 150),
      Paint()
        ..color = Colors.white.withValues(alpha: 0.10)
        ..strokeWidth = 1,
    );

    // Soft transition glow
    canvas.drawCircle(
      const Offset(165, 85),
      22,
      Paint()
        ..shader = RadialGradient(
          colors: [
            const Color(0xFF8FA4FF).withValues(alpha: 0.25),
            Colors.transparent,
          ],
        ).createShader(
          Rect.fromCircle(
            center: const Offset(165, 85),
            radius: 22,
          ),
        ),
    );

    // --------------------------------------------------
    // RIGHT SIDE: CALM
    // --------------------------------------------------

    // Blue atmospheric glow
    canvas.drawCircle(
      const Offset(250, 83),
      105,
      Paint()
        ..shader = RadialGradient(
          colors: [
            const Color(0xFF8FA4FF).withValues(alpha: 0.20),
            const Color(0xFF5577D5).withValues(alpha: 0.06),
            Colors.transparent,
          ],
        ).createShader(
          Rect.fromCircle(
            center: const Offset(250, 83),
            radius: 105,
          ),
        ),
    );

    final calmPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.2
      ..color = const Color(0xFF9EBCFF).withValues(alpha: 0.62);

    // Smooth concentric breathing waves
    for (double radius in [20, 37, 54, 71]) {
      canvas.drawCircle(
        const Offset(250, 83),
        radius,
        calmPaint
          ..color = const Color(0xFF9EBCFF).withValues(
            alpha: 0.65 - radius * 0.005,
          )
          ..strokeWidth = radius < 30 ? 1.6 : 1.0,
      );
    }

    // Gentle flowing wave 1
    final calm1 = Path()
      ..moveTo(167, 119)
      ..cubicTo(205, 96, 221, 140, 254, 112)
      ..cubicTo(282, 88, 300, 119, 330, 104);

    calmPaint
      ..color = const Color(0xFF8FA4FF).withValues(alpha: 0.8)
      ..strokeWidth = 1.3;
    canvas.drawPath(calm1, calmPaint);

    // Gentle flowing wave 2
    final calm2 = Path()
      ..moveTo(177, 140)
      ..cubicTo(210, 118, 229, 154, 260, 135)
      ..cubicTo(285, 121, 308, 143, 330, 128);

    calmPaint
      ..color = const Color(0xFFBACDFF).withValues(alpha: 0.55)
      ..strokeWidth = 1.0;
    canvas.drawPath(calm2, calmPaint);

    // Small central calm orb
    canvas.drawCircle(
      const Offset(250, 83),
      13,
      Paint()
        ..shader = const RadialGradient(
          colors: [
            Color(0xFFFFFFFF),
            Color(0xFFD9E4FF),
            Color(0xFF8FA4FF),
          ],
          stops: [0.0, 0.45, 1.0],
        ).createShader(
          Rect.fromCircle(
            center: const Offset(250, 83),
            radius: 13,
          ),
        ),
    );

    // Outer glow around calm orb
    canvas.drawCircle(
      const Offset(250, 83),
      19,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1
        ..color = const Color(0xFFB6C9FF).withValues(alpha: 0.55),
    );

    // Tiny peaceful stars / particles
    final calmDots = [
      const Offset(207, 35),
      const Offset(290, 37),
      const Offset(307, 77),
      const Offset(202, 119),
      const Offset(287, 139),
      const Offset(318, 53),
    ];

    for (final dot in calmDots) {
      canvas.drawCircle(
        dot,
        1.5,
        Paint()..color = const Color(0xFFD8E4FF)
            .withValues(alpha: 0.85),
      );
    }

    // Small accent sparkle
    canvas.drawCircle(
      const Offset(290, 25),
      2.3,
      Paint()..color = const Color(0xFFF5C58B),
    );

    canvas.restore();
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant ChaosCalmPainter oldDelegate) => false;
}


// ======================================================
// BACKGROUND STARS
// ======================================================

class Onboarding3StarPainter extends CustomPainter {
  final List<Offset> stars = const [
    Offset(360, 113),
    Offset(302, 74),
    Offset(135, 235),
    Offset(207, 113),
    Offset(232, 98),
    Offset(311, 15),
    Offset(215, 226),
    Offset(148, 318),
    Offset(162, 329),
    Offset(254, 325),
    Offset(314, 229),
    Offset(353, 292),
    Offset(189, 283),
    Offset(200, 84),
    Offset(352, 156),
    Offset(286, 353),
    Offset(71, 136),
    Offset(26, 175),
    Offset(14, 29),
    Offset(193, 258),
    Offset(40, 222),
    Offset(38, 325),
    Offset(34, 324),
    Offset(260, 170),
    Offset(224, 353),
    Offset(259, 206),
    Offset(156, 274),
    Offset(41, 368),
    Offset(337, 160),
    Offset(390, 25),
  ];

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = Colors.white;

    for (int i = 0; i < stars.length; i++) {
      final star = stars[i];

      final x = star.dx / 402 * size.width;
      final y = star.dy / 400 * (size.height * 0.46);

      paint.color = Colors.white.withValues(
        alpha: 0.22 + (i % 5) * 0.10,
      );

      canvas.drawCircle(
        Offset(x, y),
        i % 6 == 0 ? 0.9 : 0.55,
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(covariant Onboarding3StarPainter oldDelegate) {
    return false;
  }
}
