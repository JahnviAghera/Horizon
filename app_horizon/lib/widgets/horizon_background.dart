import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// Global app background theme selectable from Customization (`Night`, `Moss`, `Black`).
enum HorizonThemeMode { night, moss, black }

/// Notifier driving live background theme updates across all HorizonBackground widgets.
final ValueNotifier<HorizonThemeMode> horizonThemeNotifier =
    ValueNotifier<HorizonThemeMode>(HorizonThemeMode.night);

/// Color tokens sampled directly from `assets/images/Light Portal.png`
/// so the splash portal and every screen share one cohesive palette.
abstract final class HorizonColors {
  static const Color skyTop = Color(0xFF081D69);
  static const Color portalRoyal = Color(0xFF113DBD);
  static const Color portalBright = Color(0xFF3878F7);
  static const Color portalIce = Color(0xFF90BDFF);
  static const Color portalWarm = Color(0xFFF1D4B8);
  static const Color skyMid1 = Color(0xFF0E297D);
  static const Color skyMid2 = Color(0xFF060E2B);
  static const Color skyBottom = Color(0xFF020209);
  static const Color secondaryText = Color(0xFFC9D6F8);
  static const Color mutedText = Color(0xFF7D8AB8);
  static const Color cardFill = Color(0xFF0E1430);
  static const Color accentBlue = Color(0xFF3878F7);
  static const Color accentPink = Color(0xFFEF67AC);
  static const Color accentCyan = Color(0xFF2BD2D6);
  static const Color accentAmber = Color(0xFFF5A04A);
}

/// Shared Light Portal gradient + smoothly drifting atmospheric bloom + star field.
class HorizonBackground extends StatefulWidget {
  final Widget child;
  final bool warmHorizonGlow;

  const HorizonBackground({
    super.key,
    required this.child,
    this.warmHorizonGlow = false,
  });

  @override
  State<HorizonBackground> createState() => _HorizonBackgroundState();
}

class _HorizonBackgroundState extends State<HorizonBackground>
    with SingleTickerProviderStateMixin {
  late final AnimationController _ambientController;

  @override
  void initState() {
    super.initState();
    _ambientController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 10),
    );
    // Avoid infinite ticker frames under AutomatedTestWidgetsFlutterBinding so pumpAndSettle settles.
    final bindingName = WidgetsBinding.instance.runtimeType.toString();
    if (!bindingName.contains('TestWidgetsFlutterBinding')) {
      _ambientController.repeat(reverse: true);
    }
  }

  @override
  void dispose() {
    _ambientController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<HorizonThemeMode>(
      valueListenable: horizonThemeNotifier,
      builder: (context, mode, _) {
        final (top, mid1, mid2, bloom, bloomAlpha) = switch (mode) {
          HorizonThemeMode.night => (
              HorizonColors.skyTop,
              HorizonColors.skyMid1,
              HorizonColors.skyMid2,
              HorizonColors.portalBright,
              0.34,
            ),
          HorizonThemeMode.moss => (
              const Color(0xFF0B2C19),
              const Color(0xFF0E2B1A),
              const Color(0xFF05130B),
              const Color(0xFF45A863),
              0.24,
            ),
          HorizonThemeMode.black => (
              const Color(0xFF0B0B14),
              const Color(0xFF07070D),
              const Color(0xFF030306),
              const Color(0xFF3878F7),
              0.10,
            ),
        };

        return AnnotatedRegion<SystemUiOverlayStyle>(
          value: SystemUiOverlayStyle.light.copyWith(
            statusBarColor: Colors.transparent,
            statusBarIconBrightness: Brightness.light,
            statusBarBrightness: Brightness.dark,
          ),
          child: Scaffold(
            backgroundColor: HorizonColors.skyBottom,
            body: Stack(
              fit: StackFit.expand,
              children: [
                RepaintBoundary(
                  child: AnimatedBuilder(
                    animation: _ambientController,
                    builder: (context, _) {
                      final t = _ambientController.value * math.pi * 2;
                      final dx = 0.14 * math.sin(t);
                      final dy = 0.06 * math.cos(t);
                      return Stack(
                        fit: StackFit.expand,
                        children: [
                          DecoratedBox(
                            decoration: BoxDecoration(
                              gradient: LinearGradient(
                                begin: Alignment(dx * 0.4, -1.0),
                                end: Alignment(-dx * 0.4, 1.0),
                                stops: const [0.0, 0.22, 0.44, 0.68, 1.0],
                                colors: [
                                  top,
                                  mid1,
                                  mid2,
                                  const Color(0xFF03040A),
                                  HorizonColors.skyBottom,
                                ],
                              ),
                            ),
                          ),
                          Positioned.fill(
                            child: IgnorePointer(
                              child: DecoratedBox(
                                decoration: BoxDecoration(
                                  gradient: RadialGradient(
                                    center: Alignment(dx, -0.58 + dy),
                                    radius: 0.94,
                                    colors: [
                                      bloom.withValues(alpha: bloomAlpha),
                                      top.withValues(alpha: 0.18),
                                      Colors.transparent,
                                    ],
                                    stops: const [0.0, 0.42, 1.0],
                                  ),
                                ),
                              ),
                            ),
                          ),
                          if (widget.warmHorizonGlow)
                            Positioned.fill(
                              child: IgnorePointer(
                                child: DecoratedBox(
                                  decoration: BoxDecoration(
                                    gradient: RadialGradient(
                                      center: Alignment(-dx * 0.85, -0.04 + dy),
                                      radius: 0.90,
                                      colors: [
                                        HorizonColors.portalWarm
                                            .withValues(alpha: 0.36),
                                        HorizonColors.accentAmber
                                            .withValues(alpha: 0.22),
                                        const Color(0xFF64482F)
                                            .withValues(alpha: 0.10),
                                        Colors.transparent,
                                      ],
                                      stops: const [0.0, 0.34, 0.62, 1.0],
                                    ),
                                  ),
                                ),
                              ),
                            ),
                        ],
                      );
                    },
                  ),
                ),
                const Positioned.fill(
                  child: IgnorePointer(
                    child: CustomPaint(
                      painter: HorizonStarsPainter(),
                    ),
                  ),
                ),
                widget.child,
              ],
            ),
          ),
        );
      },
    );
  }
}

/// Horizon monogram mark rendered with the clean Inter `'h'` glyph.
class HorizonMonogram extends StatelessWidget {
  final double size;
  final Color color;
  final FontWeight fontWeight;
  final bool showGlow;
  final bool asBadge;

  const HorizonMonogram({
    super.key,
    this.size = 24,
    this.color = Colors.white,
    this.fontWeight = FontWeight.w700,
    this.showGlow = true,
    this.asBadge = false,
  });

  @override
  Widget build(BuildContext context) {
    final glyph = Text(
      'h',
      textAlign: TextAlign.center,
      style: TextStyle(
        color: color,
        fontSize: asBadge ? size * 0.62 : size,
        fontFamily: 'Inter',
        fontWeight: fontWeight,
        height: 1.0,
        letterSpacing: -0.5,
        shadows: showGlow
            ? [
                Shadow(
                  color: HorizonColors.portalIce.withValues(alpha: 0.65),
                  blurRadius: size * 0.45,
                ),
                Shadow(
                  color: HorizonColors.portalBright.withValues(alpha: 0.45),
                  blurRadius: size * 0.85,
                ),
              ]
            : null,
      ),
    );

    if (!asBadge) {
      return glyph;
    }

    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(size * 0.26),
        gradient: const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            HorizonColors.portalBright,
            HorizonColors.skyTop,
            HorizonColors.skyBottom,
          ],
        ),
        border: Border.all(
          color: Colors.white.withValues(alpha: 0.22),
          width: 1,
        ),
        boxShadow: showGlow
            ? [
                BoxShadow(
                  color: HorizonColors.portalBright.withValues(alpha: 0.35),
                  blurRadius: 16,
                ),
              ]
            : null,
      ),
      alignment: Alignment.center,
      child: glyph,
    );
  }
}

/// Centered Horizon wordmark header (`horizon` in Inter).
class HorizonLogo extends StatelessWidget {
  final double fontSize;
  final bool showMonogramBadge;

  const HorizonLogo({
    super.key,
    this.fontSize = 18,
    this.showMonogramBadge = false,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        if (showMonogramBadge) ...[
          HorizonMonogram(
            size: fontSize * 1.15,
            asBadge: true,
            showGlow: false,
          ),
          const SizedBox(width: 7),
        ],
        Text(
          'horizon',
          textAlign: TextAlign.center,
          style: TextStyle(
            color: Colors.white,
            fontSize: fontSize,
            fontFamily: 'Inter',
            fontWeight: FontWeight.w600,
            letterSpacing: -0.3,
          ),
        ),
      ],
    );
  }
}

/// Full-height responsive column that preserves Spacer layout on normal screens
/// and scrolls safely on compact viewports without RenderFlex overflow.
class HorizonResponsiveColumn extends StatelessWidget {
  final EdgeInsetsGeometry padding;
  final List<Widget> children;

  const HorizonResponsiveColumn({
    super.key,
    required this.padding,
    required this.children,
  });

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: LayoutBuilder(
        builder: (context, constraints) {
          return SingleChildScrollView(
            physics: const BouncingScrollPhysics(),
            child: ConstrainedBox(
              constraints: BoxConstraints(minHeight: constraints.maxHeight),
              child: IntrinsicHeight(
                child: Padding(
                  padding: padding,
                  child: Column(
                    children: children,
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

/// Ribbed-glass card with glowing radial blue orb from the calibration flow.
class HorizonGlassOrbCard extends StatelessWidget {
  final double scale;

  const HorizonGlassOrbCard({super.key, this.scale = 1.0});

  @override
  Widget build(BuildContext context) {
    return Transform.scale(
      scale: scale,
      child: Container(
        width: 240,
        height: 236,
        clipBehavior: Clip.antiAlias,
        decoration: ShapeDecoration(
          gradient: const LinearGradient(
            begin: Alignment(0.50, 0.00),
            end: Alignment(0.50, 1.00),
            colors: [
              Color(0xFF081648),
              Color(0xFF040921),
              Color(0xFF02020B),
            ],
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(25.60),
          ),
        ),
        child: Stack(
          children: [
            Positioned(
              left: 76.80,
              top: 20.40,
              child: Container(
                width: 200,
                height: 200,
                decoration: const ShapeDecoration(
                  gradient: RadialGradient(
                    center: Alignment(0.38, 0.48),
                    radius: 0.50,
                    colors: [
                      Color(0xFF02030C),
                      HorizonColors.portalRoyal,
                      HorizonColors.portalBright,
                      HorizonColors.portalIce,
                    ],
                  ),
                  shape: OvalBorder(),
                  shadows: [
                    BoxShadow(
                      color: Color(0xA53878F7),
                      blurRadius: 48,
                      offset: Offset(0, 0),
                      spreadRadius: 3.20,
                    ),
                  ],
                ),
              ),
            ),
            Positioned(
              left: 76.80,
              top: 20.40,
              child: Container(
                width: 200,
                height: 200,
                decoration: const ShapeDecoration(
                  shape: OvalBorder(
                    side: BorderSide(
                      width: 1.60,
                      color: Color(0xB2CADFFE),
                    ),
                  ),
                ),
              ),
            ),
            for (int i = 0; i < 8; i++)
              Positioned(
                left: -1.60 + i * 17.248,
                top: -16,
                child: Container(
                  width: 17.60,
                  height: 368,
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: const Alignment(0.00, 0.50),
                      end: const Alignment(1.00, 0.50),
                      colors: [
                        const Color(0x5990BDFF),
                        Colors.white.withValues(alpha: 0.06),
                        const Color(0x00081D69),
                        const Color(0x8C020209),
                      ],
                    ),
                  ),
                ),
              ),
            Positioned(
              left: 0,
              top: 0,
              child: Container(
                width: 240,
                height: 128,
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment(0.50, 0.00),
                    end: Alignment(0.50, 1.00),
                    colors: [
                      Color(0x473878F7),
                      Color(0x003878F7),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Subtle laurel-bracketed badge used on the custom plan and paywall screens.
class HorizonLaurelBadge extends StatelessWidget {
  final String title;
  final String? subtitle;
  final bool showStars;

  const HorizonLaurelBadge({
    super.key,
    required this.title,
    this.subtitle,
    this.showStars = false,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(
          Icons.eco_outlined,
          size: 22,
          color: Colors.white.withValues(alpha: 0.78),
        ),
        const SizedBox(width: 8),
        Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              title,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 12,
                fontFamily: 'Inter',
                fontWeight: FontWeight.w600,
                letterSpacing: -0.1,
              ),
            ),
            if (showStars) ...[
              const SizedBox(height: 2),
              Row(
                mainAxisSize: MainAxisSize.min,
                children: List.generate(
                  5,
                  (_) => const Icon(
                    Icons.star_rounded,
                    size: 11,
                    color: HorizonColors.accentAmber,
                  ),
                ),
              ),
            ] else if (subtitle != null)
              Text(
                subtitle!,
                style: const TextStyle(
                  color: HorizonColors.mutedText,
                  fontSize: 10,
                  fontFamily: 'Inter',
                  fontWeight: FontWeight.w500,
                ),
              ),
          ],
        ),
        const SizedBox(width: 8),
        Transform.flip(
          flipX: true,
          child: Icon(
            Icons.eco_outlined,
            size: 22,
            color: Colors.white.withValues(alpha: 0.78),
          ),
        ),
      ],
    );
  }
}

/// Background star field matching existing onboarding screens.
class HorizonStarsPainter extends CustomPainter {
  const HorizonStarsPainter();

  static const List<Offset> stars = [
    Offset(0.04, 0.04),
    Offset(0.35, 0.08),
    Offset(0.44, 0.15),
    Offset(0.87, 0.03),
    Offset(0.95, 0.16),
    Offset(0.08, 0.24),
    Offset(0.22, 0.29),
    Offset(0.73, 0.23),
    Offset(0.91, 0.32),
    Offset(0.05, 0.48),
    Offset(0.44, 0.42),
    Offset(0.82, 0.51),
    Offset(0.15, 0.63),
    Offset(0.92, 0.72),
    Offset(0.32, 0.82),
    Offset(0.67, 0.91),
    Offset(0.13, 0.12),
    Offset(0.58, 0.06),
    Offset(0.29, 0.54),
    Offset(0.77, 0.78),
    Offset(0.51, 0.68),
    Offset(0.96, 0.91),
    Offset(0.06, 0.87),
    Offset(0.61, 0.31),
  ];

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint();

    for (int i = 0; i < stars.length; i++) {
      paint.color = Colors.white.withValues(
        alpha: 0.16 + (i % 4) * 0.09,
      );

      canvas.drawCircle(
        Offset(
          stars[i].dx * size.width,
          stars[i].dy * size.height,
        ),
        i % 5 == 0 ? 1.0 : 0.65,
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(covariant HorizonStarsPainter oldDelegate) => false;
}
