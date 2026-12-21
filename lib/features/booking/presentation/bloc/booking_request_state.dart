import 'package:equatable/equatable.dart';
import 'package:flutter/foundation.dart';

import '../../../../core/enums/enums.dart';
import '../../../../core/services/maps_service/driving_route.dart';
import '../../../../core/services/maps_service/place_address.dart';
import '../../domain/entities/booking_draft.dart';

/// The "Where to?" booking form.
@immutable
class BookingRequestState extends Equatable {
  const BookingRequestState({
    this.type = BookingType.pointToPoint,
    this.pickup,
    this.dropOff,
    this.bookedHours,
    this.route = DrivingRoute.none,
    this.boosterSeat = false,
    this.airportPickup = false,
    this.airportTerminal = '',
    this.flightNumber = '',
    this.meetAndGreet = false,
    this.scheduledAt,
    this.locatingPickup = false,
    this.showErrors = false,
  });

  final BookingType type;

  /// Starts at the current location.
  final PlaceAddress? pickup;

  /// Point to point only.
  final PlaceAddress? dropOff;

  /// Hourly only: hours booked (null until chosen).
  final num? bookedHours;

  /// Driving route from pickup to drop-off (none until both are set): the
  /// map line, and the drive time and distance Ride Summary shows.
  final DrivingRoute route;
  final bool boosterSeat;
  final bool airportPickup;

  /// Airport pickup only: terminal details and flight number.
  final String airportTerminal;
  final String flightNumber;

  /// Airport pickup only: Meet & Greet service.
  final bool meetAndGreet;

  /// Pickup date and time (null until chosen).
  final DateTime? scheduledAt;

  /// True while the pickup is being set to the current location.
  final bool locatingPickup;

  /// True once Continue was tapped: fields show their errors as they change.
  final bool showErrors;

  /// The trip for Choose your Ride, or null while a required part is
  /// missing.
  BookingDraft? toDraft() {
    final (pickup, scheduledAt) = (this.pickup, this.scheduledAt);
    if (pickup == null || scheduledAt == null) return null;
    if (type.isHourly ? bookedHours == null : dropOff == null) return null;
    return BookingDraft(
      type: type,
      pickup: pickup,
      dropOff: type.isHourly ? null : dropOff,
      bookedHours: type.isHourly ? bookedHours : null,
      scheduledAt: scheduledAt,
      boosterSeat: boosterSeat,
      airportPickup: airportPickup,
      airportTerminal: airportPickup ? airportTerminal : '',
      flightNumber: airportPickup ? flightNumber : '',
      meetAndGreet: airportPickup && meetAndGreet,
      durationMinutes: type.isHourly ? 0 : route.minutes,
      distanceMiles: type.isHourly ? 0 : route.miles,
    );
  }

  BookingRequestState copyWith({
    BookingType? type,
    PlaceAddress? pickup,
    PlaceAddress? dropOff,
    num? bookedHours,
    DrivingRoute? route,
    bool? boosterSeat,
    bool? airportPickup,
    String? airportTerminal,
    String? flightNumber,
    bool? meetAndGreet,
    DateTime? scheduledAt,
    bool? locatingPickup,
    bool? showErrors,
  }) => BookingRequestState(
    type: type ?? this.type,
    pickup: pickup ?? this.pickup,
    dropOff: dropOff ?? this.dropOff,
    bookedHours: bookedHours ?? this.bookedHours,
    route: route ?? this.route,
    boosterSeat: boosterSeat ?? this.boosterSeat,
    airportPickup: airportPickup ?? this.airportPickup,
    airportTerminal: airportTerminal ?? this.airportTerminal,
    flightNumber: flightNumber ?? this.flightNumber,
    meetAndGreet: meetAndGreet ?? this.meetAndGreet,
    scheduledAt: scheduledAt ?? this.scheduledAt,
    locatingPickup: locatingPickup ?? this.locatingPickup,
    showErrors: showErrors ?? this.showErrors,
  );

  @override
  List<Object?> get props => [
    type,
    pickup,
    dropOff,
    bookedHours,
    route,
    boosterSeat,
    airportPickup,
    airportTerminal,
    flightNumber,
    meetAndGreet,
    scheduledAt,
    locatingPickup,
    showErrors,
  ];
}
