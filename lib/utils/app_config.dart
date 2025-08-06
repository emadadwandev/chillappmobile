class AppConfig {
  static const String appName = 'Festival App';
  static const String apiBaseUrl = 'http://192.168.1.35:8000/api';
  static const String imageBaseUrl = 'http://192.168.1.35:8000/storage';
  static const Duration apiTimeout = Duration(seconds: 30);
  static const int itemsPerPage = 20;
}
