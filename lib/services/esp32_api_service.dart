import 'dart:convert';
import 'dart:async';
import 'package:http/http.dart' as http;
import '../config.dart';
import '../models/sensor_data.dart';
import '../models/led_status.dart';
import '../models/threshold_config.dart';
import '../models/system_info.dart';

/// Service class for communicating with ESP32 REST API
class ESP32ApiService {
  final String baseUrl;

  ESP32ApiService({String? baseUrl})
      : baseUrl = baseUrl ?? AppConfig.esp32BaseUrl;

  /// GET /api/info - Get system information
  Future<SystemInfo> getInfo() async {
    try {
      final response = await http
          .get(
        Uri.parse('$baseUrl${AppConfig.apiInfo}'),
      )
          .timeout(AppConfig.requestTimeout);

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        return SystemInfo.fromJson(data);
      } else {
        throw Exception('Failed to load system info: ${response.statusCode}');
      }
    } on TimeoutException {
      throw Exception('Request timeout - Check if ESP32 is online');
    } catch (e) {
      throw Exception('Network error: $e');
    }
  }

  /// GET /api/sensors - Get list of available sensors
  Future<List<dynamic>> getSensors() async {
    try {
      final response = await http
          .get(
        Uri.parse('$baseUrl${AppConfig.apiSensors}'),
      )
          .timeout(AppConfig.requestTimeout);

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        return data['sensors'] as List<dynamic>;
      } else {
        throw Exception('Failed to load sensors: ${response.statusCode}');
      }
    } on TimeoutException {
      throw Exception('Request timeout - Check if ESP32 is online');
    } catch (e) {
      throw Exception('Network error: $e');
    }
  }

  /// GET /api/sensors/temperature - Get temperature reading
  Future<SensorData> getTemperature() async {
    try {
      final response = await http
          .get(
        Uri.parse('$baseUrl${AppConfig.apiTemperature}'),
      )
          .timeout(AppConfig.requestTimeout);

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        return SensorData.fromJson(data);
      } else if (response.statusCode == 503) {
        throw Exception('Temperature sensor unavailable');
      } else {
        throw Exception('Failed to read temperature: ${response.statusCode}');
      }
    } on TimeoutException {
      throw Exception('Request timeout - Check if ESP32 is online');
    } catch (e) {
      throw Exception('Network error: $e');
    }
  }

  /// GET /api/sensors/light - Get light reading
  Future<SensorData> getLight() async {
    try {
      final response = await http
          .get(
        Uri.parse('$baseUrl${AppConfig.apiLight}'),
      )
          .timeout(AppConfig.requestTimeout);

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        return SensorData.fromJson(data);
      } else if (response.statusCode == 503) {
        throw Exception('Light sensor unavailable');
      } else {
        throw Exception('Failed to read light: ${response.statusCode}');
      }
    } on TimeoutException {
      throw Exception('Request timeout - Check if ESP32 is online');
    } catch (e) {
      throw Exception('Network error: $e');
    }
  }

  /// GET /api/led - Get LED status
  Future<LEDStatus> getLEDStatus() async {
    try {
      final response = await http
          .get(
        Uri.parse('$baseUrl${AppConfig.apiLed}'),
      )
          .timeout(AppConfig.requestTimeout);

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        return LEDStatus.fromJson(data);
      } else {
        throw Exception('Failed to get LED status: ${response.statusCode}');
      }
    } on TimeoutException {
      throw Exception('Request timeout - Check if ESP32 is online');
    } catch (e) {
      throw Exception('Network error: $e');
    }
  }

  /// POST /api/led - Control LED with action (on/off/toggle)
  Future<void> setLEDAction(String action) async {
    if (!['on', 'off', 'toggle'].contains(action)) {
      throw Exception('Invalid action. Must be: on, off, or toggle');
    }

    try {
      final response = await http
          .post(
        Uri.parse('$baseUrl${AppConfig.apiLed}'),
        headers: {'Content-Type': 'application/json'},
        body: json.encode({'action': action}),
      )
          .timeout(AppConfig.requestTimeout);

      if (response.statusCode != 200) {
        final data = json.decode(response.body);
        throw Exception(data['error'] ?? 'Failed to control LED');
      }
    } on TimeoutException {
      throw Exception('Request timeout - Check if ESP32 is online');
    } catch (e) {
      throw Exception('Network error: $e');
    }
  }

  /// POST /api/led - Set LED mode (manual/automatic)
  Future<void> setLEDMode(String mode) async {
    if (!['manual', 'automatic'].contains(mode)) {
      throw Exception('Invalid mode. Must be: manual or automatic');
    }

    try {
      final response = await http
          .post(
        Uri.parse('$baseUrl${AppConfig.apiLed}'),
        headers: {'Content-Type': 'application/json'},
        body: json.encode({'mode': mode}),
      )
          .timeout(AppConfig.requestTimeout);

      if (response.statusCode != 200) {
        final data = json.decode(response.body);
        throw Exception(data['error'] ?? 'Failed to set LED mode');
      }
    } on TimeoutException {
      throw Exception('Request timeout - Check if ESP32 is online');
    } catch (e) {
      throw Exception('Network error: $e');
    }
  }

  /// GET /api/threshold - Get threshold configuration
  Future<ThresholdConfig> getThreshold() async {
    try {
      final response = await http
          .get(
        Uri.parse('$baseUrl${AppConfig.apiThreshold}'),
      )
          .timeout(AppConfig.requestTimeout);

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        return ThresholdConfig.fromJson(data);
      } else {
        throw Exception('Failed to get threshold: ${response.statusCode}');
      }
    } on TimeoutException {
      throw Exception('Request timeout - Check if ESP32 is online');
    } catch (e) {
      throw Exception('Network error: $e');
    }
  }

  /// POST /api/threshold - Set threshold configuration
  Future<void> setThreshold(ThresholdConfig config) async {
    try {
      final response = await http
          .post(
        Uri.parse('$baseUrl${AppConfig.apiThreshold}'),
        headers: {'Content-Type': 'application/json'},
        body: json.encode(config.toJson()),
      )
          .timeout(AppConfig.requestTimeout);

      if (response.statusCode != 200) {
        final data = json.decode(response.body);
        throw Exception(data['error'] ?? 'Failed to set threshold');
      }
    } on TimeoutException {
      throw Exception('Request timeout - Check if ESP32 is online');
    } catch (e) {
      throw Exception('Network error: $e');
    }
  }

  /// GET /api/status - Get complete system status
  /// GET /api/status - Get complete system status
  Future<Map<String, dynamic>> getStatus() async {
    try {
      final response = await http
          .get(
        Uri.parse('$baseUrl${AppConfig.apiStatus}'),
      )
          .timeout(AppConfig.requestTimeout);

      if (response.statusCode == 200) {
        final data = json.decode(response.body) as Map<String, dynamic>;

        return data;
      } else {
        throw Exception('Failed to get status: ${response.statusCode}');
      }
    } on TimeoutException {
      throw Exception('Request timeout - Check if ESP32 is online');
    } catch (e) {
      throw Exception('Network error: $e');
    }
  }
}