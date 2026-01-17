/// Model for threshold configuration
class ThresholdConfig {
  final bool enabled;
  final String sensor;
  final String operator;
  final double value;

  ThresholdConfig({
    required this.enabled,
    required this.sensor,
    required this.operator,
    required this.value,
  });

  /// Create ThresholdConfig from JSON response
  factory ThresholdConfig.fromJson(Map<String, dynamic> json) {
    return ThresholdConfig(
      enabled: json['enabled'] as bool,
      sensor: json['sensor'] as String,
      operator: json['operator'] as String,
      value: (json['value'] as num).toDouble(),
    );
  }

  /// Convert to JSON for sending to ESP32
  Map<String, dynamic> toJson() {
    return {
      'enabled': enabled,
      'sensor': sensor,
      'operator': operator,
      'value': value,
    };
  }

  /// Create a copy with some fields changed
  ThresholdConfig copyWith({
    bool? enabled,
    String? sensor,
    String? operator,
    double? value,
  }) {
    return ThresholdConfig(
      enabled: enabled ?? this.enabled,
      sensor: sensor ?? this.sensor,
      operator: operator ?? this.operator,
      value: value ?? this.value,
    );
  }

  /// Get human-readable description
  String get description {
    String action = enabled ? 'LED turns ON' : 'LED disabled';
    return '$action when $sensor $operator $value';
  }

  @override
  String toString() {
    return 'ThresholdConfig(enabled: $enabled, sensor: $sensor, operator: $operator, value: $value)';
  }
}