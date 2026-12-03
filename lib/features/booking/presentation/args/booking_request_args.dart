import 'package:flutter/foundation.dart';

import '../../../../core/services/maps_service/place_address.dart';

/// Optional route `extra` for [BookingRequestScreen].
@immutable
class BookingRequestArgs {
  const BookingRequestArgs({this.dropOff});

  /// Drop-off to start with (a Home recent destination); none = empty.
  final PlaceAddress? dropOff;
}
