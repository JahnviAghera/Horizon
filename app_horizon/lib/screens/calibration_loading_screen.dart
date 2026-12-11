import 'dart:async';
import 'package:app_horizon/models/onboarding_flow_data.dart';
import 'package:app_horizon/screens/custom_plan_screen.dart';
import 'package:app_horizon/widgets/horizon_background.dart';
import 'package:flutter/material.dart';

/// Screen 9 of the flow: Segmented calibration progress animation.
class CalibrationLoadingScreen extends StatefulWidget {
  final OnboardingFlowData flowData;

  const CalibrationLoadingScreen({
    super.key,
    this.flowData = const OnboardingFlowData(),
  });

  @override
  State<CalibrationLoadingScreen> createState() =>
      _CalibrationLoadingScreenState();
}

class _CalibrationLoadingScreenState extends State<CalibrationLoadingScreen> {
  static const int _totalSteps = 32;
  int _filledSteps = 1;
  Timer? _stepTimer;

  @override
  void initState() {
    super.initState();
    _stepTimer = Timer.periodic(const Duration(milliseconds: 80), (timer) {
      if (!mounted) {
        timer.cancel();
        return;
      }
      if (_filledSteps < _totalSteps) {
        setState(() => _filledSteps++);
      } else {
        timer.cancel();
        Navigator.pushReplacement(
          context,
          PageRouteBuilder(
            pageBuilder: (_, _, _) =>
                CustomPlanScreen(flowData: widget.flowData),
            transitionsBuilder: (_, animation, _, child) =>
                FadeTransition(opacity: animation, child: child),
            transitionDuration: const Duration(milliseconds: 350),
          ),
        );
      }
    });
  }

  @override
  void dispose() {
    _stepTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return HorizonBackground(
      child: HorizonResponsiveColumn(
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
        children: [
          const HorizonLogo(),
          const Spacer(flex: 2),
          const HorizonGlassOrbCard(),
          const SizedBox(height: 36),
          const Text(
            'Just a second',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: Colors.white,
              fontSize: 26,
              fontFamily: 'Inter',
              fontWeight: FontWeight.w700,
              letterSpacing: -0.6,
            ),
          ),
          const SizedBox(height: 22),

          // 32-tick segmented progress bar
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: List.generate(_totalSteps, (index) {
              final active = index < _filledSteps;
              return AnimatedContainer(
                duration: const Duration(milliseconds: 120),
                width: 3.5,
                height: 15,
                margin: const EdgeInsets.symmetric(horizontal: 2.2),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(2),
                  color: active
                      ? const Color(0xFF4C6FFF)
                      : Colors.white.withValues(alpha: 0.14),
                  boxShadow: active
                      ? [
                          BoxShadow(
                            color: const Color(0xFF4C6FFF)
                                .withValues(alpha: 0.45),
                            blurRadius: 6,
                          ),
                        ]
                      : null,
                ),
              );
            }),
          ),
          const SizedBox(height: 16),

          const Text(
            'We are creating your custom experience',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: HorizonColors.mutedText,
              fontSize: 13.5,
              fontFamily: 'Inter',
              fontWeight: FontWeight.w500,
            ),
          ),
          const Spacer(flex: 3),
        ],
      ),
    );
  }
}
