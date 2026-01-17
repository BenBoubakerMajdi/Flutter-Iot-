import 'package:esp32_iot_dashboard/models/device_info.dart';
import 'package:esp32_iot_dashboard/models/sensor_reading.dart';
import 'package:esp32_iot_dashboard/services/esp32_api_service.dart';
import 'package:esp32_iot_dashboard/services/firebase_service.dart';
import 'package:flutter/foundation.dart';
import 'dart:async';
import '../models/sensor_data.dart';
import '../models/led_status.dart';
import '../models/threshold_config.dart';
import '../models/system_info.dart';
import '../config.dart';

/// Provider for managing IoT system state
///
/// This class manages all communication with the ESP32
/// and notifies UI when data changes.
class IoTProvider extends ChangeNotifier {
  final ESP32ApiService _api;
  final FirebaseService _firebase = FirebaseService();

  // State variables
  double? _temperature;
  int? _light;
  LEDStatus? _ledStatus;
  ThresholdConfig? _threshold;
  SystemInfo? _systemInfo;

  bool _isLoading = false;
  String? _error;
  bool _isConnected = false;

  // Auto-refresh timer
  Timer? _autoRefreshTimer;

  IoTProvider(this._api);

  // Getters
  double? get temperature => _temperature;
  int? get light => _light;
  LEDStatus? get ledStatus => _ledStatus;
  ThresholdConfig? get threshold => _threshold;
  SystemInfo? get systemInfo => _systemInfo;
  bool get isLoading => _isLoading;
  String? get error => _error;
  bool get isConnected => _isConnected;

  /// Initialize provider and fetch initial data
  Future<void> initialize() async {
    await fetchStatus();
    startAutoRefresh();
  }

  /// Start automatic refresh timer
  void startAutoRefresh() {
    _autoRefreshTimer?.cancel();
    _autoRefreshTimer = Timer.periodic(
      AppConfig.autoRefreshInterval,
          (_) => fetchStatus(silent: true),
    );
  }

  /// Stop automatic refresh
  void stopAutoRefresh() {
    _autoRefreshTimer?.cancel();
  }

  @override
  void dispose() {
    _autoRefreshTimer?.cancel();
    super.dispose();
  }

  /// Fetch complete system status
  Future<void> fetchStatus({bool silent = false}) async {
    if (!silent) {
      _isLoading = true;
      _error = null;
      notifyListeners();
    }

    try {
      final status = await _api.getStatus();

      // Parse sensor data
      if (status['sensors'] != null) {
        final sensors = status['sensors'] as Map<String, dynamic>;

        if (sensors['temperature'] != null && sensors['temperature']['value'] != null) {
          final tempValue = (sensors['temperature']['value'] as num).toDouble();
          _temperature = tempValue;

          _firebase.saveSensorReading(
            SensorReading.fromSensorData(
              sensorType: 'temperature',
              value: tempValue,
              unit: '°C',
              location: "ESP32 Breadboard",
            ),
          );
        }

        if (sensors['light'] != null && sensors['light']['value'] != null) {
          final lightValue = sensors['light']['value'];
          _light = (lightValue is int) ? lightValue : (lightValue as num).toInt();

          _firebase.saveSensorReading(
            SensorReading.fromSensorData(
              sensorType: 'light',
              value: _light!.toDouble(),
              unit: 'lux',
              location: 'ESP32 Breadboard',
            ),
          );
        }
      }

      // Parse LED status
      if (status['led'] != null) {
        _ledStatus = LEDStatus.fromJson(status['led'] as Map<String, dynamic>);
      }

      // Parse threshold
      if (status['threshold'] != null) {
        final thresholdData = status['threshold'] as Map<String, dynamic>;
        _threshold = ThresholdConfig(
          enabled: thresholdData['enabled'] as bool? ?? false,
          sensor: thresholdData['sensor'] as String? ?? 'light',
          operator: thresholdData['operator'] as String? ?? '<',
          value: (thresholdData['value'] as num?)?.toDouble() ?? 300.0,
        );
      }

      _isConnected = true;
      _error = null;

    } catch (e) {
      _error = e.toString();
      _isConnected = false;

      if (kDebugMode) {
        print('Error fetching status: $e');
      }
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Fetch system information
  Future<void> fetchSystemInfo() async {
    try {
      _systemInfo = await _api.getInfo();
      _isConnected = true;
      notifyListeners();
    } catch (e) {
      _error = e.toString();
      _isConnected = false;
      notifyListeners();
    }
  }

  /// Turn LED on
  Future<void> turnOnLED() async {
    if (_ledStatus?.isAutomatic ?? false) {
      _error = 'Cannot control LED in automatic mode';
      notifyListeners();
      return;
    }

    try {
      await _api.setLEDAction('on');
      await fetchStatus(silent: true);
    } catch (e) {
      _error = e.toString();
      notifyListeners();
    }
  }

  /// Turn LED off
  Future<void> turnOffLED() async {
    if (_ledStatus?.isAutomatic ?? false) {
      _error = 'Cannot control LED in automatic mode';
      notifyListeners();
      return;
    }

    try {
      await _api.setLEDAction('off');
      await fetchStatus(silent: true);
    } catch (e) {
      _error = e.toString();
      notifyListeners();
    }
  }

  /// Toggle LED
  Future<void> toggleLED() async {
    if (_ledStatus?.isAutomatic ?? false) {
      _error = 'Cannot control LED in automatic mode';
      notifyListeners();
      return;
    }

    try {
      await _api.setLEDAction('toggle');
      await fetchStatus(silent: true);
    } catch (e) {
      _error = e.toString();
      notifyListeners();
    }
  }

  /// Set LED mode (manual or automatic) (continued)
  Future<void> setLEDMode(String mode) async {
    try {
      await _api.setLEDMode(mode);
      await fetchStatus(silent: true);
    } catch (e) {
      _error = e.toString();
      notifyListeners();
    }
  }

  /// Update threshold configuration
  Future<void> updateThreshold(ThresholdConfig config) async {
    try {
      await _api.setThreshold(config);
      await fetchStatus(silent: true);
    } catch (e) {
      _error = e.toString();
      notifyListeners();
    }
  }

  /// Clear error message
  void clearError() {
    _error = null;
    notifyListeners();
  }

  /// Test connection to ESP32
  Future<bool> testConnection() async {
    try {
      await _api.getInfo();
      _isConnected = true;
      _error = null;
      notifyListeners();
      return true;
    } catch (e) {
      _isConnected = false;
      _error = 'Cannot connect to ESP32: $e';
      notifyListeners();
      return false;
    }
  }
}