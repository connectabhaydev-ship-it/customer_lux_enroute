import 'package:meta/meta.dart';

import '../../../../core/enums/enums.dart';
import '../../domain/entities/trip_entity.dart';

/// JSON mapping for [TripEntity] (API and HydratedBloc cache).
@immutable
class TripModel extends TripEntity {
  const TripModel({
    required super.id,
    required super.vehicleType,
    required super.durationMinutes,
    required super.distanceKm,
    required super.fare,
    required super.currencyCode,
    required super.pickupAddress,
    required super.dropOffAddress,
    required super.scheduledAt,
    required super.status,
    super.vehicleImageUrl,
    super.amountPaid,
  });

  /// Throws [FormatException] on a missing date or unknown status.
  factory TripModel.fromJson(Map<String, dynamic> json) => TripModel(
    id: '${json['id'] ?? ''}',
    vehicleType: json['vehicleType'] as String? ?? '',
    vehicleImageUrl: json['vehicleImageUrl'] as String?,
    durationMinutes: (json['durationMinutes'] as num?)?.toInt() ?? 0,
    distanceKm: (json['distanceKm'] as num?)?.toDouble() ?? 0,
    fare: json['fare'] as num? ?? 0,
    currencyCode: json['currencyCode'] as String? ?? '',
    pickupAddress: json['pickupAddress'] as String? ?? '',
    dropOffAddress: json['dropOffAddress'] as String? ?? '',
    scheduledAt: DateTime.parse(json['scheduledAt'] as String).toLocal(),
    status:
        TripStatus.values.asNameMap()[json['status']] ??
        (throw FormatException('Unknown trip status: ${json['status']}')),
    amountPaid: json['amountPaid'] as num?,
  );

  factory TripModel.fromEntity(TripEntity e) => TripModel(
    id: e.id,
    vehicleType: e.vehicleType,
    vehicleImageUrl: e.vehicleImageUrl,
    durationMinutes: e.durationMinutes,
    distanceKm: e.distanceKm,
    fare: e.fare,
    currencyCode: e.currencyCode,
    pickupAddress: e.pickupAddress,
    dropOffAddress: e.dropOffAddress,
    scheduledAt: e.scheduledAt,
    status: e.status,
    amountPaid: e.amountPaid,
  );

  Map<String, dynamic> toJson() => {
    'id': id,
    'vehicleType': vehicleType,
    'vehicleImageUrl': vehicleImageUrl,
    'durationMinutes': durationMinutes,
    'distanceKm': distanceKm,
    'fare': fare,
    'currencyCode': currencyCode,
    'pickupAddress': pickupAddress,
    'dropOffAddress': dropOffAddress,
    'scheduledAt': scheduledAt.toUtc().toIso8601String(),
    'status': status.name,
    'amountPaid': amountPaid,
  };
}
