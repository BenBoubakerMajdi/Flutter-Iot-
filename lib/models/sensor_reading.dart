import 'package:cloud_firestore/cloud_firestore.dart';

/// Model for sensor reading stored in Firestore
class SensorReading {
  final String id;
  final String sensorType;  // 'temperature' or 'light'
  final double value;
  final String unit;
  final DateTime timestamp;
  final String? location;

  SensorReading({
    required this.id,
    required this.sensorType,
    required this.value,
    required this.unit,
    required this.timestamp,
    this.location,
  });

  /// Create from Firestore document
  factory SensorReading.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return SensorReading(
      id: doc.id,
      sensorType: data['sensorType'] ?? '',
      value: (data['value'] as num).toDouble(),
      unit: data['unit'] ?? '',
      timestamp: (data['timestamp'] as Timestamp).toDate(),
      location: data['location'],
    );
  }

  /// Convert to Firestore document
  Map<String, dynamic> toFirestore() {
    return {
      'sensorType': sensorType,
      'value': value,
      'unit': unit,
      'timestamp': Timestamp.fromDate(timestamp),
      'location': location,
    };
  }

  /// Create from current sensor data
  factory SensorReading.fromSensorData({
    required String sensorType,
    required double value,
    required String unit,
    String? location,
  }) {
    return SensorReading(
      id: '',
      sensorType: sensorType,
      value: value,
      unit: unit,
      timestamp: DateTime.now(),
      location: location,
    );
  }
}