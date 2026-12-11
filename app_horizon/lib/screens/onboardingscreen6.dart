import 'package:app_horizon/models/onboarding_flow_data.dart';
import 'package:app_horizon/screens/breathingtest.dart';
import 'package:app_horizon/screens/horizon_primary_button.dart';
import 'package:app_horizon/screens/reminder_time_screen.dart';
import 'package:app_horizon/widgets/horizon_background.dart';
import 'package:flutter/material.dart';

/// Screen 1 of the calibration & onboarding flow: Lung test introduction.
class Onboarding6 extends StatelessWidget {
  final VoidCallback? onContinue;
  final VoidCallback? onOptOut;
  final OnboardingFlowData flowData;

  const Onboarding6({
    super.key,
    this.onContinue,
    this.onOptOut,
    this.flowData = const OnboardingFlowData(),
  });

  void _continue(BuildContext context) {
    if (onContinue != null) {
      onContinue!();
      return;
    }

    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (_) => BreathingTest(flowData: flowData),
      ),
    );
  }

  void _skip(BuildContext context) {
    if (onOptOut != null) {
      onOptOut!();
      return;
    }

    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (_) => ReminderTimeScreen(
          flowData: flowData.copyWith(optedOutLungTest: true),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return HorizonBackground(
      child: HorizonResponsiveColumn(
        padding: const EdgeInsets.fromLTRB(24, 16, 24, 18),
        children: [
              const HorizonLogo(),
              const Spacer(flex: 2),
              const HorizonGlassOrbCard(),
              const Spacer(flex: 2),
              const Text(
                'Let’s do a quick lung test to\ncalibrate your app',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 22,
                  fontFamily: 'Inter',
                  fontWeight: FontWeight.w600,
                  height: 1.3,
                  letterSpacing: -0.5,
                ),
              ),
              const SizedBox(height: 12),
              const Text(
                'This will test how long you can exhale',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: HorizonColors.secondaryText,
                  fontSize: 15,
                  fontFamily: 'Inter',
                  height: 1.4,
                ),
              ),
              const Spacer(flex: 3),
              HorizonPrimaryButton(
                label: 'Next',
                onPressed: () => _continue(context),
              ),
              const SizedBox(height: 8),
              TextButton(
                onPressed: () => _skip(context),
                style: TextButton.styleFrom(
                  foregroundColor: HorizonColors.mutedText,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 20,
                    vertical: 8,
                  ),
                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                ),
                child: const Text(
                  'Opt out',
                  style: TextStyle(
                    fontFamily: 'Inter',
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
            ],
      ),
    );
  }
}
