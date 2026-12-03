import 'package:meta/meta.dart';

import '../../../../features/trip_history/presentation/screens/trip_history_screen.dart';
import '../../../enums/notification_navigation_readiness.dart';
import '../model/push_notification_model.dart';

/// Where tapping a notification takes the user. Decided by
/// [resolveNotificationRoute]; opened by `NotificationNavigator`.
/// New destinations are new subclasses (plus a case in the resolver).
@immutable
sealed class NotificationRoute {
  const NotificationRoute();

  /// The app location this route opens; null = stay where the user is.
  String? get location;
}

/// Not sure where it belongs (no booking, unknown type): stay put.
final class NoNavigation extends NotificationRoute {
  const NoNavigation();

  @override
  String? get location => null;
}

/// A ride's push: the Trip history tab.
// TODO(notifications): open Trip details for [bookingId] once a booking can
// be loaded by id (the screen needs the whole trip today).
final class TripRoute extends NotificationRoute {
  const TripRoute(this.bookingId);

  final String bookingId;

  @override
  String get location => TripHistoryScreen.routeName;
}

/// =============================================================
/// 🧭 Decide Where A Push Goes
/// =============================================================
/// Only from the push's own fields, never guessed: a push without a
/// `bookingId` stays put ([NoNavigation]).
NotificationRoute resolveNotificationRoute(PushNotificationModel push) {
  final bookingId = push.bookingId;
  if (bookingId != null) return TripRoute(bookingId);
  return const NoNavigation();
}

/// =============================================================
/// 🚦 Can It Open Now?
/// =============================================================
/// • No router yet / splash screen → [NotificationNavigationReadiness.wait].
/// • Signed out → [NotificationNavigationReadiness.drop]: after signing in
///   the user expects Home, not an old push's screen.
/// • Otherwise → [NotificationNavigationReadiness.ready].
NotificationNavigationReadiness notificationReadiness({
  required String? currentLocation,
  required String splashLocation,
  required bool signedIn,
}) {
  if (currentLocation == null || currentLocation == splashLocation) {
    return NotificationNavigationReadiness.wait;
  }
  if (!signedIn) return NotificationNavigationReadiness.drop;
  return NotificationNavigationReadiness.ready;
}
