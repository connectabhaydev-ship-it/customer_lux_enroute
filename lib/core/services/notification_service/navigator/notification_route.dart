import 'package:meta/meta.dart';

import '../../../../features/home/presentation/screens/home_screen.dart';
import '../../../../features/trip_history/presentation/screens/active_ride_screen.dart';
import '../../../../features/trip_history/presentation/screens/cancel_trip_screen.dart';
import '../../../../features/trip_history/presentation/screens/trip_details_screen.dart';
import '../../../../features/trip_history/presentation/screens/trip_receipt_screen.dart';
import '../../../../features/trip_history/presentation/trip_history_routes.dart';
import '../../../constants/route_paths.dart';
import '../../../enums/notification_navigation_readiness.dart';
import '../../../enums/push_notification_type.dart';
import '../model/push_notification_model.dart';

/// Where tapping a notification takes the user. Decided by
/// [resolveNotificationRoute]; opened by `NotificationNavigator`.
/// New destinations are new subclasses (plus a case in the resolver).
@immutable
sealed class NotificationRoute {
  const NotificationRoute();

  /// The app location this route opens.
  String get location;

  /// Pushed over the current screen (back returns there) instead of
  /// replacing the stack.
  bool get push => false;
}

/// A chat message: the conversation with its sender.
final class ChatNotificationRoute extends NotificationRoute {
  const ChatNotificationRoute({required this.peerId, this.name});

  final String peerId;
  final String? name;

  @override
  String get location => RoutePaths.chatLink(peerId, name: name);

  @override
  bool get push => true;
}

/// No screen of its own (yet), or not about a booking: Home.
final class HomeRoute extends NotificationRoute {
  const HomeRoute();

  @override
  String get location => HomeScreen.routeName;
}

/// A screen for one trip ([routeName]), opened by id: the screen loads the
/// trip once ([TripHistoryRoutes.location]).
final class TripRoute extends NotificationRoute {
  const TripRoute(this.bookingId, this.routeName);

  final String bookingId;
  final String routeName;

  @override
  String get location => TripHistoryRoutes.location(routeName, bookingId);
}

/// =============================================================
/// 🧭 Decide Where A Push Goes
/// =============================================================
/// From the push's `type` and `bookingId`, never guessed: a ride push
/// without a `bookingId` opens Home; a chat push opens the chat with its
/// sender.
NotificationRoute resolveNotificationRoute(PushNotificationModel push) {
  final bookingId = push.bookingId;
  final type = push.type;
  if (type == PushNotificationType.newMessage) {
    final senderId = push.senderId;
    return senderId == null
        ? const HomeRoute()
        : ChatNotificationRoute(peerId: senderId, name: push.senderName);
  }
  if (bookingId == null) return const HomeRoute();
  // Driver on the way or ride underway → live tracking; other ride updates
  // (assigned, driver cancelled …) → Trip details.
  if (type.isLiveTracking) {
    return TripRoute(bookingId, ActiveRideScreen.routeName);
  }
  if (type.isRideProgress) {
    return TripRoute(bookingId, TripDetailsScreen.routeName);
  }
  return switch (type) {
    PushNotificationType.rideCompletedPaymentSuccess => TripRoute(
      bookingId,
      TripReceiptScreen.routeName,
    ),
    PushNotificationType.rideCancelledToUser => TripRoute(
      bookingId,
      CancelTripScreen.cancelledRouteName,
    ),
    // TODO(payment): open payment retry for [bookingId] once it exists.
    // TODO(referrals): open Referrals once it exists (referral pushes).
    _ => const HomeRoute(),
  };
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
