import 'package:equatable/equatable.dart';
import 'package:meta/meta.dart';

import '../../../../core/enums/enums.dart';
import 'fare_estimate.dart';
import 'vehicle_perks.dart';

/// A bookable vehicle class (Choose your Ride) with its pricing rules, and
/// its fare for the chosen trip once estimated.
@immutable
class VehicleOption extends Equatable {
  const VehicleOption({
    required this.id,
    required this.name,
    required this.tagline,
    required this.currencyCode,
    this.subtitle,
    this.imageUrl,
    this.type,
    this.modes = const [],
    this.passengerCapacity,
    this.luggageCapacity,
    this.minBookingHours,
    this.maxBookingHours,
    this.includedMilesPerHour,
    this.includedMiles,
    this.basePrice,
    this.hourlyPrice,
    this.additionalHourlyPrice,
    this.hourlyBookingDetails,
    this.pickDropPerMileCharge,
    this.pickDropPerMinuteCharge,
    this.pickDropMinCharge,
    this.freeWaitingMins,
    this.waitingChargesPerMin,
    this.perks,
    this.perkTexts = const [],
    this.sortOrder,
    this.status,
    this.createdAt,
    this.insertedAt,
    this.estimate,
  });

  final String id;

  /// "Sedan", "SUV" (from the API, shown as-is).
  final String name;

  /// `tag`: "Most popular" (from the API, shown as-is); empty when not sent.
  final String tagline;
  final String currencyCode;

  /// `subtitle`: "Mercedes S class or similar" (from the API, as-is).
  final String? subtitle;
  final String? imageUrl;

  /// `vehicleType`; null when the server sent an unknown value.
  final VehicleType? type;

  /// Ride types the vehicle offers (`mode`); empty = not stated.
  final List<BookingType> modes;

  final int? passengerCapacity;
  final int? luggageCapacity;

  /// Fewest and most hours an hourly ride can book.
  final num? minBookingHours;
  final num? maxBookingHours;

  /// Miles included per booked hour, and in total for the sent
  /// `bookedHours` (0 when no hours were sent). Display only.
  final num? includedMilesPerHour;
  final num? includedMiles;

  /// Hourly and point-to-point pricing rules.
  final num? basePrice;
  final num? hourlyPrice;
  final num? additionalHourlyPrice;
  final String? hourlyBookingDetails;
  final num? pickDropPerMileCharge;
  final num? pickDropPerMinuteCharge;
  final num? pickDropMinCharge;

  /// Waiting allowed free at pickup, then the charge per minute.
  final num? freeWaitingMins;
  final num? waitingChargesPerMin;

  /// `perks`; null when not sent.
  final VehiclePerks? perks;

  /// `perkTexts`: the perk lines, ready to show in order; empty when not
  /// sent.
  final List<String> perkTexts;

  /// Admin's display order (not sent for every vehicle).
  final int? sortOrder;

  /// `status` (e.g. `active`); the API doc lists no values.
  final String? status;

  /// `creationDate` and `insertDate`.
  final DateTime? createdAt;
  final DateTime? insertedAt;

  /// The trip's estimate (`calculate/estimated/amount`); null until
  /// estimated or when the estimate failed. Never cached.
  final FareEstimate? estimate;

  /// The estimated fare ([estimate]'s amount).
  num? get fare => estimate?.amount;

  /// Whether the vehicle can be booked as [type] for [hours]; the server
  /// refuses other bookings.
  bool offers(BookingType type, {num? hours}) {
    if (modes.isNotEmpty && !modes.contains(type)) return false;
    if (!type.isHourly || hours == null) return true;
    final min = minBookingHours;
    final max = maxBookingHours;
    return (min == null || hours >= min) && (max == null || hours <= max);
  }

  VehicleOption withEstimate(FareEstimate? estimate) => VehicleOption(
    id: id,
    name: name,
    tagline: tagline,
    currencyCode: currencyCode,
    subtitle: subtitle,
    imageUrl: imageUrl,
    type: type,
    modes: modes,
    passengerCapacity: passengerCapacity,
    luggageCapacity: luggageCapacity,
    minBookingHours: minBookingHours,
    maxBookingHours: maxBookingHours,
    includedMilesPerHour: includedMilesPerHour,
    includedMiles: includedMiles,
    basePrice: basePrice,
    hourlyPrice: hourlyPrice,
    additionalHourlyPrice: additionalHourlyPrice,
    hourlyBookingDetails: hourlyBookingDetails,
    pickDropPerMileCharge: pickDropPerMileCharge,
    pickDropPerMinuteCharge: pickDropPerMinuteCharge,
    pickDropMinCharge: pickDropMinCharge,
    freeWaitingMins: freeWaitingMins,
    waitingChargesPerMin: waitingChargesPerMin,
    perks: perks,
    perkTexts: perkTexts,
    sortOrder: sortOrder,
    status: status,
    createdAt: createdAt,
    insertedAt: insertedAt,
    estimate: estimate,
  );

  @override
  List<Object?> get props => [
    id,
    name,
    tagline,
    currencyCode,
    subtitle,
    imageUrl,
    type,
    modes,
    passengerCapacity,
    luggageCapacity,
    minBookingHours,
    maxBookingHours,
    includedMilesPerHour,
    includedMiles,
    basePrice,
    hourlyPrice,
    additionalHourlyPrice,
    hourlyBookingDetails,
    pickDropPerMileCharge,
    pickDropPerMinuteCharge,
    pickDropMinCharge,
    freeWaitingMins,
    waitingChargesPerMin,
    perks,
    perkTexts,
    sortOrder,
    status,
    createdAt,
    insertedAt,
    estimate,
  ];
}
