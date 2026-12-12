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
/// route cached for the trip when there is one, else a straight line between
/// the pins.
class TripRouteMap extends StatelessWidget {
  const TripRouteMap({required this.trip, super.key});

  final TripEntity trip;

  @override
  Widget build(BuildContext context) {
    final (pickup, dropOff) = (trip.pickupPoint, trip.dropOffPoint);
    return AspectRatio(
      aspectRatio: AppSizes.tripMapAspectRatio,
      child: ClipRRect(
        borderRadius: AppRadius.tripCard,
        child: !trip.status.isUpcoming
            ? BlocProvider(
                // Restores the cached route only: no `load`, so no request.
                create: (_) => getIt<TripRouteCubit>(param1: trip.id),
                child:
                    BlocSelector<
                      TripRouteCubit,
                      TripRouteState,
                      List<GeoPoint>
                    >(
                      selector: (state) => state.fullRoute,
                      builder: (context, cached) => AppMap(
                        markers: tripMarkers(context, trip),
                        route: cached.isNotEmpty
                            ? cached
                            : pickup != null && dropOff != null
                            ? [pickup, dropOff]
                            : const [],
                      ),
                    ),
              )
            : BlocProvider(
                create: (_) =>
                    getIt<TripRouteCubit>(param1: trip.id)
                      ..load(pickup, dropOff),
                child:
                    BlocSelector<
                      TripRouteCubit,
                      TripRouteState,
                      List<GeoPoint>
                    >(
                      selector: (state) => state.fullRoute,
                      builder: (context, route) => AppMap(
                        markers: tripMarkers(context, trip),
                        route: route,
                      ),
                    ),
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
