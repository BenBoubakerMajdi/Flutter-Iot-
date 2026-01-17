/// Model for LED status
class LEDStatus {
  final String state;
  final String mode;
  final int brightness;

  LEDStatus({
    required this.state,
    required this.mode,
    required this.brightness,
  });

  /// Create LEDStatus from JSON response
  factory LEDStatus.fromJson(Map<String, dynamic> json) {
    return LEDStatus(
      state: json['state'] as String? ?? 'off',
      mode: json['mode'] as String? ?? 'manual',
      brightness: json['brightness'] as int? ?? 100,  // ✅ FIXED: Handle null with default
    );
  }

  /// Convert to JSON
  Map<String, dynamic> toJson() {
    return {
      'state': state,
      'mode': mode,
      'brightness': brightness,
    };
  }

  /// Check if LED is on
  bool get isOn => state == 'on';

  /// Check if in automatic mode
  bool get isAutomatic => mode == 'automatic';

  /// Check if in manual mode
  bool get isManual => mode == 'manual';

  @override
  String toString() {
    return 'LEDStatus(state: $state, mode: $mode, brightness: $brightness)';
  }
}