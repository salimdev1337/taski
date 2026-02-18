import 'package:flutter/foundation.dart';

class AppConstants {
  AppConstants._();

  // API
  // 10.0.2.2 = Android emulator alias for host localhost
  // On web (Chrome), we talk directly to localhost
  static String get baseUrl =>
      kIsWeb ? 'http://localhost:8000' : 'http://10.0.2.2:8000';
  static const String apiVersion = '/api/v1';
  static String get fullBaseUrl => '$baseUrl$apiVersion';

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
