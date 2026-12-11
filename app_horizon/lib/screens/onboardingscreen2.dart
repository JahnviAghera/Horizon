import 'package:app_horizon/screens/horizon_primary_button.dart';
import 'package:app_horizon/screens/onboardingscreen3.dart';
import 'package:app_horizon/widgets/horizon_background.dart';
import 'package:flutter/material.dart';

class Onboardingscreen2 extends StatelessWidget {
  const Onboardingscreen2({super.key});

  @override
  Widget build(BuildContext context) {
    return HorizonBackground(
      child: Stack(
        fit: StackFit.expand,
        children: [

          // Atmospheric oval window
          Positioned(
            top: 200,
            left: MediaQuery.of(context).size.width * 0.5 - 110,
            child: SizedBox(
              width: 220,
              height: 350,
              child: Stack(
                clipBehavior: Clip.none,
                children: [
                  // Outer window frame
                  Positioned(
                    left: 0,
                    top: 0,
                    child: Container(
                      width: 220,
                      height: 300,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(110),
                        gradient: const LinearGradient(
                          begin: Alignment.centerLeft,
                          end: Alignment.centerRight,
                          stops: [0.0, 0.28, 0.72, 1.0],
                          colors: [
                            Color(0xFF41496D),
                            Color(0xFF262B49),
                            Color(0xFF101329),
                            Color(0xFF343B5C),
                          ],
                        ),
                        border: Border.all(
                          color: Colors.white.withValues(alpha: 0.10),
                          width: 1,
                        ),
                      ),
                    ),
                  ),

                  // Inner window / sunset
                  Positioned(
                    left: 22,
                    top: 22,
                    child: Container(
                      width: 176,
                      height: 256,
                      clipBehavior: Clip.antiAlias,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(88),
                        gradient: const LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          stops: [
                            0.0,
                            0.18,
                            0.38,
                            0.54,
                            0.66,
                            0.76,
                            0.88,
                            1.0,
                          ],
                          colors: [
                            Color(0xFF101A40),
                            Color(0xFF263B70),
                            Color(0xFF5577AB),
                            Color(0xFF91A9C5),
                            Color(0xFFE0B999),
                            Color(0xFFF4B77F),
                            Color(0xFF765064),
                            Color(0xFF090D20),
                          ],
                        ),
                      ),
                      child: Stack(
                        children: [
                          // Warm atmospheric sunlight
                          Positioned.fill(
                            child: DecoratedBox(
                              decoration: BoxDecoration(
                                gradient: RadialGradient(
                                  center: const Alignment(0.0, 0.43),
                                  radius: 0.75,
                                  colors: [
                                    const Color(0x66FFD49B),
                                    const Color(0x33FFAE78),
                                    const Color(0x00FF9A65),
                                  ],
                                  stops: const [0.0, 0.42, 1.0],
                                ),
                              ),
                            ),
                          ),

                          // Soft sun glow
                          Positioned(
                            left: 74,
                            top: 168,
                            child: Container(
                              width: 28,
                              height: 28,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                gradient: const RadialGradient(
                                  colors: [
                                    Color(0xFFFFFFFF),
                                    Color(0xFFFFF1D3),
                                    Color(0xFFFFBC72),
                                  ],
                                  stops: [0.0, 0.45, 1.0],
                                ),
                                boxShadow: [
                                  BoxShadow(
                                    color: const Color(0xFFFFD28D)
                                        .withValues(alpha: 0.75),
                                    blurRadius: 20,
                                    spreadRadius: 3,
                                  ),
                                  BoxShadow(
                                    color: const Color(0xFFFFA45C)
                                        .withValues(alpha: 0.35),
                                    blurRadius: 38,
                                    spreadRadius: 9,
                                  ),
                                ],
                              ),
                            ),
                          ),

                          // Subtle glass reflection
                          Positioned.fill(
                            child: DecoratedBox(
                              decoration: BoxDecoration(
                                gradient: LinearGradient(
                                  begin: Alignment.topLeft,
                                  end: Alignment.bottomRight,
                                  stops: const [0.0, 0.28, 0.65, 1.0],
                                  colors: [
                                    Colors.white.withValues(alpha: 0.15),
                                    Colors.white.withValues(alpha: 0.035),
                                    Colors.transparent,
                                    Colors.white.withValues(alpha: 0.025),
                                  ],
                                ),
                              ),
                            ),
                          ),

                          // Gentle side shading
                          Positioned.fill(
                            child: DecoratedBox(
                              decoration: BoxDecoration(
                                gradient: LinearGradient(
                                  begin: Alignment.centerLeft,
                                  end: Alignment.centerRight,
                                  colors: [
                                    Colors.black.withValues(alpha: 0.13),
                                    Colors.transparent,
                                    Colors.black.withValues(alpha: 0.12),
                                  ],
                                  stops: const [0.0, 0.5, 1.0],
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),

                  // Soft blue reflection below window
                  Positioned(
                    left: 10,
                    top: 300,
                    child: Opacity(
                      opacity: 0.45,
                      child: Container(
                        width: 200,
                        height: 60,
                        decoration: const ShapeDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                            colors: [
                              Color(0xFF8FA4FF),
                              Color(0x998FA4FF),
                              Color(0x668FA4FF),
                              Color(0x008FA4FF),
                            ],
                            stops: [0.0, 0.3, 0.4, 0.62],
                          ),
                          shape: OvalBorder(),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),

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

          // Bottom content and Continue button
          Positioned(
            left: 24,
            right: 24,
            bottom: 10,
            child: SafeArea(
              top: false,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // Intro text
                  const Text(
                    'The good news is just',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: Color(0xFFC9C8F0),
                      fontSize: 17,
                      fontFamily: 'Inter',
                      fontWeight: FontWeight.w600,
                      height: 1.29,
                      letterSpacing: -0.20,
                    ),
                  ),

                  // Five minutes
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: const [
                      Text(
                        '5',
                        style: TextStyle(
                          color: Color(0xFFF5A04A),
                          fontSize: 96,
                          fontFamily: 'Inter',
                          fontWeight: FontWeight.w600,
                          height: 1,
                          letterSpacing: -2,
                        ),
                      ),
                      SizedBox(width: 6),
                      Text(
                        'MINUTES',
                        style: TextStyle(
                          color: Color(0xFFF5A04A),
                          fontSize: 13,
                          fontFamily: 'Inter',
                          fontWeight: FontWeight.w600,
                          height: 1.23,
                          letterSpacing: 0.40,
                        ),
                      ),
                    ],
                  ),

                  // Supporting text
                  const Text(
                    'of Horizon a day reduces stress, improves sleep, and boosts energy.',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 22,
                      fontFamily: 'Inter',
                      fontWeight: FontWeight.w600,
                      height: 1.27,
                      letterSpacing: -0.40,
                    ),
                  ),

                  const SizedBox(height: 28),

                  // Continue button
                  SizedBox(
                    width: double.infinity,
                    height: 56,
                    child: HorizonPrimaryButton(
                      label: 'Continue',
                      onPressed: () {
                        Navigator.pushReplacement(
                          context,
                          MaterialPageRoute(
                            builder: (_) => const Onboardingscreen3(),
                          ),
                        );
                      },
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

// Background star field
class StarPainter extends CustomPainter {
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
  bool shouldRepaint(covariant StarPainter oldDelegate) => false;
}