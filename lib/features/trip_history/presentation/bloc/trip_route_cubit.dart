import 'package:hydrated_bloc/hydrated_bloc.dart';

import '../../../../core/constants/constants.dart';
import '../../../../core/enums/enums.dart';
import '../../../../core/services/location_service/geo_point.dart';
import '../../../../core/services/logger_service/logger_service.dart';
import '../../../../core/services/maps_service/maps_service.dart';
import '../../domain/entities/trip_entity.dart';
import 'trip_route_state.dart';

/// A trip's driving routes, cached per trip ([id]) and fetched once per
/// leg: pickup → drop-off ([load]: trip details, cancel ride) and, on
/// Active Ride ([track]), the driver's way to the pickup. As the car moves
/// the travelled part is cut off locally; the route API is called again
/// only for a new leg or end, or when the car stays off the route
/// (cooldown and a cap per leg, [TrackingConstants]).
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

  /// Legs being fetched (one request per leg at a time).
  final Set<RouteLeg> _fetching = {};

  /// Reroutes per leg since its route was first fetched.
  final Map<RouteLeg, int> _reroutes = {};
  DateTime? _reroutedAt;

  /// The routes last written to the cache: progress alone is not stored,
  /// so a moving car doesn't rewrite the route every fix.
  (List<GeoPoint>?, List<GeoPoint>?) _saved = (null, null);

  @override
  String get id => tripId;

  /// Fetches pickup → drop-off unless it is cached for that drop-off; a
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
    final route = state.of(leg);
    if (route == null || route.to != to) {
      final from = leg.startsAtDriver ? driverAt : trip.pickupPoint;
      return _fetch(leg, from, to);
    }
    if (driverAt == null) return;
    final next = route.advance(driverAt);
    if (!identical(next, route)) emit(state.withLeg(leg, next));
    if (next.needsReroute && _mayReroute(leg)) {
      _reroutes[leg] = (_reroutes[leg] ?? 0) + 1;
      _reroutedAt = _now();
      AppLogger.info('Off route: rerouting ${leg.name}', tag: _tag);
      await _fetch(leg, driverAt, to, reroute: true);
    }
  }

  bool _mayReroute(RouteLeg leg) {
    final last = _reroutedAt;
    return (_reroutes[leg] ?? 0) < TrackingConstants.maxReroutesPerLeg &&
        (last == null ||
            _now().difference(last) >= TrackingConstants.rerouteCooldown);
  }

  /// Fetches [leg] from [from] to [to] unless it is cached for [to] (or
  /// [reroute]). A new end drops the old line first.
  Future<void> _fetch(
    RouteLeg leg,
    GeoPoint? from,
    GeoPoint? to, {
    bool reroute = false,
  }) async {
    if (from == null || to == null || _fetching.contains(leg)) return;
    final cached = state.of(leg);
    if (!reroute && cached != null && cached.to == to) return;
    if (!reroute) {
      _reroutes.remove(leg);
      if (cached != null) emit(state.withLeg(leg, null));
    }
    _fetching.add(leg);
    try {
      final points = (await _maps.route(from, to)).points;
      if (isClosed || points.isEmpty) return;
      // Only a route from the pickup has a fixed start.
      final start = reroute || leg.startsAtDriver ? null : from;
      emit(
        state.withLeg(leg, RouteProgress.start(points, to: to, from: start)),
      );
    } on Object catch (e, s) {
      AppLogger.warning('Route failed', tag: _tag, error: e, stackTrace: s);
    } finally {
      _fetching.remove(leg);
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
