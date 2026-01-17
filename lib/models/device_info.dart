import 'package:cloud_firestore/cloud_firestore.dart';

/// Model for ESP32 device information
class DeviceInfo {
  final String id;
  final String name;
  final String ipAddress;
  final String location;
  final DateTime lastSeen;
  final bool isOnline;
  final Map<String, dynamic>? metadata;

  DeviceInfo({
    required this.id,
    required this.name,
    required this.ipAddress,
    required this.location,
    required this.lastSeen,
    required this.isOnline,
    this.metadata,
  });

  /// Create from Firestore document
  factory DeviceInfo.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return DeviceInfo(
      id: doc.id,
      name: data['name'] ?? 'ESP32 Device',
      ipAddress: data['ipAddress'] ?? '',
      location: data['location'] ?? 'Unknown',
      lastSeen: (data['lastSeen'] as Timestamp).toDate(),
      isOnline: data['isOnline'] ?? false,
      metadata: data['metadata'] as Map<String, dynamic>?,
    );
  }

  /// Convert to Firestore document
  Map<String, dynamic> toFirestore() {
    return {
      'name': name,
      'ipAddress': ipAddress,
      'location': location,
      'lastSeen': Timestamp.fromDate(lastSeen),
      'isOnline': isOnline,
      'metadata': metadata,
    };
  }
}