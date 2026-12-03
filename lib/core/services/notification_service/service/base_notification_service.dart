/// Push notifications contract. The implementation is
/// `FcmNotificationService` (Firebase Cloud Messaging).
abstract class BaseNotificationService {
  /// Sets up channels and listeners and handles the notification that
  /// launched the app. Asks for no permission. Safe to call more than once.
  /// Never throws: without Firebase, push notifications stay off.
  Future<void> init();

  /// Shows the system permission dialog the first time (Android 13+, iOS);
  /// later calls return the saved answer. Call it where notifications are
  /// needed (dashboard), not at startup. Never throws.
  Future<void> requestPermission();

  /// This device's push token, sent to the API as `deviceToken`. Null when
  /// push notifications are unavailable (no Firebase config, no network).
  Future<String?> deviceToken();
}
