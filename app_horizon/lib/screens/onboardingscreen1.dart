
import 'package:app_horizon/screens/horizon_primary_button.dart';
import 'package:app_horizon/screens/onboardingscreen2.dart';
import 'package:app_horizon/widgets/horizon_background.dart';
import 'package:app_horizon/widgets/horizon_lucide_icons.dart';
import 'package:flutter/material.dart';

/// Onboarding screen 1 introducing the physiological benefits of breathwork.
class Onboardingscreen1 extends StatelessWidget {
  const Onboardingscreen1({super.key});

  static const Color secondaryText = HorizonColors.secondaryText;

  static const List<_HealthTag> _tags = [
    _HealthTag(HorizonCustomGlyph.cloudMoon, 'Sleep', 0.10, Offset(-95, -125)),
    _HealthTag(HorizonCustomGlyph.smile, 'Mood', -0.09, Offset(95, -125)),
    _HealthTag(HorizonCustomGlyph.zap, 'Energy', -0.07, Offset(-105, -65)),
    _HealthTag(HorizonCustomGlyph.brain, 'Nervous System', 0.05, Offset(100, -65)),
    _HealthTag(HorizonCustomGlyph.messageSquare, 'Cognition', -0.10, Offset(-100, 0)),
    _HealthTag(HorizonCustomGlyph.wind, 'Stress', 0.09, Offset(100, 0)),
    _HealthTag(HorizonCustomGlyph.heart, 'Heart Health', 0.07, Offset(-95, 65)),
    _HealthTag(HorizonCustomGlyph.activity, 'Endurance', -0.10, Offset(95, 65)),
    _HealthTag(HorizonCustomGlyph.leaf, 'Immunity', -0.05, Offset(-75, 125)),
    _HealthTag(HorizonCustomGlyph.heartPulse, 'Lung Capacity', 0.10, Offset(75, 125)),
  ];

  @override
  Widget build(BuildContext context) {
    return HorizonBackground(
      child: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            return SingleChildScrollView(
              child: ConstrainedBox(
                constraints: BoxConstraints(
                  minHeight: constraints.maxHeight,
                ),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 20,
                    vertical: 20,
                  ),
                  child: Column(
                    children: [
                      // Brand
                      const Align(
                        alignment: Alignment.center,
                        child: HorizonLogo(),
                      ),

                      const SizedBox(height: 25),

                      // Floating health tags
                      SizedBox(
                        height: 320,
                        width: double.infinity,
                        child: LayoutBuilder(
                          builder: (context, boxConstraints) {
                            return Stack(
                              alignment: Alignment.center,
                              clipBehavior: Clip.none,
                              children: _tags.map((tag) {
                                    return Transform.translate(
                                      offset: Offset(
                                        tag.position.dx *
                                            (boxConstraints.maxWidth / 350),
                                        tag.position.dy,
                                      ),
                                      child: Transform.rotate(
                                        angle: tag.rotation,
                                        child: _HealthPill(
                                          glyph: tag.glyph,
                                          label: tag.label,
                                        ),
                                      ),
                                    );
                                  }).toList(),
                                );
                              },
                            ),
                          ),

                          const SizedBox(height: 30),

                          // Heading
                          const SizedBox(
                            width: 330,
                            child: Text(
                              'How you breathe is',
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                color: secondaryText,
                                fontSize: 17,
                                fontFamily: 'Inter',
                                fontWeight: FontWeight.w600,
                                letterSpacing: -0.20,
                              ),
                            ),
                          ),

                          const SizedBox(height: 4),

                          const Text(
                            'essential',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              color: HorizonColors.portalWarm,
                              fontSize: 52,
                              fontStyle: FontStyle.italic,
                              fontFamily: 'InstrumentSerif',
                              fontWeight: FontWeight.w400,
                              letterSpacing: -0.8,
                              height: 1.05,
                            ),
                          ),

                          const SizedBox(height: 4),

                          const SizedBox(
                            width: 300,
                            child: Text(
                              'for unlocking a healthy brain, body, and mind.',
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                color: secondaryText,
                                fontSize: 17,
                                fontFamily: 'Inter',
                                fontWeight: FontWeight.w600,
                                letterSpacing: -0.20,
                              ),
                            ),
                          ),

                          const SizedBox(height: 152),

                          // Continue button (same 56px height as HomeScreen)
                          HorizonPrimaryButton(
                            label: 'Continue',
                            onPressed: () {
                              Navigator.pushReplacement(
                                context,
                                MaterialPageRoute(
                                  builder: (_) => const Onboardingscreen2(),
                                ),
                              );
                            },
                          ),

                          const SizedBox(height: 20),
                        ],
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
    );
  }
}

// Health tag model
class _HealthTag {
  final HorizonCustomGlyph glyph;
  final String label;
  final double rotation;
  final Offset position;

  const _HealthTag(
    this.glyph,
    this.label,
    this.rotation,
    this.position,
  );
}

// Reusable floating pill
class _HealthPill extends StatelessWidget {
  final HorizonCustomGlyph glyph;
  final String label;

  const _HealthPill({
    required this.glyph,
    required this.label,
  });

  @override
  Widget build(BuildContext context) {
    return Opacity(
      opacity: 0.92,
      child: Container(
        padding: const EdgeInsets.symmetric(
          horizontal: 14,
          vertical: 10,
        ),
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.05),
          borderRadius: BorderRadius.circular(999),
          border: Border.all(
            color: Colors.white.withValues(alpha: 0.72),
            width: 1,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            HorizonLucideIcon(
              glyph,
              size: 14,
              color: HorizonColors.secondaryText,
            ),
            const SizedBox(width: 7),
            Text(
              label,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 13,
                fontFamily: 'Inter',
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// Background star field (same as HomeScreen)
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
