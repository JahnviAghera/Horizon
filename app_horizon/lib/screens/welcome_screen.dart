import 'dart:math' as math;
import 'package:app_horizon/screens/horizon_primary_button.dart';
import 'package:app_horizon/screens/login_screen.dart';
import 'package:app_horizon/screens/onboardingscreen1.dart';
import 'package:app_horizon/widgets/horizon_background.dart';
import 'package:app_horizon/widgets/horizon_lucide_icons.dart';
import 'package:flutter/material.dart';

/// Welcome landing screen introducing Horizon's core benefits and entry actions.
///
/// Renamed from `HomeScreen` -> `WelcomeScreen` to distinguish this pre-auth
/// welcome gate from the signed-in `PracticeHomeScreen`.
class WelcomeScreen extends StatelessWidget {
  final VoidCallback? onGetStarted;
  final VoidCallback? onLogin;

  const WelcomeScreen({
    super.key,
    this.onGetStarted,
    this.onLogin,
  });

  @override
  Widget build(BuildContext context) {
    return HorizonBackground(
      child: HorizonResponsiveColumn(
        padding: const EdgeInsets.fromLTRB(24, 16, 24, 20),
        children: [
          const HorizonLogo(),
          const Spacer(flex: 2),

          // Dotted horizon wave with glowing orb marker
          SizedBox(
            height: 110,
            width: double.infinity,
            child: CustomPaint(painter: _WaveOrbPainter()),
          ),
          const SizedBox(height: 14),

          // Main headline
          _headline('Stress ', 'Less', serifFirst: false),
          _headline('Sleep', ' Better', serifFirst: true),
          _headline('Increase ', 'Energy', serifFirst: false),
          _headline('Feel', ' Amazing', serifFirst: true),

          const SizedBox(height: 24),

          // Honest feature highlights strip using guaranteed vector CustomPaint + Lucide glyphs
          const Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              _HighlightMetric(
                customGlyph: HorizonCustomGlyph.breathWave,
                iconColor: HorizonColors.accentAmber,
                title: '5 Min',
                label: 'daily practice',
              ),
              _HighlightMetric(
                customGlyph: HorizonCustomGlyph.lungs,
                iconColor: HorizonColors.portalIce,
                title: 'Lung Test',
                label: 'baseline score',
              ),
              _HighlightMetric(
                customGlyph: HorizonCustomGlyph.moonStar,
                iconColor: Color(0xFF52E5A8),
                title: 'Guided',
                label: 'sleep & calm',
              ),
            ],
          ),

          const Spacer(),

          // Primary Get Started button
          HorizonPrimaryButton(
            label: 'Get Started',
            onPressed: onGetStarted ??
                () {
                  Navigator.pushReplacement(
                    context,
                    MaterialPageRoute(
                      builder: (_) => const Onboardingscreen1(),
                    ),
                  );
                },
          ),
          const SizedBox(height: 18),

          // Login link
          GestureDetector(
            onTap: onLogin ??
                () {
                  Navigator.pushReplacement(
                    context,
                    MaterialPageRoute(
                      builder: (_) => const LoginScreen(),
                    ),
                  );
                },
            child: const Text.rich(
              TextSpan(
                children: [
                  TextSpan(
                    text: 'Have an account? ',
                    style: TextStyle(
                      color: HorizonColors.mutedText,
                      fontSize: 13,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  TextSpan(
                    text: 'Log in',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
              textAlign: TextAlign.center,
            ),
          ),
        ],
      ),
    );
  }

  Widget _headline(
    String first,
    String second, {
    required bool serifFirst,
  }) {
    const sansStyle = TextStyle(
      color: Colors.white,
      fontSize: 34,
      fontWeight: FontWeight.w700,
      letterSpacing: -1,
      height: 1.20,
    );

    const serifStyle = TextStyle(
      color: HorizonColors.secondaryText,
      fontSize: 38,
      fontStyle: FontStyle.italic,
      fontFamily: 'InstrumentSerif',
      fontWeight: FontWeight.w400,
      letterSpacing: -0.5,
      height: 1.10,
    );

    return Text.rich(
      TextSpan(
        children: [
          TextSpan(
            text: first,
            style: serifFirst ? serifStyle : sansStyle,
          ),
          TextSpan(
            text: second,
            style: serifFirst ? sansStyle : serifStyle,
          ),
        ],
      ),
      textAlign: TextAlign.center,
      maxLines: 1,
      softWrap: false,
    );
  }
}

class _HighlightMetric extends StatelessWidget {
  final HorizonCustomGlyph customGlyph;
  final Color iconColor;
  final String title;
  final String label;

  const _HighlightMetric({
    required this.customGlyph,
    required this.iconColor,
    required this.title,
    required this.label,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        HorizonLucideIcon(customGlyph, size: 18, color: iconColor),
        const SizedBox(height: 6),
        Text(
          title,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 13,
            fontFamily: 'Inter',
            fontWeight: FontWeight.w700,
          ),
        ),
        Text(
          label,
          style: const TextStyle(
            color: HorizonColors.mutedText,
            fontSize: 10.5,
            fontFamily: 'Inter',
          ),
        ),
      ],
    );
  }
}

class _WaveOrbPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.white.withValues(alpha: 0.72)
      ..strokeWidth = 2.0
      ..style = PaintingStyle.stroke;

    const int dotCount = 34;
    for (int i = 0; i < dotCount; i++) {
      final t = i / (dotCount - 1);
      final x = t * size.width;
      final y = size.height * 0.52 -
          math.sin(t * math.pi * 1.45 - 0.35) * (size.height * 0.30);

      if (i.isEven) {
        canvas.drawCircle(Offset(x, y), 1.3, paint..style = PaintingStyle.fill);
      }

      if (i == 11) {
        canvas.drawCircle(
          Offset(x, y),
          16,
          Paint()..color = const Color(0xFF93A1FA).withValues(alpha: 0.25),
        );
        canvas.drawCircle(
          Offset(x, y),
          7,
          Paint()..color = Colors.white,
        );
      }
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
