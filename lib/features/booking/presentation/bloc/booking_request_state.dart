import 'package:equatable/equatable.dart';
import 'package:flutter/foundation.dart';

import '../../../../core/enums/enums.dart';
import '../../../../core/services/location_service/geo_point.dart';
import '../../../../core/services/maps_service/place_address.dart';

/// The "Where to?" booking form.
@immutable
class BookingRequestState extends Equatable {
  const BookingRequestState({
    this.type = BookingType.pointToPoint,
    this.pickup,
    this.dropOff,
    this.route = const [],
    this.boosterSeat = false,
    this.airportPickup = false,
    this.scheduledAt,
    this.locatingPickup = false,
  });

  final BookingType type;

  /// Starts at the current location.
  final PlaceAddress? pickup;

  /// Point to point only.
  final PlaceAddress? dropOff;

  /// Driving path from pickup to drop-off (empty until both are set).
  final List<GeoPoint> route;
  final bool boosterSeat;
  final bool airportPickup;

  /// Pickup date and time (null until chosen).
  final DateTime? scheduledAt;

  /// True while the pickup is being set to the current location.
  final bool locatingPickup;

  BookingRequestState copyWith({
    BookingType? type,
    PlaceAddress? pickup,
    PlaceAddress? dropOff,
    List<GeoPoint>? route,
    bool? boosterSeat,
    bool? airportPickup,
    DateTime? scheduledAt,
    bool? locatingPickup,
  }) => BookingRequestState(
    type: type ?? this.type,
    pickup: pickup ?? this.pickup,
    dropOff: dropOff ?? this.dropOff,
    route: route ?? this.route,
    boosterSeat: boosterSeat ?? this.boosterSeat,
    airportPickup: airportPickup ?? this.airportPickup,
    scheduledAt: scheduledAt ?? this.scheduledAt,
    locatingPickup: locatingPickup ?? this.locatingPickup,
  );

  @override
  List<Object?> get props => [
    type,
    pickup,
    dropOff,
    route,
    boosterSeat,
    airportPickup,
    scheduledAt,
    locatingPickup,
  ];
}
