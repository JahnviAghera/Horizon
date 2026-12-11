import 'package:app_horizon/main.dart' as app;
import 'package:app_horizon/screens/auth_screen.dart';
import 'package:app_horizon/screens/breathing_session_screen.dart';
import 'package:app_horizon/screens/custom_plan_screen.dart';
import 'package:app_horizon/screens/exhale_test_screen.dart';
import 'package:app_horizon/screens/insights_and_widgets_screens.dart';
import 'package:app_horizon/screens/lung_score_screen.dart';
import 'package:app_horizon/screens/onboardingscreen1.dart';
import 'package:app_horizon/screens/onboardingscreen4.dart';
import 'package:app_horizon/screens/onboardingscreen5.dart';
import 'package:app_horizon/screens/onboardingscreen6.dart';
import 'package:app_horizon/screens/practice_home_screen.dart';
import 'package:app_horizon/screens/research_consent_screen.dart';
import 'package:app_horizon/screens/welcome_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:lucide_icons/lucide_icons.dart';

void main() {
  final binding = IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('Full Horizon E2E Simulator Walkthrough', (WidgetTester tester) async {
    app.main();
    await tester.pumpAndSettle(const Duration(seconds: 3));

    expect(find.byType(WelcomeScreen), findsOneWidget);
    await binding.takeScreenshot('01_welcome');

    await tester.tap(find.text('Get Started'));
    await tester.pumpAndSettle();
    expect(find.byType(Onboardingscreen1), findsOneWidget);
    await binding.takeScreenshot('02_onboarding_1');

    await tester.tap(find.text('Continue'));
    await tester.pumpAndSettle();
    await binding.takeScreenshot('03_onboarding_2');

    await tester.tap(find.text('Continue'));
    await tester.pumpAndSettle();
    await binding.takeScreenshot('04_onboarding_3');

    await tester.tap(find.text('Continue'));
    await tester.pumpAndSettle();
    expect(find.byType(Onboarding4), findsOneWidget);
    await tester.tap(find.text('Better Sleep'));
    await tester.tap(find.text('Stress or Anxiety'));
    await tester.pumpAndSettle();
    await binding.takeScreenshot('05_onboarding_goals');

    await tester.tap(find.text('Continue'));
    await tester.pumpAndSettle();
    expect(find.byType(Onboarding5), findsOneWidget);
    await binding.takeScreenshot('06_onboarding_analytics');

    await tester.tap(find.text('Let’s Go'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Next'));
    await tester.pump(const Duration(seconds: 5));
    await tester.pumpAndSettle();
    expect(find.byType(ExhaleTestScreen), findsOneWidget);

    final holdCenter = tester.getCenter(find.text('Hold here'));
    final gesture = await tester.startGesture(holdCenter);
    await tester.pump(const Duration(seconds: 4));
    await gesture.up();
    await tester.pumpAndSettle();
    expect(find.byType(LungScoreScreen), findsOneWidget);
    await binding.takeScreenshot('07_lung_score');

    await tester.tap(find.text('Save and Continue'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Afternoon'));
    await tester.pumpAndSettle();

    await tester.tap(find.byIcon(LucideIcons.hand));
    await tester.pump(const Duration(seconds: 2));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Allow'));
    await tester.pump(const Duration(seconds: 4));
    await tester.pumpAndSettle();
    expect(find.byType(CustomPlanScreen), findsOneWidget);
    await binding.takeScreenshot('08_custom_plan');

    await tester.tap(find.text('Let’s Go'));
    await tester.pumpAndSettle();
    expect(find.byType(AuthScreen), findsOneWidget);
    await binding.takeScreenshot('09_auth_neuroscience');

    await tester.tap(find.text('Skip'));
    await tester.pumpAndSettle();
    expect(find.byType(ResearchConsentScreen), findsOneWidget);
    await binding.takeScreenshot('10_privacy_consent');

    await tester.tap(find.byType(Checkbox).at(0));
    await tester.tap(find.byType(Checkbox).at(1));
    await tester.pump();
    await tester.tap(find.text('Agree & Continue'));
    await tester.pumpAndSettle(const Duration(seconds: 1));

    expect(find.byType(PracticeHomeScreen), findsOneWidget);
    await binding.takeScreenshot('11_practice_home');

    await tester.tap(find.text('Discover'));
    await tester.pumpAndSettle();
    await binding.takeScreenshot('12_discover');

    await tester.tap(find.text('You'));
    await tester.pumpAndSettle();
    await binding.takeScreenshot('13_you_profile');

    await tester.tap(find.text('Insights'));
    await tester.pumpAndSettle();
    expect(find.byType(InsightsScreen), findsOneWidget);
    await binding.takeScreenshot('14_insights');
    await tester.pageBack();
    await tester.pumpAndSettle();

    await tester.tap(find.text('Start'));
    await tester.pump(const Duration(seconds: 2));
    expect(find.byType(BreathingSessionScreen), findsOneWidget);
    await binding.takeScreenshot('15_breathing_session');
  });
}
