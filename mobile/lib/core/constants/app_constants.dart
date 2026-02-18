class AppConstants {
  AppConstants._();

  // API
  static const String baseUrl = 'http://10.0.2.2:8000'; // Android emulator localhost
  static const String apiVersion = '/api/v1';
  static const String fullBaseUrl = '$baseUrl$apiVersion';

  // Secure storage keys
  static const String accessTokenKey = 'access_token';
  static const String refreshTokenKey = 'refresh_token';
  static const String userKey = 'user';

  // Hive boxes
  static const String tasksBox = 'tasks_box';
  static const String settingsBox = 'settings_box';

  // Debounce
  static const Duration searchDebounce = Duration(milliseconds: 300);

  // Pagination
  static const int defaultPageSize = 20;
}
