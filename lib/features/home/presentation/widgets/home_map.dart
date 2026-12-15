import 'package:material_ui/material_ui.dart';

import '../../../../core/design_system/design_system.dart';
import '../../../../core/extensions/context_extensions.dart';
import '../../../../core/services/location_service/geo_point.dart';
import '../../../../core/widgets/widgets.dart';

/// Rounded map on Home centred on the customer's position (location pin, no
/// default my-location dot) labelled "Current Location" and its address, with the focus
/// button.
class HomeMap extends StatelessWidget {
  const HomeMap({this.location, this.address, this.onFocus, super.key});

  /// Null until the current location is known (the map shows a default
  /// area, then moves to the pin).
  final GeoPoint? location;

  /// The address of [location], shown under the label; null until found.
  final String? address;

  /// Focus button tap; see [AppMap.onFocus].
  final Future<GeoPoint?> Function()? onFocus;

  @override
  Widget build(BuildContext context) {
    final point = location;
    return AspectRatio(
      aspectRatio: AppSizes.homeMapAspectRatio,
      child: ClipRRect(
        borderRadius: AppRadius.rLg, // design: Home map corners
        child: AppMap(
          initialTarget: point,
          onFocus: onFocus,
          // One pin: the focus button already centres on it.
          showRecenter: false,
          markers: [
            if (point != null)
              AppMapMarker(
                point: point,
                type: AppMapMarkerType.location,
                label: context.l10n.kCurrentLocation,
                detail: address,
              ),
          ],
        ),
      ),
    );
  }
}
