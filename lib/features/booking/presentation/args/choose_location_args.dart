import 'package:flutter/foundation.dart';

import '../../../../core/enums/enums.dart';
import '../../../../core/services/location_service/geo_point.dart';
import '../../../../core/services/maps_service/place_address.dart';

/// Route `extra` for [ChooseLocationScreen].
@immutable
class ChooseLocationArgs {
  const ChooseLocationArgs({
    required this.focus,
    this.pickup,
    this.dropOff,
    this.withDropOff = true,
  });

  /// The field the customer tapped; it gets focus.
  final LocationField focus;
  final PlaceAddress? pickup;
  final PlaceAddress? dropOff;

  /// False for hourly rides (pickup only).
  final bool withDropOff;
}

/// What [ChooseLocationScreen] pops with once the places are chosen.
@immutable
class ChosenLocations {
  const ChosenLocations({required this.pickup, this.dropOff});

  final PlaceAddress pickup;
  final PlaceAddress? dropOff;
}

/// Route `extra` for [ChooseOnMapScreen].
@immutable
class ChooseOnMapArgs {
  const ChooseOnMapArgs({required this.field, this.initial});

  /// Sets the pin colour and the button ("Select Pickup" / "Select Drop").
  final LocationField field;

  /// Where the map opens; the current location when null.
  final GeoPoint? initial;
}
