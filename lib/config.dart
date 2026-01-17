class AppConfig {
  static const String esp32BaseUrl = 'http://10.69.135.207';

  // API endpoints
  static const String apiInfo = '/api/info';
  static const String apiSensors = '/api/sensors';
  static const String apiTemperature = '/api/sensors/temperature';
  static const String apiLight = '/api/sensors/light';
  static const String apiLed = '/api/led';
  static const String apiThreshold = '/api/threshold';
  static const String apiStatus = '/api/status';

  // Timeouts
  static const Duration requestTimeout = Duration(seconds: 10);

  // Refresh intervals
  static const Duration autoRefreshInterval = Duration(seconds: 5);
}