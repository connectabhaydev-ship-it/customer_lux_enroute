import 'package:meta/meta.dart';

import '../../../../core/constants/constants.dart';
import '../../../../core/enums/enums.dart';
import '../../../../core/services/location_service/geo_point.dart';
import '../../../booking/domain/entities/booking_entity.dart';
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
    super.pickupPoint,
    super.dropOffPoint,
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
    pickupPoint: _point(json['pickupPoint']),
    dropOffPoint: _point(json['dropOffPoint']),
  );

  static GeoPoint? _point(Object? json) =>
      json is Map ? GeoPoint.fromJson(Map<String, dynamic>.from(json)) : null;

  /// A booking from `GET /api/booking` as a trip, or null without any date.
  /// Times are seconds and distances miles (shown in km). A completed ride
  /// shows what was charged; until then the estimate.
  static TripModel? fromBooking(BookingEntity b) {
    final at = b.scheduledAt ?? b.createdAt ?? b.insertedAt;
    if (at == null) return null;
    final completed = b.status == BookingStatus.completed;
    final seconds = completed
        ? b.fare.timeTaken ?? b.fare.estimatedTimeTakenSecs
        : b.fare.estimatedTimeTakenSecs;
    final miles = completed
        ? b.fare.milesCovered ?? b.fare.estimatedMilesCovered
        : b.fare.estimatedMilesCovered;
    return TripModel(
      id: b.id,
      vehicleType: b.vehicle?.name ?? '',
      vehicleImageUrl: b.vehicle?.imageUrl,
      durationMinutes: ((seconds ?? 0) / Duration.secondsPerMinute).round(),
      distanceKm: (miles ?? 0) * AppConstants.kmPerMile,
      fare: b.fare.estimatedAmount ?? b.fare.payableAmount ?? 0,
      currencyCode: b.vehicle?.currencyCode ?? AppConstants.currencyCode,
      pickupAddress: b.sourceName ?? '',
      dropOffAddress: b.destName ?? '',
      scheduledAt: at,
      status: _status(b),
      amountPaid: completed
          ? b.fare.totalPayableAmount ?? b.fare.payableAmount
          : null,
      pickupPoint: b.sourceLocation,
      dropOffPoint: b.destLocation,
    );
  }

  /// Rides in progress count as driver assigned; a rescheduled booking was
  /// replaced, so it shows as cancelled.
  static TripStatus _status(BookingEntity b) => switch (b.status) {
    BookingStatus.completed => TripStatus.completed,
    BookingStatus.cancelled ||
    BookingStatus.rescheduled => TripStatus.cancelled,
    BookingStatus.enRoute ||
    BookingStatus.arrived ||
    BookingStatus.onTrip => TripStatus.driverAssigned,
    BookingStatus.scheduled || null =>
      b.dispatch.isDriverAllocated ||
              b.dispatch.driverStatus == DriverStatus.accept
          ? TripStatus.driverAssigned
          : TripStatus.driverPending,
  };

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
    pickupPoint: e.pickupPoint,
    dropOffPoint: e.dropOffPoint,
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
    'pickupPoint': pickupPoint?.toJson(),
    'dropOffPoint': dropOffPoint?.toJson(),
  };
}
