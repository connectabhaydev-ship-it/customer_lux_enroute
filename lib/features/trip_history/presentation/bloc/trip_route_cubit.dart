import 'package:hydrated_bloc/hydrated_bloc.dart';

import '../../../../core/constants/constants.dart';
import '../../../../core/enums/enums.dart';
import '../../../../core/network/network.dart';
import '../../../../core/services/location_service/geo_point.dart';
import '../../../../core/services/logger_service/logger_service.dart';
import '../../../../core/services/maps_service/maps_service.dart';
import '../../domain/entities/trip_entity.dart';
import 'trip_route_state.dart';

/// The ends a leg is fetched for; `from` only when it is fixed (the pickup),
/// else the leg starts at [driverId]'s position.
typedef _Ends = ({GeoPoint? from, String? driverId, GeoPoint to});

/// A trip's driving routes, cached per trip ([id]) and fetched once per
/// leg: pickup → drop-off ([load]: trip details, cancel ride) and, on
/// Active Ride ([track]), the driver's way to the pickup. As the car moves
/// the travelled part is cut off locally; the way to the pickup goes as a
/// whole once the driver reaches it, by any road. A drawn route is never fetched
/// again, also when the car leaves it (each call is billed); only a new leg,
/// a changed pickup / drop-off or another driver on the way to the pickup
/// calls the route API. A failed call is
/// retried [TrackingConstants.maxRouteRetries] times at most,
/// [TrackingConstants.routeRetryDelay] apart.
class TripRouteCubit extends HydratedCubit<TripRouteState> {
  TripRouteCubit({
    required this.tripId,
    required BaseMapsService mapsService,
    DateTime Function()? clock,
  }) : _maps = mapsService,
       _now = clock ?? DateTime.now,
       super(const TripRouteState());

  final String tripId;
  final BaseMapsService _maps;
  final DateTime Function() _now;

  static const _tag = 'TripRoute';

  /// The ends each leg is being fetched for (one request per leg and ends).
  final Map<RouteLeg, _Ends> _fetching = {};

  /// Failed calls in a row per leg, for its ends, and when the last failed.
  final Map<RouteLeg, ({_Ends ends, int count, DateTime at})> _failures = {};

  /// The routes last written to the cache: progress alone is not stored,
  /// so a moving car doesn't rewrite the route every fix.
  (List<GeoPoint>?, List<GeoPoint>?) _saved = (null, null);

  @override
  String get id => tripId;

  /// Fetches pickup → drop-off unless it is cached for those ends; a
  /// failure keeps the pins only.
  Future<void> load(GeoPoint? pickup, GeoPoint? dropOff) =>
      _fetch(RouteLeg.toDropOff, pickup, dropOff);

  /// Active Ride, on each trip change and each accepted driver fix
  /// ([driverAt]): picks the leg for the trip's status, fetches its route
  /// if it isn't cached, and cuts off what the car has travelled. Before
  /// the pickup the ride itself (pickup → drop-off) is fetched too, so the
  /// map shows the whole trip ([TripRouteState.ahead]).
  Future<void> track(TripEntity trip, GeoPoint? driverAt) async {
    final leg = trip.status.routeLeg(hourly: trip.isHourly);
    if (leg != state.leg) emit(state.showing(leg));
    if (leg == null) return;
    await Future.wait([
      _trackLeg(leg, trip, driverAt),
      if (leg.startsAtDriver) load(trip.pickupPoint, trip.dropOffPoint),
    ]);
  }

  Future<void> _trackLeg(
    RouteLeg leg,
    TripEntity trip,
    GeoPoint? driverAt,
  ) async {
    final to = leg.startsAtDriver ? trip.pickupPoint : trip.dropOffPoint;
    final from = leg.startsAtDriver ? null : trip.pickupPoint;
    if (to == null) return;
    final route = state.of(leg);
    final driverId = leg.startsAtDriver ? trip.driver?.id : null;
    if (route == null ||
        !route.fetchedFor(to, from: from, driverId: driverId)) {
      return _fetch(leg, from ?? driverAt, to, driverId: driverId);
    }
    if (driverAt == null) return;
    final next = route.advance(driverAt, clearAtEnd: leg.startsAtDriver);
    if (!identical(next, route)) emit(state.withLeg(leg, next));
  }

  /// [leg] may be fetched for [ends]: no failed call yet, or a retry is left
  /// and due. New ends start a new count.
  bool _mayFetch(RouteLeg leg, _Ends ends) {
    final failed = _failures[leg];
    if (failed == null) return true;
    if (failed.ends != ends) {
      _failures.remove(leg);
      return true;
    }
    return failed.count <= TrackingConstants.maxRouteRetries &&
        _now().difference(failed.at) >= TrackingConstants.routeRetryDelay;
  }

  void _countFailure(RouteLeg leg, _Ends ends) => _failures[leg] = (
    ends: ends,
    count: (_failures[leg]?.count ?? 0) + 1,
    at: _now(),
  );

  /// Fetches [leg] from [from] to [to] unless it is cached or being fetched
  /// for those ends. New ends drop the old line first, and an answer for
  /// the old ones is ignored. Without [from] (a new driver's position isn't
  /// known yet) only that happens.
  Future<void> _fetch(
    RouteLeg leg,
    GeoPoint? from,
    GeoPoint? to, {
    String? driverId,
  }) async {
    if (to == null) return;
    final _Ends ends = (
      from: leg.startsAtDriver ? null : from,
      driverId: driverId,
      to: to,
    );
    if (_fetching[leg] == ends) return;
    final cached = state.of(leg);
    if (cached != null) {
      if (cached.fetchedFor(to, from: ends.from, driverId: driverId)) return;
      emit(state.withLeg(leg, null));
    }
    _fetching.remove(leg);
    if (from == null || !_mayFetch(leg, ends)) return;
    _fetching[leg] = ends;
    try {
      final points = (await _maps.route(from, to)).points;
      if (isClosed || _fetching[leg] != ends) return;
      if (points.isEmpty) {
        AppLogger.warning('No route for ${leg.name}', tag: _tag);
        _countFailure(leg, ends);
        return;
      }
      _failures.remove(leg);
      emit(
        state.withLeg(
          leg,
          RouteProgress.start(
            points,
            to: to,
            from: ends.from,
            driverId: driverId,
          ),
        ),
      );
    } on NoConnectionException {
      // Never reached the API: the next fix tries again.
      AppLogger.debug('No connection: route not fetched', tag: _tag);
    } on Object catch (e, s) {
      AppLogger.warning('Route failed', tag: _tag, error: e, stackTrace: s);
      if (_fetching[leg] == ends) _countFailure(leg, ends);
    } finally {
      if (_fetching[leg] == ends) _fetching.remove(leg);
    }
  }

  @override
  TripRouteState? fromJson(Map<String, dynamic> json) {
    final restored = TripRouteState(
      toPickup: RouteProgress.fromJson(json['toPickup']),
      toDropOff: RouteProgress.fromJson(json['toDropOff']),
    );
    _saved = (restored.toPickup?.points, restored.toDropOff?.points);
    return restored;
  }

  /// Written only when a route changes (null skips the write).
  @override
  Map<String, dynamic>? toJson(TripRouteState state) {
    final routes = (state.toPickup?.points, state.toDropOff?.points);
    if (identical(routes.$1, _saved.$1) && identical(routes.$2, _saved.$2)) {
      return null;
    }
    _saved = routes;
    return {
      'toPickup': state.toPickup?.toJson(),
      'toDropOff': state.toDropOff?.toJson(),
    };
  }
}
