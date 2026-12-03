import 'package:equatable/equatable.dart';
import 'package:meta/meta.dart';

import '../../../../core/enums/enums.dart';
import '../../../../core/services/location_service/geo_point.dart';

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
    this.amountPaid,
    this.pickupPoint,
    this.dropOffPoint,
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

  /// What the rider was charged (completed trips); null until paid.
  final num? amountPaid;

  /// Map pins (drop-off absent on hourly rides).
  final GeoPoint? pickupPoint;
  final GeoPoint? dropOffPoint;

  /// A copy with a new [status] (e.g. after cancelling).
  TripEntity copyWith({TripStatus? status}) => TripEntity(
    id: id,
    vehicleType: vehicleType,
    vehicleImageUrl: vehicleImageUrl,
    durationMinutes: durationMinutes,
    distanceKm: distanceKm,
    fare: fare,
    currencyCode: currencyCode,
    pickupAddress: pickupAddress,
    dropOffAddress: dropOffAddress,
    scheduledAt: scheduledAt,
    status: status ?? this.status,
    amountPaid: amountPaid,
    pickupPoint: pickupPoint,
    dropOffPoint: dropOffPoint,
  );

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
    amountPaid,
    pickupPoint,
    dropOffPoint,
  ];
}
