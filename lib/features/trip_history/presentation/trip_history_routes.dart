import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';

import '../../../core/services/navigation_service/router.dart';
import '../../../injection_container.dart';
import '../../rating/presentation/screens/rate_driver_screen.dart';
import '../domain/entities/trip_entity.dart';
import 'screens/active_ride_screen.dart';
import 'screens/cancel_trip_screen.dart';
import 'screens/ride_support_screen.dart';
import 'screens/trip_details_screen.dart';
import 'screens/trip_history_screen.dart';
import 'screens/trip_receipt_screen.dart';
import 'widgets/trip_scope.dart';

/// Trip History sub-screens, nested under the Trip History tab. They open on
/// the root navigator so they cover the bottom nav. The trip is passed as
/// `extra`; a notification opens details / receipt / cancelled with only
/// `?tripId=` ([location]), and [TripScope] loads it.
@immutable
abstract final class TripHistoryRoutes {
  const TripHistoryRoutes._();

  static final List<RouteBase> routes = [
    appRoute(
      path: ActiveRideScreen.path,
      parentNavigatorKey: navigationService.navigatorStateKey,
      redirect: _requireTripOrId,
      builder: (_, state) =>
          _scope(state, (trip) => ActiveRideScreen(trip: trip)),
    ),
    appRoute(
      path: RateDriverScreen.path,
      parentNavigatorKey: navigationService.navigatorStateKey,
      redirect: _requireTrip,
      builder: (_, state) => RateDriverScreen(trip: _trip(state)),
    ),
    appRoute(
      path: CancelTripScreen.cancelledPath,
      parentNavigatorKey: navigationService.navigatorStateKey,
      redirect: _requireTripOrId,
      builder: (_, state) =>
          _scope(state, (trip) => CancelTripScreen(trip: trip)),
    ),
    appRoute(
      path: TripDetailsScreen.path,
      parentNavigatorKey: navigationService.navigatorStateKey,
      redirect: _requireTripOrId,
      builder: (_, state) =>
          _scope(state, (trip) => TripDetailsScreen(trip: trip)),
      routes: [
        appRoute(
          path: TripReceiptScreen.path,
          parentNavigatorKey: navigationService.navigatorStateKey,
          redirect: _requireTripOrId,
          builder: (_, state) =>
              _scope(state, (trip) => TripReceiptScreen(trip: trip)),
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
  static final GoRouterRedirect _requireTrip = requireExtra<TripEntity>(
    TripHistoryScreen.routeName,
  );

  static TripEntity _trip(GoRouterState state) => state.extra! as TripEntity;

  /// Query parameter carrying the trip (booking) id.
  static const String tripIdParam = 'tripId';

  /// [routeName] (Trip details, its receipt, or the cancelled ride) for a
  /// trip known only by id.
  static String location(String routeName, String tripId) =>
      Uri(path: routeName, queryParameters: {tripIdParam: tripId}).toString();

  static String? _tripId(GoRouterState state) {
    final extra = state.extra;
    if (extra is TripEntity) return extra.id;
    final id = state.uri.queryParameters[tripIdParam];
    return id == null || id.isEmpty ? null : id;
  }

  /// Like [_requireTrip], but a `?tripId=` is enough.
  static String? _requireTripOrId(BuildContext _, GoRouterState state) =>
      state.uri.path != state.matchedLocation || _tripId(state) != null
      ? null
      : TripHistoryScreen.routeName;

  /// The screen for the route's trip, kept live ([TripScope]).
  static Widget _scope(
    GoRouterState state,
    Widget Function(TripEntity trip) screen,
  ) {
    final extra = state.extra;
    return TripScope(
      tripId: _tripId(state)!,
      trip: extra is TripEntity ? extra : null,
      builder: (_, trip) => screen(trip),
    );
  }
}
