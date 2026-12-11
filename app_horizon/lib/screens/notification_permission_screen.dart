import 'package:app_horizon/models/onboarding_flow_data.dart';
import 'package:app_horizon/screens/calibration_loading_screen.dart';
import 'package:app_horizon/widgets/horizon_background.dart';
import 'package:flutter/material.dart';

/// Screen 8 of the flow: Daily consistency notification prompt.
class NotificationPermissionScreen extends StatelessWidget {
  final OnboardingFlowData flowData;

  const NotificationPermissionScreen({
    super.key,
    this.flowData = const OnboardingFlowData(),
  });

  void _finish(BuildContext context, {required bool allowed}) {
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (_) => CalibrationLoadingScreen(
          flowData: flowData.copyWith(notificationsAllowed: allowed),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return HorizonBackground(
      child: HorizonResponsiveColumn(
        padding: const EdgeInsets.fromLTRB(24, 12, 24, 24),
        children: [
              Align(
                alignment: Alignment.centerRight,
                child: TextButton(
                  onPressed: () => _finish(context, allowed: false),
                  child: const Text(
                    'Skip',
                    style: TextStyle(
                      color: HorizonColors.mutedText,
                      fontSize: 14,
                      fontFamily: 'Inter',
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 12),
              const Text(
                'Great! We will help you\nstay consistent.',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 27,
                  fontFamily: 'Inter',
                  fontWeight: FontWeight.w700,
                  height: 1.24,
                  letterSpacing: -0.7,
                ),
              ),
              const Spacer(),

              // iOS-style frosted notification dialog card
              Container(
                width: 280,
                decoration: BoxDecoration(
                  color: const Color(0xFF1D1D3B).withValues(alpha: 0.92),
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(
                    color: Colors.white.withValues(alpha: 0.14),
                    width: 1,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.45),
                      blurRadius: 30,
                      offset: const Offset(0, 12),
                    ),
                  ],
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Padding(
                      padding: EdgeInsets.fromLTRB(20, 22, 20, 18),
                      child: Column(
                        children: [
                          Text(
                            '“Horizon” would like to send you\nnotifications',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 16,
                              fontFamily: 'Inter',
                              fontWeight: FontWeight.w600,
                              height: 1.28,
                            ),
                          ),
                          SizedBox(height: 8),
                          Text(
                            'Notifications may include alerts,\nsounds and badges. You can change\nthis in Settings.',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              color: HorizonColors.secondaryText,
                              fontSize: 12.5,
                              fontFamily: 'Inter',
                              height: 1.38,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Divider(
                      height: 1,
                      color: Colors.white.withValues(alpha: 0.12),
                    ),
                    SizedBox(
                      height: 46,
                      child: Row(
                        children: [
                          Expanded(
                            child: TextButton(
                              onPressed: () => _finish(context, allowed: false),
                              child: const Text(
                                'Don’t Allow',
                                style: TextStyle(
                                  color: HorizonColors.secondaryText,
                                  fontSize: 15,
                                  fontFamily: 'Inter',
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ),
                          ),
                          Container(
                            width: 1,
                            height: double.infinity,
                            color: Colors.white.withValues(alpha: 0.12),
                          ),
                          Expanded(
                            child: TextButton(
                              onPressed: () => _finish(context, allowed: true),
                              child: const Text(
                                'Allow',
                                style: TextStyle(
                                  color: Color(0xFFD5EB78),
                                  fontSize: 15,
                                  fontFamily: 'Inter',
                                  fontWeight: FontWeight.w700,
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

              const SizedBox(height: 22),
              const Text(
                'Daily reminders help you build a\nsteady breathing habit',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: HorizonColors.mutedText,
                  fontSize: 12.5,
                  fontFamily: 'Inter',
                  height: 1.4,
                ),
              ),
              const Spacer(flex: 2),
            ],
      ),
    );
  }
}
