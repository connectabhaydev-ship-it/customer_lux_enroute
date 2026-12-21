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
  // App version (public)
  /// `GET ?v=<version>&appType=<AppVersionPlatform>`: force / optional update.
  static const String versionCheck = '/api/version/check';

  // Static pages (public)
  /// `GET ?status=<StaticPage.apiValue>` → `data[]` with the page's `url`.
  static const String staticPages = '/api/webview';

  static const String login = '/api/auth/login';
  static const String socialLogin = '/api/auth/social/login';
  static const String logout = '/api/auth/logout';
  static const String resetPassword = '/api/auth/password/reset/mobile';
  static const String changePassword = '/api/auth/password/change';
  static const String deleteMyAccount = '/api/users/delete/my/account';

  // ── OTP ──
  static const String otpCreate = '/api/otp/create';
  static const String otpVerify = '/api/otp/verify';

  // ── Users ──
  static const String register = '/api/users';
  static const String checkUserAvailability = '/api/users/verify';
  static const String userProfile = '/api/users/profile';

  /// `PUT`: same path as [register].
  static const String updateProfile = register;

  // ── Cards ──
  /// `GET` lists the rider's cards, `POST` adds one.
  static const String cards = '/api/card';
  static const String setDefaultCard = '/api/card/default';
  static String cardById(String id) => '$cards/$id';

  // ── Settings ──
  /// `GET` (token optional): hourly booking hours and included miles.
  static const String hourlySettings = '/api/settings/hourly';

  // ── Vehicles ──
  /// `POST`: vehicles with the estimated amount for the trip in the body.
  static const String vehicleSummary = '/api/vehicle/summary';

  // ── Bookings ──
  /// `POST` creates a booking; `GET` lists the rider's bookings (`time`).
  static const String bookings = '/api/booking';

  /// `POST`: estimated amount for a trip on one vehicle (create-booking body).
  static const String estimateFare = '/api/booking/calculate/estimated/amount';

  /// Earliest / latest pickup time (public).
  static const String bookingTimeRange = '/api/booking/valid/time/range';

  /// `GET` previews the cancellation charges, `POST` cancels.
  static const String cancelBooking = '/api/booking/cancel';

  // ── Ratings ──
  /// `POST` (user): rates the driver of a completed ride (+ tip), or skips.
  static const String rateDriver = '/api/rating/user';

  /// `POST` (user): charges a failed driver tip again.
  static const String retryTip = '/api/rating/user/tip';

  /// `GET`: feedback questions shown as chips on Rate Driver.
  static const String ratingQuestions = '/api/rating/questions';

  // ── Chat (history; live messages go over MQTT) ──
  /// `GET ?userId=|driverId=<other person>&offset=&limit=` → `data.{
  /// chatList, currentUser, totalCount }`. Marks received messages read.
  static const String chatIndividual = '/api/chat/individual';

  /// `GET ?offset=&limit=&text=` → `data.chatSummaryList[]`: one row per
  /// conversation (last message, `unReadCount`, `chatUserDetails`).
  static const String chatSummary = '/api/chat/summary';

  /// `GET` → `data.unreadChats`: conversations with unread messages.
  static const String chatUnreadCount = '/api/chat/unreadCount';

  /// `DELETE`: hides the conversation for the caller only.
  static String chatConversation(String conversationId) =>
      '/api/chat/$conversationId';

  // ── File upload (public) ──
  static const String imageUpload = '/api/s3upload/image-upload';

  /// Answers once the file is on S3, so the URL works at once (chat images
  /// the other phone loads right away).
  static const String imageUploadSync = '/api/s3upload/image-upload-sync';

  /// Endpoints called without a session. A `401` from one of them is a
  /// real answer (e.g. wrong password), so its server message is shown;
  /// a `401` from any other endpoint means the session is gone.
  static const Set<String> public = {
    login,
    socialLogin,
    resetPassword,
    otpCreate,
    otpVerify,
    register,
    checkUserAvailability,
    imageUpload,
    imageUploadSync,
    bookingTimeRange,
  };

  // ── Auth (placeholder until integrated — docs/plans/auth_plan.md) ──
  static const String refreshToken = '/auth/refresh';
}
