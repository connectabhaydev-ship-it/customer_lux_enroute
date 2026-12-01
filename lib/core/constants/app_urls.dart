import '../../config/env/environment_config.dart';

// Base URL (from env) and every API endpoint path as `static const`.
abstract final class AppUrls {
  static String get baseUrl => EnvironmentConfig.instance.apiBaseUrl;
}
