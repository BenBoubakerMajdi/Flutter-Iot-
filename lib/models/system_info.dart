/// Model for system information
class SystemInfo {
  final String device;
  final String version;
  final int uptime;
  final WiFiInfo wifi;

  SystemInfo({
    required this.device,
    required this.version,
    required this.uptime,
    required this.wifi,
  });

  /// Create SystemInfo from JSON response
  factory SystemInfo.fromJson(Map<String, dynamic> json) {
    return SystemInfo(
      device: json['device'] as String,
      version: json['version'] as String,
      uptime: json['uptime'] as int,
      wifi: WiFiInfo.fromJson(json['wifi'] as Map<String, dynamic>),
    );
  }

  /// Get uptime as formatted string
  String get uptimeFormatted {
    final hours = uptime ~/ 3600;
    final minutes = (uptime % 3600) ~/ 60;
    final seconds = uptime % 60;
    return '${hours}h ${minutes}m ${seconds}s';
  }
}

/// Model for WiFi information
class WiFiInfo {
  final String ssid;
  final String ip;
  final int rssi;

  WiFiInfo({
    required this.ssid,
    required this.ip,
    required this.rssi,
  });

  /// Create WiFiInfo from JSON
  factory WiFiInfo.fromJson(Map<String, dynamic> json) {
    return WiFiInfo(
      ssid: json['ssid'] as String,
      ip: json['ip'] as String,
      rssi: json['rssi'] as int,
    );
  }

  /// Get signal strength description
  String get signalStrength {
    if (rssi >= -50) return 'Excellent';
    if (rssi >= -60) return 'Good';
    if (rssi >= -70) return 'Fair';
    return 'Weak';
  }
}