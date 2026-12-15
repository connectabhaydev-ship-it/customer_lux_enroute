import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/design_system/design_system.dart';
import '../../../../core/extensions/context_extensions.dart';
import '../../../../core/services/location_service/geo_point.dart';
import '../../../../core/widgets/widgets.dart';
import '../../../../injection_container.dart';
import '../../domain/entities/trip_entity.dart';
import '../bloc/trip_route_cubit.dart';
import '../bloc/trip_route_state.dart';

/// Rounded route map at the top of trip details / cancel screens: the same
/// pins as the booking map (pickup ring and drop-off dot with the route, or
/// the location pin when only one end is known), each with a small label chip.
/// Past trips (completed / cancelled) never fetch: they reuse the driving
/// route cached for the trip's ends when there is one, else a straight line
/// between the pins ([TripRouteState.pastRoute]).
class TripRouteMap extends StatefulWidget {
  const TripRouteMap({required this.trip, super.key});

  final TripEntity trip;

  @override
  State<TripRouteMap> createState() => _TripRouteMapState();
}

class _TripRouteMapState extends State<TripRouteMap> {
  TripRouteCubit? _route;

  /// The pickup and drop-off [_route] was opened for.
  (GeoPoint?, GeoPoint?)? _ends;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _openRoute();
  }

  @override
  void didUpdateWidget(TripRouteMap oldWidget) {
    super.didUpdateWidget(oldWidget);
    _openRoute();
  }

  @override
  void dispose() {
    unawaited(_route?.close());
    super.dispose();
  }

  /// Opens the trip's cached route, again when its pickup or drop-off
  /// changes. While another screen covers this one it waits: Active Ride on
  /// top fetches the new route itself, and it is read from the cache here.
  void _openRoute() {
    final trip = widget.trip;
    final ends = (trip.pickupPoint, trip.dropOffPoint);
    final old = _route;
    if (old != null) {
      if (ends == _ends) return;
      if (!(ModalRoute.isCurrentOf(context) ?? true)) return;
      unawaited(old.close());
    }
    _ends = ends;
    final route = _route = getIt<TripRouteCubit>(param1: trip.id);
    // Past: restores the cached route only, no request.
    if (trip.status.isUpcoming) unawaited(route.load(ends.$1, ends.$2));
  }

  @override
  Widget build(BuildContext context) {
    final trip = widget.trip;
    return AspectRatio(
      aspectRatio: AppSizes.tripMapAspectRatio,
      child: ClipRRect(
        borderRadius: AppRadius.tripCard,
        child: BlocSelector<TripRouteCubit, TripRouteState, List<GeoPoint>>(
          bloc: _route,
          selector: (state) => trip.status.isUpcoming
              ? state.fullRoute
              : state.pastRoute(trip.pickupPoint, trip.dropOffPoint),
          builder: (context, route) =>
              AppMap(markers: tripMarkers(context, trip), route: route),
        ),
      ),
    );
  }
}

/// The trip's pins: pickup ring and drop-off dot, or the location pin when
/// only one end is known, each with its label chip (trip details, cancel
/// ride and Active Ride).
List<AppMapMarker> tripMarkers(BuildContext context, TripEntity trip) {
  final l10n = context.l10n;
  final (pickup, dropOff) = (trip.pickupPoint, trip.dropOffPoint);
  if (pickup == null || dropOff == null) {
    return [
      if (pickup ?? dropOff case final point?)
        AppMapMarker(
          point: point,
          type: pickup != null
              ? AppMapMarkerType.pickup
              : AppMapMarkerType.dropOff,
          label: pickup != null ? l10n.kPickupCaption : l10n.kDropOffCaption,
          detail: pickup != null ? trip.pickupAddress : trip.dropOffAddress,
        ),
    ];
  }
  return [
    AppMapMarker(
      point: pickup,
      type: AppMapMarkerType.pickup,
      label: l10n.kPickupCaption,
      detail: trip.pickupAddress,
    ),
    AppMapMarker(
      point: dropOff,
      type: AppMapMarkerType.dropOff,
      label: l10n.kDropOffCaption,
      detail: trip.dropOffAddress,
    ),
  ];
}
