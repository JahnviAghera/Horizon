import Flutter
import UIKit
import WidgetKit
import HealthKit

@main
@objc class AppDelegate: FlutterAppDelegate, FlutterImplicitEngineDelegate {
  private let widgetGroupId = "group.com.example.appHorizon"
  private let healthStore = HKHealthStore()

  override func application(
    _ application: UIApplication,
    didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?
  ) -> Bool {
    return super.application(application, didFinishLaunchingWithOptions: launchOptions)
  }

  func didInitializeImplicitFlutterEngine(_ engineBridge: FlutterImplicitEngineBridge) {
    GeneratedPluginRegistrant.register(with: engineBridge.pluginRegistry)

    if let registrar = engineBridge.pluginRegistry.registrar(forPlugin: "HorizonNativeBridge") {
      let widgetChannel = FlutterMethodChannel(
        name: "com.example.app_horizon/widgets",
        binaryMessenger: registrar.messenger()
      )
      widgetChannel.setMethodCallHandler { [weak self] call, result in
        guard let self = self else { return }
        if call.method == "syncWidgetData", let args = call.arguments as? [String: Any] {
          if let defaults = UserDefaults(suiteName: self.widgetGroupId) {
            defaults.set(args["breathScore"] as? Int ?? 0, forKey: "breathScore")
            defaults.set(args["streakDays"] as? Int ?? 0, forKey: "streakDays")
            defaults.set(args["todayMinutes"] as? Int ?? 0, forKey: "todayMinutes")
            defaults.set(args["dailyGoalMinutes"] as? Int ?? 5, forKey: "dailyGoalMinutes")
            defaults.set(args["nextReminder"] as? String ?? "Not set", forKey: "nextReminder")
            defaults.set(args["themeMode"] as? String ?? "night", forKey: "themeMode")
          }
          if #available(iOS 14.0, *) {
            WidgetCenter.shared.reloadAllTimelines()
          }
          result(nil)
        } else {
          result(FlutterMethodNotImplemented)
        }
      }

      let wearableChannel = FlutterMethodChannel(
        name: "com.example.app_horizon/wearables",
        binaryMessenger: registrar.messenger()
      )
      wearableChannel.setMethodCallHandler { [weak self] call, result in
        guard let self = self else { return }
        switch call.method {
        case "connectWearable":
          guard HKHealthStore.isHealthDataAvailable() else {
            result(["connected": false, "deviceName": "HealthKit unavailable"])
            return
          }
          let readTypes: Set<HKObjectType> = [
            HKObjectType.quantityType(forIdentifier: .heartRate)!,
            HKObjectType.quantityType(forIdentifier: .heartRateVariabilitySDNN)!,
            HKObjectType.quantityType(forIdentifier: .respiratoryRate)!,
            HKObjectType.quantityType(forIdentifier: .oxygenSaturation)!
          ]
          self.healthStore.requestAuthorization(toShare: nil, read: readTypes) { ok, _ in
            DispatchQueue.main.async {
              result([
                "connected": ok,
                "deviceName": ok ? "Apple Health / Watch" : "Permission declined"
              ])
            }
          }
        case "readLatestBiometrics":
          result(nil)
        default:
          result(FlutterMethodNotImplemented)
        }
      }
    }
  }
}
