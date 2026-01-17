/// Model for sensor physical position on breadboard
class SensorPosition {
  final String id;
  final String name;
  final String type;
  final String gpioPin;
  final double x; // Position X on canvas (0-1)
  final double y; // Position Y on canvas (0-1)
  final bool isActive;
  final double? currentValue;
  final String? unit;

  SensorPosition({
    required this.id,
    required this.name,
    required this.type,
    required this.gpioPin,
    required this.x,
    required this.y,
    this.isActive = true,
    this.currentValue,
    this.unit,
  });

  SensorPosition copyWith({
    bool? isActive,
    double? currentValue,
  }) {
    return SensorPosition(
      id: id,
      name: name,
      type: type,
      gpioPin: gpioPin,
      x: x,
      y: y,
      isActive: isActive ?? this.isActive,
      currentValue: currentValue ?? this.currentValue,
      unit: unit,
    );
  }
}