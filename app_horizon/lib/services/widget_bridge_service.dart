import 'package:flutter/services.dart';

/// Bridges live Horizon metrics from Flutter to native Home/Lock Screen widgets.
///
/// Android stores values in `SharedPreferences("horizon_widget_prefs")` and
/// triggers `AppWidgetManager.ACTION_APPWIDGET_UPDATE`.
/// iOS writes values into App Group `UserDefaults(suiteName: "group.com.example.appHorizon")`
/// and calls `WidgetCenter.shared.reloadAllTimelines()`.
class HorizonWidgetBridge {
  HorizonWidgetBridge._();

  static const MethodChannel _channel =
      MethodChannel('com.example.app_horizon/widgets');

  /// Pushes the latest user metrics to native iOS WidgetKit and Android AppWidgets.
  static Future<void> syncMetrics({
    required int breathScore,
    required int streakDays,
    required int todayMinutes,
    required int dailyGoalMinutes,
    required String nextReminder,
    required String themeMode,
  }) async {
    try {
      await _channel.invokeMethod<void>('syncWidgetData', <String, dynamic>{
        'breathScore': breathScore,
        'streakDays': streakDays,
        'todayMinutes': todayMinutes,
        'dailyGoalMinutes': dailyGoalMinutes,
        'nextReminder': nextReminder,
        'themeMode': themeMode,
      });
    } on MissingPluginException {
      // Safe no-op during widget tests or desktop targets without widget bindings.
    } on PlatformException {
      // Avoid interrupting UX if native widget refresh fails transiently.
    }
  }
}
