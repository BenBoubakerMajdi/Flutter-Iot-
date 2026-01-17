/// Model for sensor reading data
class SensorData {
  final String sensor;
  final double value;
  final String unit;
  final int timestamp;

  SensorData({
    required this.sensor,
    required this.value,
    required this.unit,
    required this.timestamp,
  });

  /// Create SensorData from JSON response
  factory SensorData.fromJson(Map<String, dynamic> json) {
    return SensorData(
      sensor: json['sensor'] as String,
      value: (json['value'] as num).toDouble(),
      unit: json['unit'] as String,
      timestamp: json['timestamp'] as int,
    );
  }

  /// Convert to JSON
  Map<String, dynamic> toJson() {
    return {
      'sensor': sensor,
      'value': value,
      'unit': unit,
      'timestamp': timestamp,
    };
  }

  @override
  String toString() {
    return 'SensorData(sensor: $sensor, value: $value, unit: $unit)';
  }
}