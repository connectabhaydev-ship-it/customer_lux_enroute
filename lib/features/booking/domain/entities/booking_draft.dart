import 'package:equatable/equatable.dart';
import 'package:meta/meta.dart';

import '../../../../core/enums/enums.dart';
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
  });

  final BookingType type;
  final PlaceAddress pickup;

  /// Point to point only.
  final PlaceAddress? dropOff;

  /// Hourly only.
  final int? bookedHours;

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
  BookingDraft copyWith({String? note, String? meetAndGreetName}) =>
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
        note: note ?? this.note,
        meetAndGreetName: meetAndGreetName ?? this.meetAndGreetName,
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
  ];
}
