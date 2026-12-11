import 'dart:async';
import 'package:app_horizon/models/onboarding_flow_data.dart';
import 'package:app_horizon/screens/exhale_test_screen.dart';
import 'package:app_horizon/widgets/horizon_background.dart';
import 'package:flutter/material.dart';

/// Screen 2 of the flow: Guided full-inhale preparation before timing exhale.
class BreathingTest extends StatefulWidget {
  final VoidCallback? onContinue;
  final OnboardingFlowData flowData;

  const BreathingTest({
    super.key,
    this.onContinue,
    this.flowData = const OnboardingFlowData(),
  });

  @override
  State<BreathingTest> createState() => _BreathingTestState();
}

class _BreathingTestState extends State<BreathingTest>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _breathAnimation;
  Timer? _advanceTimer;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 4200),
    );

    _breathAnimation = CurvedAnimation(
      parent: _controller,
      curve: Curves.easeInOutCubic,
    );

    _controller.addStatusListener(_handleAnimationStatus);
    _controller.forward();
  }

  void _handleAnimationStatus(AnimationStatus status) {
    if (status == AnimationStatus.completed && mounted) {
      _advanceTimer = Timer(const Duration(milliseconds: 450), _advance);
    }
  }

  void _advance() {
    if (!mounted) return;
    if (widget.onContinue != null) {
      widget.onContinue!();
      return;
    }

    Navigator.of(context).pushReplacement(
      PageRouteBuilder(
        pageBuilder: (_, _, _) => ExhaleTestScreen(flowData: widget.flowData),
        transitionsBuilder: (_, animation, _, child) =>
            FadeTransition(opacity: animation, child: child),
        transitionDuration: const Duration(milliseconds: 350),
      ),
    );
  }

  @override
  void dispose() {
    _advanceTimer?.cancel();
    _controller.removeStatusListener(_handleAnimationStatus);
    _controller.dispose();
    super.dispose();
  }

  Widget _buildBreathingOrb() {
    return AnimatedBuilder(
      animation: _breathAnimation,
      child: SizedBox(
        width: 310,
        height: 310,
        child: Stack(
          alignment: Alignment.center,
          children: [
            Container(
              width: 300,
              height: 300,
              decoration: ShapeDecoration(
                color: const Color(0x0CB7BDFF),
                shape: OvalBorder(
                  side: BorderSide(
                    width: 1,
                    color: Colors.white.withValues(alpha: 0.08),
                  ),
                ),
              ),
            ),
            Container(
              width: 236,
              height: 236,
              decoration: ShapeDecoration(
                color: const Color(0x14B7BDFF),
                shape: OvalBorder(
                  side: BorderSide(
                    width: 1,
                    color: Colors.white.withValues(alpha: 0.08),
                  ),
                ),
              ),
            ),
            Container(
              width: 176,
              height: 176,
              decoration: const ShapeDecoration(
                color: Color(0x1EB7BDFF),
                shape: OvalBorder(),
              ),
            ),
            Container(
              width: 150,
              height: 150,
              decoration: const ShapeDecoration(
                gradient: RadialGradient(
                  center: Alignment(0.35, 0.35),
                  radius: 0.65,
                  colors: [
                    Colors.white,
                    HorizonColors.portalWarm,
                    HorizonColors.accentAmber,
                  ],
                ),
                shape: OvalBorder(),
                shadows: [
                  BoxShadow(
                    color: Color(0x80F5A04A),
                    blurRadius: 44,
                    spreadRadius: 5,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
      builder: (context, child) {
        final scale = 0.84 + (_breathAnimation.value * 0.16);
        return RepaintBoundary(
          child: Transform.scale(scale: scale, child: child),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return HorizonBackground(
      warmHorizonGlow: true,
      child: SafeArea(
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: _advance,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Spacer(flex: 3),
                _buildBreathingOrb(),
                const SizedBox(height: 34),
                const Text(
                  'Inhale fully',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 28,
                    fontFamily: 'Inter',
                    fontWeight: FontWeight.w700,
                    height: 1.2,
                    letterSpacing: -0.7,
                  ),
                ),
                const SizedBox(height: 10),
                const Text(
                  'Fill your lungs, then get ready to exhale',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: HorizonColors.secondaryText,
                    fontSize: 15,
                    fontFamily: 'Inter',
                    fontWeight: FontWeight.w400,
                    height: 1.4,
                    letterSpacing: -0.1,
                  ),
                ),
                const Spacer(flex: 3),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
