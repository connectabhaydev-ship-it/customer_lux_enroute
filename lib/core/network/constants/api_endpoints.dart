import 'package:meta/meta.dart';

/// Every API endpoint path, relative to the base URL, as `static const`.
///
/// The base URL is environment config, not an endpoint: it comes from
/// `EnvironmentConfig.instance.apiBaseUrl` and is set on Dio in `DioApiService`.
///
/// Group by feature; use `{param}` placeholders or small builders for path params:
/// ```dart
/// // ── Auth ──
/// static const String login = '/auth/login';
/// // ── Booking ──
/// static String bookingById(String id) => '/bookings/$id';
/// ```
@immutable
abstract final class ApiEndpoints {
  const ApiEndpoints._();

  // ── Auth ──
  static const String login = '/api/auth/login';
  static const String logout = '/api/auth/logout';
  static const String resetPassword = '/api/auth/password/reset/mobile';

  // ── OTP ──
  static const String otpCreate = '/api/otp/create';
  static const String otpVerify = '/api/otp/verify';

  // ── Users ──
  static const String register = '/api/users';
  static const String checkUserAvailability = '/api/users/verify';
  static const String userProfile = '/api/users/profile';

  // ── Auth (placeholder until integrated — docs/plans/auth_plan.md) ──
  static const String refreshToken = '/auth/refresh';
}
