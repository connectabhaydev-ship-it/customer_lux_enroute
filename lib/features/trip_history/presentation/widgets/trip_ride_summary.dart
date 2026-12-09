import 'package:material_ui/material_ui.dart';

import '../../../../core/design_system/design_system.dart';
import '../../../../core/widgets/widgets.dart';
import '../../domain/entities/trip_entity.dart';
import 'trip_route_box.dart';
import 'trip_vehicle_row.dart';

/// Vehicle box above the route box (design: trip details, cancel ride,
/// cancelled ride).
class TripRideSummary extends StatelessWidget {
  const TripRideSummary({
    required this.trip,
    this.vehicleKey,
    this.routeKey,
    super.key,
  });

  final TripEntity trip;

  /// Widget keys of the vehicle row and route box (Appium).
  final Key? vehicleKey;
  final Key? routeKey;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AppSectionCard(
          child: TripVehicleRow(key: vehicleKey, trip: trip),
        ),
        AppSpacing.vGapMd,
        TripRouteBox(key: routeKey, trip: trip),
      ],
    );
  }
}
