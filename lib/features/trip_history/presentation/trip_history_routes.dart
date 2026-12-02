import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';

import '../../../core/services/navigation_service/router.dart';
import '../../../injection_container.dart';
import '../domain/entities/trip_entity.dart';
import 'screens/cancel_trip_screen.dart';
import 'screens/ride_support_screen.dart';
import 'screens/trip_details_screen.dart';
import 'screens/trip_history_screen.dart';
import 'screens/trip_receipt_screen.dart';

/// Trip History sub-screens, nested under the Trip History tab. They open on
/// the root navigator so they cover the bottom nav. The trip is passed as
/// `extra` until a trips API exists.
@immutable
abstract final class TripHistoryRoutes {
  const TripHistoryRoutes._();

  static final List<RouteBase> routes = [
    appRoute(
      path: CancelTripScreen.cancelledPath,
      parentNavigatorKey: navigationService.navigatorStateKey,
      redirect: _requireTrip,
      builder: (_, state) => CancelTripScreen(trip: _trip(state)),
    ),
    appRoute(
      path: TripDetailsScreen.path,
      parentNavigatorKey: navigationService.navigatorStateKey,
      redirect: _requireTrip,
      builder: (_, state) => TripDetailsScreen(trip: _trip(state)),
      routes: [
        appRoute(
          path: TripReceiptScreen.path,
          parentNavigatorKey: navigationService.navigatorStateKey,
          redirect: _requireTrip,
          builder: (_, state) => TripReceiptScreen(trip: _trip(state)),
        ),
        appRoute(
          path: CancelTripScreen.path,
          parentNavigatorKey: navigationService.navigatorStateKey,
          redirect: _requireTrip,
          builder: (_, state) => CancelTripScreen(trip: _trip(state)),
        ),
        appRoute(
          path: RideSupportScreen.path,
          parentNavigatorKey: navigationService.navigatorStateKey,
          redirect: _requireTrip,
          builder: (_, state) => RideSupportScreen(trip: _trip(state)),
        ),
      ],
    ),
  ];

  /// Without a trip (e.g. a restored deep link) go back to the list.
  static String? _requireTrip(BuildContext _, GoRouterState state) =>
      state.extra is TripEntity ? null : TripHistoryScreen.routeName;

  static TripEntity _trip(GoRouterState state) => state.extra! as TripEntity;
}
