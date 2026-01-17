import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/sensor_reading.dart';
import 'package:flutter/foundation.dart';

/// Service for Firebase Firestore operations
class FirebaseService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // Collection references
  CollectionReference get _sensorReadings =>
      _firestore.collection('sensor_readings');

  CollectionReference get _statistics =>
      _firestore.collection('statistics');

  /// Save sensor reading
  Future<void> saveSensorReading(SensorReading reading) async {
    try {
      await _sensorReadings.add(reading.toFirestore());
      if (kDebugMode) {
        print('Saved ${reading.sensorType} reading: ${reading.value}');
      }
    } catch (e) {
      if (kDebugMode) {
        print('Error saving sensor reading: $e');
      }
      rethrow;
    }
  }

  /// Save multiple sensor readings (batch)
  Future<void> saveSensorReadings(List<SensorReading> readings) async {
    try {
      final batch = _firestore.batch();

      for (var reading in readings) {
        final docRef = _sensorReadings.doc();
        batch.set(docRef, reading.toFirestore());
      }

      await batch.commit();
      if (kDebugMode) {
        print('Saved ${readings.length} sensor readings');
      }
    } catch (e) {
      if (kDebugMode) {
        print('Error saving batch readings: $e');
      }
      rethrow;
    }
  }

  /// Get sensor readings for a specific sensor type
  Stream<List<SensorReading>> getSensorReadingsStream({
    required String sensorType,
    int limit = 100,
  }) {
    return _sensorReadings
        .where('sensorType', isEqualTo: sensorType)
        .orderBy('timestamp', descending: true)
        .limit(limit)
        .snapshots()
        .map((snapshot) => snapshot.docs
        .map((doc) => SensorReading.fromFirestore(doc))
        .toList());
  }

  /// Get recent sensor readings
  Future<List<SensorReading>> getRecentReadings({
    String? sensorType,
    int hours = 24,
    int limit = 1000,
  }) async {
    try {
      final cutoff = DateTime.now().subtract(Duration(hours: hours));

      Query query = _sensorReadings
          .where('timestamp', isGreaterThan: Timestamp.fromDate(cutoff))
          .orderBy('timestamp', descending: true)
          .limit(limit);

      if (sensorType != null) {
        query = query.where('sensorType', isEqualTo: sensorType);
      }

      final snapshot = await query.get();

      return snapshot.docs
          .map((doc) => SensorReading.fromFirestore(doc))
          .toList();
    } catch (e) {
      if (kDebugMode) {
        print('Error getting recent readings: $e');
      }
      return [];
    }
  }

  /// Calculate and save statistics
  Future<void> saveStatistics({
    required String sensorType,
    required double average,
    required double min,
    required double max,
    required int count,
    required DateTime period,
  }) async {
    try {
      await _statistics.add({
        'sensorType': sensorType,
        'average': average,
        'min': min,
        'max': max,
        'count': count,
        'period': Timestamp.fromDate(period),
        'createdAt': FieldValue.serverTimestamp(),
      });
    } catch (e) {
      if (kDebugMode) {
        print('Error saving statistics: $e');
      }
    }
  }

  /// Delete old readings (cleanup)
  Future<void> deleteOldReadings({int daysToKeep = 30}) async {
    try {
      final cutoff = DateTime.now().subtract(Duration(days: daysToKeep));
      final snapshot = await _sensorReadings
          .where('timestamp', isLessThan: Timestamp.fromDate(cutoff))
          .get();

      final batch = _firestore.batch();
      for (var doc in snapshot.docs) {
        batch.delete(doc.reference);
      }

      await batch.commit();
      if (kDebugMode) {
        print('Deleted ${snapshot.docs.length} old readings');
      }
    } catch (e) {
      if (kDebugMode) {
        print('Error deleting old readings: $e');
      }
    }
  }
}