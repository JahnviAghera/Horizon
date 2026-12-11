import 'package:app_horizon/services/supabase_service.dart';
import 'package:flutter/services.dart';

/// Standard biometric reading ingested from a connected watch or health store.
class WearableSample {
  final String sourceProvider;
  final String deviceName;
  final double? heartRateBpm;
  final double? hrvRmssdMs;
  final double? respiratoryRateRpm;
  final double? spo2Percent;
  final DateTime sampledAt;

  const WearableSample({
    required this.sourceProvider,
    required this.deviceName,
    this.heartRateBpm,
    this.hrvRmssdMs,
    this.respiratoryRateRpm,
    this.spo2Percent,
    required this.sampledAt,
  });
}

/// Platform-agnostic bridge for connecting any smartwatch or BLE heart-rate monitor.
///
/// Supports:
/// - **iOS**: Apple Watch via HealthKit (`HKQuantityTypeIdentifierHeartRate`,
///   `heartRateVariabilitySDNN`, `respiratoryRate`, `oxygenSaturation`).
/// - **Android**: Wear OS / Samsung / Garmin / Fitbit via Android Health Connect
///   and standard Bluetooth Low Energy GATT Heart Rate Service (`0x180D`).
class HorizonWearableService {
  HorizonWearableService._();

  static final HorizonWearableService instance = HorizonWearableService._();

  static const MethodChannel _channel =
      MethodChannel('com.example.app_horizon/wearables');

  bool _connected = false;
  String _connectedDevice = 'Not connected';
  WearableSample? _latestSample;

  bool get isConnected => _connected;
  String get connectedDevice => _connectedDevice;
  WearableSample? get latestSample => _latestSample;

  /// Requests native HealthKit / Health Connect / BLE permissions and checks device status.
  Future<bool> connectWatch() async {
    try {
      final result = await _channel.invokeMapMethod<String, dynamic>(
        'connectWearable',
      );
      if (result != null) {
        _connected = result['connected'] as bool? ?? false;
        _connectedDevice =
            (result['deviceName'] as String?) ?? 'Watch Connected';
        return _connected;
      }
    } on MissingPluginException {
      // Safe fallback in headless tests or unsupported platforms.
    } on PlatformException {
      return false;
    }
    return false;
  }

  /// Pulls the latest biometric sample from the connected watch and queues it for Supabase sync.
  Future<WearableSample?> syncLatestBiometrics() async {
    try {
      final result = await _channel.invokeMapMethod<String, dynamic>(
        'readLatestBiometrics',
      );
      if (result != null && result['heartRateBpm'] != null) {
        final sample = WearableSample(
          sourceProvider:
              (result['sourceProvider'] as String?) ?? 'ble_gatt_hr',
          deviceName: (result['deviceName'] as String?) ?? _connectedDevice,
          heartRateBpm: (result['heartRateBpm'] as num?)?.toDouble(),
          hrvRmssdMs: (result['hrvRmssdMs'] as num?)?.toDouble(),
          respiratoryRateRpm:
              (result['respiratoryRateRpm'] as num?)?.toDouble(),
          spo2Percent: (result['spo2Percent'] as num?)?.toDouble(),
          sampledAt: DateTime.now(),
        );
        _latestSample = sample;
        await HorizonSupabaseService.instance.recordWearableSample(sample);
        return sample;
      }
    } on MissingPluginException {
      return null;
    } on PlatformException {
      return null;
    }
    return null;
  }
}
