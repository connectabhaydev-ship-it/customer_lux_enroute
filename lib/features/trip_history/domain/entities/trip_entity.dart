import 'package:equatable/equatable.dart';
import 'package:meta/meta.dart';

/// Where a trip stands. Pending / assigned trips are upcoming; completed /
/// cancelled ones are past.
enum TripStatus { driverPending, driverAssigned, completed, cancelled }

/// A booked trip as shown in Trip History.
@immutable
class TripEntity extends Equatable {
  const TripEntity({
    required this.id,
    required this.vehicleType,
    required this.durationMinutes,
    required this.distanceKm,
    required this.fare,
    required this.currencyCode,
    required this.pickupAddress,
    required this.dropOffAddress,
    required this.scheduledAt,
    required this.status,
    this.vehicleImageUrl,
  });

  final String id;

  /// Vehicle class name from the API ("Sedan").
  final String vehicleType;
  final String? vehicleImageUrl;
  final int durationMinutes;
  final double distanceKm;
  final num fare;

  /// ISO 4217 code, e.g. `USD`.
  final String currencyCode;
  final String pickupAddress;
  final String dropOffAddress;

  /// Pickup time (local).
  final DateTime scheduledAt;
  final TripStatus status;

  @override
  List<Object?> get props => [
    id,
    vehicleType,
    vehicleImageUrl,
    durationMinutes,
    distanceKm,
    fare,
    currencyCode,
    pickupAddress,
    dropOffAddress,
    scheduledAt,
    status,
  ];
}
