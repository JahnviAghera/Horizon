import 'package:app_horizon/screens/horizon_screen.dart';
import 'package:app_horizon/services/supabase_service.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// Application entry point.
///
/// Initializes Flutter bindings and `HorizonSupabaseService` (which restores
/// cached local state and connects to Supabase when `--dart-define` keys exist)
/// before mounting the animated splash screen.
Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await HorizonSupabaseService.instance.initialize();
  runApp(const MyApp());
}

/// Root application widget configuring global status-bar styling and splash entry.
class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return const MaterialApp(
      debugShowCheckedModeBanner: false,
      home: AnnotatedRegion<SystemUiOverlayStyle>(
        value: SystemUiOverlayStyle(
          statusBarColor: Colors.transparent,
          statusBarIconBrightness: Brightness.light,
          statusBarBrightness: Brightness.dark,
        ),
        child: HorizonScreen(),
      ),
    );
  }
}
