/// The `type` of a push (FCM `data.type`). Only the values the backend has
/// actually sent are listed; anything else is [other].
enum PushNotificationType {
  /// The driver reached the pickup point (`driverArrived`).
  driverArrived,

  /// A type the app doesn't know yet, or none.
  other;

  /// Parses `driverArrived` / `driver_arrived` (any case); unknown → [other].
  static PushNotificationType fromName(String? value) {
    final key = (value ?? '').toLowerCase().replaceAll('_', '');
    return switch (key) {
      'driverarrived' => driverArrived,
      _ => other,
    };
  }
}
