import 'dart:async';
import 'package:app_horizon/screens/welcome_screen.dart';
import 'package:app_horizon/widgets/horizon_background.dart';
import 'package:flutter/material.dart';

class HorizonScreen extends StatefulWidget {
  final Widget? body;

  const HorizonScreen({
    super.key,
    this.body,
  });

  @override
  State<HorizonScreen> createState() => _HorizonScreenState();
}

class _HorizonScreenState extends State<HorizonScreen> {
  Timer? _navTimer;

  @override
  void initState() {
    super.initState();

    _navTimer = Timer(const Duration(milliseconds: 2800), () {
      if (!mounted) return;

      Navigator.pushReplacement(
        context,
        PageRouteBuilder(
          pageBuilder: (_, _, _) => const WelcomeScreen(),
          transitionsBuilder: (_, animation, _, child) =>
              FadeTransition(opacity: animation, child: child),
          transitionDuration: const Duration(milliseconds: 450),
        ),
      );
    });
  }

  @override
  void dispose() {
    _navTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: HorizonColors.skyBottom,
      body: widget.body ?? const HorizonAnimatedSplash(),
    );
  }
}

/// Splash view displaying `Light Portal.png` and animating the Horizon
/// monogram icon expanding into the full `horizon` wordmark.
class HorizonAnimatedSplash extends StatefulWidget {
  const HorizonAnimatedSplash({super.key});

  @override
  State<HorizonAnimatedSplash> createState() => _HorizonAnimatedSplashState();
}

class _HorizonAnimatedSplashState extends State<HorizonAnimatedSplash>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _iconAppear;
  late final Animation<double> _wordReveal;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2100),
    )..forward();

    _iconAppear = CurvedAnimation(
      parent: _controller,
      curve: const Interval(0.0, 0.40, curve: Curves.easeOutCubic),
    );

    _wordReveal = CurvedAnimation(
      parent: _controller,
      curve: const Interval(0.38, 0.88, curve: Curves.easeInOutCubic),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      fit: StackFit.expand,
      children: [
        Positioned.fill(
          child: Image.asset(
            'assets/images/Light Portal.png',
            fit: BoxFit.cover,
          ),
        ),
        Center(
          child: AnimatedBuilder(
            animation: _controller,
            builder: (context, _) {
              final iconOpacity = _iconAppear.value;
              final iconScale = 0.78 + (_iconAppear.value * 0.22);
              final reveal = _wordReveal.value;

              return Opacity(
                opacity: iconOpacity,
                child: Transform.scale(
                  scale: iconScale,
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.baseline,
                    textBaseline: TextBaseline.alphabetic,
                    children: [
                      // Normal Inter 'h' monogram expanding seamlessly into 'horizon'
                      const HorizonMonogram(
                        size: 46,
                        fontWeight: FontWeight.w700,
                        showGlow: true,
                      ),
                      ClipRect(
                        child: Align(
                          alignment: Alignment.centerLeft,
                          widthFactor: reveal,
                          child: Opacity(
                            opacity: reveal.clamp(0.0, 1.0),
                            child: const Text(
                              'orizon',
                              style: TextStyle(
                                fontSize: 46,
                                fontFamily: 'Inter',
                                fontWeight: FontWeight.w700,
                                color: Colors.white,
                                letterSpacing: -1.4,
                                height: 1.0,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}
