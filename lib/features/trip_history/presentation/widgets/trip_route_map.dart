import 'package:flutter/material.dart';

import '../../../../core/design_system/design_system.dart';
import '../../../../core/extensions/context_extensions.dart';
import '../../domain/entities/trip_entity.dart';

/// Rounded route map at the top of trip details / cancel screens.
///
/// TODO(map): placeholder box until a maps package is approved; then draw
/// [trip]'s route with the `pickup_marker` / `drop_off_marker` pins.
class TripRouteMap extends StatelessWidget {
  const TripRouteMap({required this.trip, super.key});

  final TripEntity trip;

  @override
  Widget build(BuildContext context) {
    return AspectRatio(
      aspectRatio: AppSizes.tripMapAspectRatio,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: context.colors.surfaceContainerHighest,
          borderRadius: AppRadius.tripCard,
        ),
      ),
    );
  }
}
