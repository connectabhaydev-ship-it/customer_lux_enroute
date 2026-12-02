import 'package:flutter/material.dart';

import '../../../../core/design_system/design_system.dart';
import '../../../../core/services/location_service/geo_point.dart';
import '../../../../core/widgets/widgets.dart';

/// Rounded map on Home centred on the customer's position (yellow pin).
class HomeMap extends StatelessWidget {
  const HomeMap({this.location, super.key});

  /// Null until the current location is known (the map shows a default
  /// area, then moves to the pin).
  final GeoPoint? location;

  @override
  Widget build(BuildContext context) {
    final point = location;
    return AspectRatio(
      aspectRatio: AppSizes.homeMapAspectRatio,
      child: ClipRRect(
        borderRadius: AppRadius.tripCard,
        child: AppMap(
          initialTarget: point,
          showMyLocation: true,
          markers: [
            if (point != null) AppMapMarker(point: point, isPickup: true),
          ],
        ),
      ),
    );
  }
}
