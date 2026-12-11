import 'package:app_horizon/models/onboarding_flow_data.dart';
import 'package:app_horizon/screens/achievements_and_streak_screens.dart';
import 'package:app_horizon/screens/auth_screen.dart';
import 'package:app_horizon/screens/breathing_exercises_screen.dart';
import 'package:app_horizon/screens/breathing_session_screen.dart';
import 'package:app_horizon/screens/breathingtest.dart';
import 'package:app_horizon/screens/calibration_loading_screen.dart';
import 'package:app_horizon/screens/class_collection_screen.dart';
import 'package:app_horizon/screens/custom_plan_screen.dart';
import 'package:app_horizon/screens/exercise_detail_screen.dart';
import 'package:app_horizon/screens/exhale_test_screen.dart';
import 'package:app_horizon/screens/guided_audio_player_screen.dart';
import 'package:app_horizon/screens/horizon_screen.dart';
import 'package:app_horizon/screens/insights_and_widgets_screens.dart';
import 'package:app_horizon/screens/login_screen.dart';
import 'package:app_horizon/screens/lung_score_screen.dart';
import 'package:app_horizon/screens/notification_permission_screen.dart';
import 'package:app_horizon/screens/onboardingscreen6.dart';
import 'package:app_horizon/screens/practice_home_screen.dart';
import 'package:app_horizon/screens/referral_leaderboard_screen.dart';
import 'package:app_horizon/screens/reminder_time_screen.dart';
import 'package:app_horizon/screens/research_consent_screen.dart';
import 'package:app_horizon/screens/session_complete_screen.dart';
import 'package:app_horizon/screens/settings_screens.dart';
import 'package:app_horizon/screens/welcome_screen.dart';
import 'package:app_horizon/screens/wind_down_screens.dart';
import 'package:app_horizon/services/supabase_service.dart';
import 'package:app_horizon/widgets/horizon_background.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lucide_icons/lucide_icons.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUp(() async {
    SharedPreferences.setMockInitialValues(<String, Object>{});
    await HorizonSupabaseService.instance.deleteAccountAndClearLocal();
  });

  test('Asymptotic exhale scoring scales across 3s-30s without early cap', () {
    final s5 = OnboardingFlowData.computeLungScore(4.8);
    final s10 = OnboardingFlowData.computeLungScore(10.0);
    final s20 = OnboardingFlowData.computeLungScore(20.0);
    expect(s5, inInclusiveRange(40, 50));
    expect(s10, greaterThan(s5));
    expect(s20, greaterThan(s10));
    expect(s20, lessThanOrEqualTo(100));
  });

  testWidgets('Calibration intro navigates to inhale test or opts out',
      (WidgetTester tester) async {
    await tester.pumpWidget(const MaterialApp(home: Onboarding6()));

    expect(
      find.text('Let’s do a quick lung test to\ncalibrate your app'),
      findsOneWidget,
    );

    await tester.tap(find.text('Next'));
    await tester.pumpAndSettle();

    expect(find.byType(BreathingTest), findsOneWidget);
    expect(find.text('Inhale fully'), findsOneWidget);

    await tester.pump(const Duration(milliseconds: 4700));
    await tester.pumpAndSettle();
    expect(find.byType(ExhaleTestScreen), findsOneWidget);

    final exhaleGesture = await tester.startGesture(
      tester.getCenter(find.text('Hold here')),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 1200));
    await exhaleGesture.up();
    await tester.pumpAndSettle();
    expect(find.byType(LungScoreScreen), findsOneWidget);
  });

  testWidgets('Opting out of lung test goes to reminder schedule',
      (WidgetTester tester) async {
    await tester.pumpWidget(const MaterialApp(home: Onboarding6()));

    await tester.tap(find.text('Opt out'));
    await tester.pumpAndSettle();

    expect(find.byType(ReminderTimeScreen), findsOneWidget);
    expect(find.text('When would you like\nto do Horizon?'), findsOneWidget);
  });

  testWidgets(
      'Lung score -> reminder -> notification -> loading -> plan -> auth -> consent -> home (paywall bypassed)',
      (WidgetTester tester) async {
    const flow = OnboardingFlowData(exhaleSeconds: 4.8);
    await tester.pumpWidget(
      const MaterialApp(
        home: LungScoreScreen(flowData: flow),
      ),
    );

    expect(find.text('4.8'), findsNWidgets(2));
    expect(find.text('${flow.lungScore}'), findsOneWidget);

    await tester.tap(find.text('Save and Continue'));
    await tester.pumpAndSettle();
    expect(find.byType(ReminderTimeScreen), findsOneWidget);

    await tester.tap(find.text('Afternoon'));
    await tester.pumpAndSettle();
    expect(find.text('High Five to Commit'), findsOneWidget);

    await tester.tap(find.byIcon(LucideIcons.hand));
    await tester.pump(const Duration(milliseconds: 1200));
    await tester.pumpAndSettle();

    expect(find.byType(NotificationPermissionScreen), findsOneWidget);
    await tester.tap(find.text('Allow'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 350));

    expect(find.byType(CalibrationLoadingScreen), findsOneWidget);
    expect(find.text('Just a second'), findsOneWidget);

    await tester.pump(const Duration(milliseconds: 2800));
    await tester.pumpAndSettle();

    expect(find.byType(CustomPlanScreen), findsOneWidget);
    expect(find.text('Your custom plan\nis ready'), findsOneWidget);

    // Paywall is temporarily commented out; tapping Let's Go navigates directly to AuthScreen.
    await tester.tap(find.text('Let’s Go'));
    await tester.pumpAndSettle();

    expect(find.byType(AuthScreen), findsOneWidget);
    expect(find.text('Backed by\nneuroscience'), findsOneWidget);

    // First-time skip prompts Terms/Privacy & Research consent gate.
    await tester.tap(find.text('Skip'));
    await tester.pumpAndSettle();

    expect(find.byType(ResearchConsentScreen), findsOneWidget);
    await tester.tap(find.byType(Checkbox).at(0));
    await tester.tap(find.byType(Checkbox).at(1));
    await tester.pump();
    await tester.tap(find.text('Agree & Continue'));
    await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 80)));
    await tester.pumpAndSettle();

    expect(find.byType(PracticeHomeScreen), findsOneWidget);
    expect(find.text('Start'), findsOneWidget);
  });

  testWidgets('Welcome -> Partner Club Login -> Auth -> Log in modal -> Home',
      (WidgetTester tester) async {
    await tester.pumpWidget(const MaterialApp(home: WelcomeScreen()));

    expect(find.text('Get Started'), findsOneWidget);

    await tester.tap(find.text('Have an account? Log in'));
    await tester.pumpAndSettle();

    expect(find.byType(LoginScreen), findsOneWidget);
    await tester.tap(find.text('Yes'));
    await tester.pumpAndSettle();

    expect(find.byType(AuthScreen), findsOneWidget);
    await tester.ensureVisible(find.text('Have another account? Log in'));
    await tester.tap(find.text('Have another account? Log in'));
    await tester.pumpAndSettle();

    expect(
      find.text('Welcome back. Pick up your streak where\nyou left off.'),
      findsOneWidget,
    );
    await tester.tap(find.widgetWithText(ElevatedButton, 'Log in'));
    await tester.pumpAndSettle();

    // Paywall bypassed on login too; goes directly to PracticeHomeScreen.
    expect(find.byType(PracticeHomeScreen), findsOneWidget);
    expect(find.text('Recommended'), findsOneWidget);
    expect(find.text('Wake Up'), findsOneWidget);
    expect(find.text('Calm Down'), findsOneWidget);
    expect(find.text('Breathing Exercises'), findsOneWidget);
    expect(find.text('Based on your goals'), findsOneWidget);
    expect(find.text('Calming Body and Mind'), findsOneWidget);
    expect(find.text('Explore by Category'), findsOneWidget);

    await tester.ensureVisible(find.text('View all').first);
    await tester.tap(find.text('View all').first);
    await tester.pumpAndSettle();

    expect(find.byType(BreathingExercisesScreen), findsOneWidget);
    expect(find.text('3-Part Breath'), findsOneWidget);
  });

  testWidgets('Start opens guided breathing session and records real session',
      (WidgetTester tester) async {
    await tester.pumpWidget(
      const MaterialApp(home: PracticeHomeScreen(isReturningUser: true)),
    );

    expect(find.text('0'), findsNWidgets(2));

    await tester.tap(find.text('Start'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));

    expect(find.byType(BreathingSessionScreen), findsOneWidget);
    expect(find.text('Inhale'), findsOneWidget);

    await tester.pump(const Duration(milliseconds: 4200));
    expect(find.text('Exhale'), findsOneWidget);

    await tester.tap(find.byTooltip('Finish session'));
    await tester.pumpAndSettle();

    expect(find.byType(SessionCompleteScreen), findsOneWidget);
    expect(find.text('Breaths'), findsOneWidget);

    await tester.tap(find.text('Continue'));
    await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 50)));
    await tester.pumpAndSettle();

    expect(find.byType(PracticeHomeScreen), findsOneWidget);
    expect(HorizonSupabaseService.instance.progress.totalSessions, 1);
  });

  testWidgets('Splash animates monogram to wordmark and transitions to Welcome',
      (WidgetTester tester) async {
    await tester.pumpWidget(const MaterialApp(home: HorizonScreen()));

    expect(find.byType(HorizonAnimatedSplash), findsOneWidget);
    expect(find.byType(HorizonMonogram), findsOneWidget);
    expect(find.text('orizon'), findsOneWidget);

    await tester.pump(const Duration(milliseconds: 2900));
    await tester.pumpAndSettle();

    expect(find.byType(WelcomeScreen), findsOneWidget);
  });

  testWidgets('Discover, Audio Player, You, Settings, and Referrals render without fake data',
      (WidgetTester tester) async {
    await tester.pumpWidget(
      const MaterialApp(home: PracticeHomeScreen(isReturningUser: true)),
    );

    await tester.tap(find.text('Discover'));
    await tester.pumpAndSettle();
    expect(find.text('Daily Classes'), findsOneWidget);

    await tester.drag(find.byType(ListView), const Offset(0, -350));
    await tester.pumpAndSettle();
    expect(find.text('Breathe Easy'), findsOneWidget);

    await tester.tap(find.text('Breathe Easy'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.byType(GuidedAudioPlayerScreen), findsOneWidget);

    await tester.tap(find.byIcon(Icons.arrow_back_ios_new_rounded));
    await tester.pumpAndSettle();

    await tester.tap(find.text('You'));
    await tester.pumpAndSettle();
    expect(find.text('Breath Score'), findsOneWidget);

    await tester.tap(find.byIcon(Icons.menu_rounded));
    await tester.pumpAndSettle();
    expect(find.byType(SettingsScreen), findsOneWidget);
    expect(find.text('Horizon Member'), findsOneWidget);

    await tester.tap(find.text('App icon'));
    await tester.pumpAndSettle();
    expect(find.byType(AppIconScreen), findsOneWidget);
  });

  testWidgets('Sub-screens render cleanly', (WidgetTester tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: ExerciseDetailScreen(
          exercise: BreathingExerciseItem(title: 'Calm'),
        ),
      ),
    );
    expect(find.text('Calm'), findsOneWidget);

    await tester.pumpWidget(const MaterialApp(home: ClassCollectionScreen()));
    expect(find.text('21 classes'), findsOneWidget);

    await tester.pumpWidget(const MaterialApp(home: InsightsScreen()));
    expect(find.text('Insights'), findsOneWidget);

    await tester.pumpWidget(const MaterialApp(home: WindDownScreen()));
    expect(find.text('Wind down'), findsOneWidget);

    await tester.pumpWidget(const MaterialApp(home: AchievementsScreen()));
    expect(find.text('Achievements'), findsOneWidget);

    await tester.pumpWidget(const MaterialApp(home: ReferralLeaderboardScreen()));
    expect(find.text('Referrals & Leaderboard'), findsOneWidget);
  });
}
