import 'package:equatable/equatable.dart';
import 'package:flutter/foundation.dart';

import '../../../../core/enums/enums.dart';
import '../../../../core/services/location_service/geo_point.dart';
import '../../../../core/services/maps_service/maps_service.dart';

/// A trip's routes, each fetched once: the driver's way to the pickup and
/// pickup → drop-off, with how far the car has come on each.
@immutable
class TripRouteState extends Equatable {
  const TripRouteState({this.toPickup, this.toDropOff, this.leg});

  final RouteProgress? toPickup;
  final RouteProgress? toDropOff;

  /// The leg Active Ride shows; null: none (trip details, hourly after
  /// the pickup).
  final RouteLeg? leg;

  RouteProgress? of(RouteLeg leg) => switch (leg) {
    RouteLeg.toPickup => toPickup,
    RouteLeg.toDropOff => toDropOff,
  };

  /// The whole pickup → drop-off line (trip details, cancel ride).
  List<GeoPoint> get fullRoute => toDropOff?.points ?? const [];

  /// A past trip's line: the route cached for these ends, else a straight
  /// one between the pins (none with only one end known). A rerouted route
  /// starts where the car was, so it is joined to the pickup.
  List<GeoPoint> pastRoute(GeoPoint? pickup, GeoPoint? dropOff) {
    if (pickup == null || dropOff == null) return const [];
    final route = toDropOff;
    if (route == null || route.points.isEmpty || route.to != dropOff) {
      return [pickup, dropOff];
    }
    return switch (route.from) {
      null => [pickup, ...route.points],
      final from when from == pickup => route.points,
      _ => [pickup, dropOff],
    };
  }

  /// What is still ahead on the shown leg (Active Ride).
  List<GeoPoint> get remaining => switch (leg) {
    final leg? => of(leg)?.remaining ?? const [],
    null => const [],
  };

  /// Active Ride's line, as its two stored parts: what is left of the
  /// shown leg and, while the driver comes to the pickup, the ride after
  /// it (pickup → drop-off). Joined by the map ([joined]).
  (List<GeoPoint>, List<GeoPoint>) get ahead =>
      (remaining, leg == RouteLeg.toPickup ? fullRoute : const []);

  /// [ahead] as one line: driver → pickup → drop-off before the pickup.
  static List<GeoPoint> joined((List<GeoPoint>, List<GeoPoint>) ahead) =>
      ahead.$2.isEmpty ? ahead.$1 : [...ahead.$1, ...ahead.$2];

  /// [progress] as [leg]'s route.
  TripRouteState withLeg(RouteLeg leg, RouteProgress? progress) =>
      TripRouteState(
        toPickup: leg == RouteLeg.toPickup ? progress : toPickup,
        toDropOff: leg == RouteLeg.toDropOff ? progress : toDropOff,
        leg: this.leg,
      );

  /// Shows [leg] (null: none).
  TripRouteState showing(RouteLeg? leg) =>
      TripRouteState(toPickup: toPickup, toDropOff: toDropOff, leg: leg);

  @override
  List<Object?> get props => [toPickup, toDropOff, leg];
}
