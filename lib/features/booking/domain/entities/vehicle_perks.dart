import 'package:equatable/equatable.dart';
import 'package:meta/meta.dart';

/// A vehicle's `perks` (Ride Information perk lines).
@immutable
class VehiclePerks extends Equatable {
  const VehiclePerks({
    this.freeWaitingMins,
    this.airportFreeWaitingMins,
    this.freeCancellationMinutes,
    this.meetAndGreetCharge,
    this.isMeetAndGreetFree = false,
    this.hasWifi = false,
    this.allInclusiveRates = false,
    this.professionalChauffeur = false,
  });

  /// Free waiting at pickup, and at airport pickups.
  final num? freeWaitingMins;
  final num? airportFreeWaitingMins;

  /// Free cancellation until this many minutes before pickup.
  final num? freeCancellationMinutes;

  /// Meet and greet price when [isMeetAndGreetFree] is false.
  final num? meetAndGreetCharge;
  final bool isMeetAndGreetFree;

  final bool hasWifi;
  final bool allInclusiveRates;
  final bool professionalChauffeur;

  @override
  List<Object?> get props => [
    freeWaitingMins,
    airportFreeWaitingMins,
    freeCancellationMinutes,
    meetAndGreetCharge,
    isMeetAndGreetFree,
    hasWifi,
    allInclusiveRates,
    professionalChauffeur,
  ];
}
