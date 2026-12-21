import 'package:equatable/equatable.dart';
import 'package:meta/meta.dart';

import '../../../../core/enums/enums.dart';
import '../../../../core/services/maps_service/driving_route.dart';
import '../../../../core/services/maps_service/place_address.dart';

/// The trip filled in on Where to?: what Choose your Ride prices and Book
/// Now books.
@immutable
class BookingDraft extends Equatable {
  const BookingDraft({
    required this.type,
    required this.pickup,
    required this.scheduledAt,
    this.dropOff,
    this.bookedHours,
    this.boosterSeat = false,
    this.airportPickup = false,
    this.airportTerminal = '',
    this.flightNumber = '',
    this.meetAndGreet = false,
    this.note = '',
    this.meetAndGreetName = '',
    this.durationMinutes = 0,
    this.distanceMiles = 0,
  });

  final BookingType type;
  final PlaceAddress pickup;

  /// Point to point only.
  final PlaceAddress? dropOff;

  /// Hourly only.
  final num? bookedHours;

  /// Pickup date and time (local).
  final DateTime scheduledAt;
  final bool boosterSeat;
  final bool airportPickup;

  /// Airport pickup only.
  final String airportTerminal;
  final String flightNumber;
  final bool meetAndGreet;

  /// Note for the driver (Ride Summary).
  final String note;

  /// Name on the Meet & Greet sign (Ride Summary customer name).
  final String meetAndGreetName;

  /// The Ride Summary edits: note and customer name.
  /// Estimated drive time and distance of pickup → drop-off, from the
  /// driving route (app side: the booking API doesn't send them). 0 when
  /// unknown or hourly. Shown only, never sent to the API.
  final int durationMinutes;
  final double distanceMiles;

  BookingDraft copyWith({
    num? bookedHours,
    DateTime? scheduledAt,
    bool? boosterSeat,
    String? airportTerminal,
    String? flightNumber,
    bool? meetAndGreet,
    String? note,
    String? meetAndGreetName,
    int? durationMinutes,
    double? distanceMiles,
  }) => BookingDraft(
    type: type,
    pickup: pickup,
    dropOff: dropOff,
    bookedHours: bookedHours ?? this.bookedHours,
    scheduledAt: scheduledAt ?? this.scheduledAt,
    boosterSeat: boosterSeat ?? this.boosterSeat,
    airportPickup: airportPickup,
    airportTerminal: airportTerminal ?? this.airportTerminal,
    flightNumber: flightNumber ?? this.flightNumber,
    meetAndGreet: meetAndGreet ?? this.meetAndGreet,
    note: note ?? this.note,
    meetAndGreetName: meetAndGreetName ?? this.meetAndGreetName,
    durationMinutes: durationMinutes ?? this.durationMinutes,
    distanceMiles: distanceMiles ?? this.distanceMiles,
  );

  /// The same trip between new stops; the old drive time and distance no
  /// longer apply (0 until re-estimated).
  BookingDraft withStops(PlaceAddress pickup, PlaceAddress? dropOff) =>
      BookingDraft(
        type: type,
        pickup: pickup,
        dropOff: dropOff,
        bookedHours: bookedHours,
        scheduledAt: scheduledAt,
        boosterSeat: boosterSeat,
        airportPickup: airportPickup,
        airportTerminal: airportTerminal,
        flightNumber: flightNumber,
        meetAndGreet: meetAndGreet,
        note: note,
        meetAndGreetName: meetAndGreetName,
      );

  /// Fills a missing (0) drive time or distance from [route].
  BookingDraft withRoute(DrivingRoute route) => route.isEmpty
      ? this
      : copyWith(
          durationMinutes: durationMinutes > 0 ? null : route.minutes,
          distanceMiles: distanceMiles > 0 ? null : route.miles,
        );

  @override
  List<Object?> get props => [
    type,
    pickup,
    dropOff,
    bookedHours,
    scheduledAt,
    boosterSeat,
    airportPickup,
    airportTerminal,
    flightNumber,
    meetAndGreet,
    note,
    meetAndGreetName,
    durationMinutes,
    distanceMiles,
  ];
}
