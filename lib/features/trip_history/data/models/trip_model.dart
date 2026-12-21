import 'package:meta/meta.dart';

import '../../../../core/constants/constants.dart';
import '../../../../core/enums/enums.dart';
import '../../../../core/services/location_service/geo_point.dart';
import '../../../../core/utils/json_utils.dart';
import '../../../booking/data/models/booking_driver_model.dart';
import '../../../booking/data/models/cancellation_breakdown_model.dart';
import '../../../booking/data/models/fare_breakdown_item_model.dart';
import '../../../booking/data/models/fare_details_model.dart';
import '../../../booking/domain/entities/booking_entity.dart';
import '../../../booking/domain/entities/booking_live_event.dart';
import '../../../booking/domain/entities/booking_rating.dart';
import '../../../rating/data/models/ride_rating_model.dart';
import '../../domain/entities/trip_entity.dart';

/// JSON mapping for [TripEntity] (API and HydratedBloc cache).
@immutable
class TripModel extends TripEntity {
  const TripModel({
    required super.id,
    required super.vehicleType,
    required super.durationMinutes,
    required super.distanceMiles,
    required super.fare,
    required super.currencyCode,
    required super.pickupAddress,
    required super.dropOffAddress,
    required super.scheduledAt,
    required super.status,
    super.vehicleImageUrl,
    super.amountPaid,
    super.chargedFare,
    super.pickupPoint,
    super.dropOffPoint,
    super.ticketId,
    super.bookedHours,
    super.includedMiles,
    super.airportPickup,
    super.airportTerminal,
    super.flightNumber,
    super.meetAndGreet,
    super.meetAndGreetName,
    super.boosterSeat,
    super.note,
    super.fareBreakdown,
    super.fareDetails,
    super.cardScheme,
    super.maskedCard,
    super.cardId,
    super.paymentStatus,
    super.transactionStatus,
    super.tipStatus,
    super.cancelledBy,
    super.refundStatus,
    super.cancelledAt,
    super.cancellationReason,
    super.refundAmount,
    super.refundPercentage,
    super.cancellationBreakdown,
    super.holdReleased,
    super.createdAt,
    super.driver,
    super.userRatingId,
    super.isRatingSkippedByUser,
    super.isOverdue,
    super.tipAmount,
    super.canRetryTip,
    super.tipFailureReason,
    super.driverArrivedAt,
    super.rideStartedAt,
    super.rideEndedAt,
    super.userRating,
  });

  /// Throws [FormatException] on a missing date or unknown status.
  factory TripModel.fromJson(Map<String, dynamic> json) => TripModel(
    id: '${json['id'] ?? ''}',
    vehicleType: json['vehicleType'] as String? ?? '',
    vehicleImageUrl: json['vehicleImageUrl'] as String?,
    durationMinutes: (json['durationMinutes'] as num?)?.toInt() ?? 0,
    distanceMiles: (json['distanceMiles'] as num?)?.toDouble() ?? 0,
    fare: json['fare'] as num? ?? 0,
    currencyCode: json['currencyCode'] as String? ?? '',
    pickupAddress: json['pickupAddress'] as String? ?? '',
    dropOffAddress: json['dropOffAddress'] as String? ?? '',
    scheduledAt: DateTime.parse(json['scheduledAt'] as String).toLocal(),
    status:
        TripStatus.values.asNameMap()[json['status']] ??
        (throw FormatException('Unknown trip status: ${json['status']}')),
    amountPaid: json['amountPaid'] as num?,
    chargedFare: JsonUtils.toNum(json['chargedFare']),
    pickupPoint: _point(json['pickupPoint']),
    dropOffPoint: _point(json['dropOffPoint']),
    ticketId: JsonUtils.toText(json['ticketId']),
    bookedHours: JsonUtils.toNum(json['bookedHours']),
    includedMiles: JsonUtils.toNum(json['includedMiles']),
    airportPickup: JsonUtils.toBool(json['airportPickup']),
    airportTerminal: JsonUtils.toText(json['airportTerminal']),
    flightNumber: JsonUtils.toText(json['flightNumber']),
    meetAndGreet: JsonUtils.toBool(json['meetAndGreet']),
    meetAndGreetName: JsonUtils.toText(json['meetAndGreetName']),
    boosterSeat: JsonUtils.toBool(json['boosterSeat']),
    note: JsonUtils.toText(json['note']),
    fareBreakdown: FareBreakdownItemModel.listFromJson(json['fareBreakdown']),
    fareDetails: FareDetailsModel.fromJson(json['fareDetails']),
    cardScheme: json['cardScheme'] == null
        ? null
        : CardScheme.fromName(json['cardScheme'] as String?),
    maskedCard: JsonUtils.toText(json['maskedCard']),
    cardId: JsonUtils.toText(json['cardId']),
    paymentStatus: PaymentStatus.fromApi(json['paymentStatus'] as String?),
    transactionStatus: TransactionStatus.fromApi(
      json['transactionStatus'] as String?,
    ),
    tipStatus: TipStatus.fromApi(json['tipStatus'] as String?),
    cancelledBy: CancelledBy.fromApi(json['cancelledBy'] as String?),
    refundStatus: RefundStatus.fromApi(json['refundStatus'] as String?),
    cancelledAt: JsonUtils.toDate(json['cancelledAt']),
    cancellationReason: JsonUtils.toText(json['cancellationReason']),
    refundAmount: JsonUtils.toNum(json['refundAmount']),
    refundPercentage: JsonUtils.toNum(json['refundPercentage']),
    cancellationBreakdown: CancellationBreakdownModel.fromJson(
      json['cancellationBreakdown'],
    ),
    holdReleased: JsonUtils.toBool(json['holdReleased']),
    createdAt: JsonUtils.toDate(json['createdAt']),
    driver: BookingDriverModel.fromJson(json['driver']),
    userRatingId: JsonUtils.toText(json['userRatingId']),
    isRatingSkippedByUser: JsonUtils.toBool(json['isRatingSkippedByUser']),
    isOverdue: JsonUtils.toBool(json['isOverdue']),
    tipAmount: JsonUtils.toNum(json['tipAmount']),
    canRetryTip: JsonUtils.toBool(json['canRetryTip']),
    tipFailureReason: JsonUtils.toText(json['tipFailureReason']),
    driverArrivedAt: JsonUtils.toDate(json['driverArrivedAt']),
    rideStartedAt: JsonUtils.toDate(json['rideStartedAt']),
    rideEndedAt: JsonUtils.toDate(json['rideEndedAt']),
    userRating: RideRatingModel.fromJson(json['userRating']),
  );

  static GeoPoint? _point(Object? json) =>
      json is Map ? GeoPoint.fromJson(Map<String, dynamic>.from(json)) : null;

  /// [actual] when the API has set it (above 0), else [estimate], else 0.
  static num _known(num? actual, num? estimate) =>
      (actual != null && actual > 0) ? actual : (estimate ?? 0);

  /// A booking from `GET /api/booking` as a trip, or null without any date.
  /// Times are seconds and distances miles. The actual time/distance wins
  /// only once the API sets it (above 0; it sends 0 until the ride ends),
  /// else the estimate.
  static TripModel? fromBooking(BookingEntity b) {
    final at = b.scheduledAt ?? b.createdAt ?? b.insertedAt;
    if (at == null) return null;
    final completed = b.status == BookingStatus.completed;
    final seconds = _known(b.fare.timeTaken, b.fare.estimatedTimeTakenSecs);
    final miles = _known(b.fare.milesCovered, b.fare.estimatedMilesCovered);
    return TripModel(
      id: b.id,
      vehicleType: b.vehicle?.name ?? '',
      vehicleImageUrl: b.vehicle?.imageUrl,
      durationMinutes: (seconds / Duration.secondsPerMinute).round(),
      distanceMiles: miles.toDouble(),
      fare: b.fare.estimatedAmount ?? b.fare.payableAmount ?? 0,
      currencyCode: b.vehicle?.currencyCode ?? AppConstants.currencyCode,
      pickupAddress: b.sourceName ?? '',
      dropOffAddress: b.destName ?? '',
      scheduledAt: at,
      status: _status(b),
      amountPaid: completed
          ? b.fare.totalPayableAmount ?? b.fare.payableAmount
          : null,
      chargedFare: completed ? b.fare.payableAmount : null,
      pickupPoint: b.sourceLocation,
      dropOffPoint: b.destLocation,
      ticketId: b.ticketId,
      bookedHours: b.type == BookingType.hourly ? b.fare.bookedHours : null,
      includedMiles: b.type == BookingType.hourly ? b.fare.includedMiles : null,
      airportPickup: b.isAirportBooking,
      airportTerminal: b.airportTerminalDetails,
      flightNumber: b.flightNumber,
      meetAndGreet: b.isMeetAndGreetService,
      meetAndGreetName: b.meetAndGreetUserName,
      boosterSeat: b.hasBoosterSeat,
      note: b.note,
      fareBreakdown: completed && b.fare.payableBreakdown.isNotEmpty
          ? b.fare.payableBreakdown
          : b.fare.estimatedBreakdown,
      fareDetails: b.fare.details,
      cardScheme: b.payment.maskedCard == null ? null : b.payment.cardScheme,
      maskedCard: b.payment.maskedCard,
      cardId: b.payment.cardId,
      paymentStatus: b.payment.paymentStatus,
      transactionStatus: b.payment.transactionStatus,
      tipStatus: b.payment.transactionStatusForTip,
      cancelledBy: b.cancellation.cancelledBy,
      refundStatus: b.cancellation.refundStatus,
      cancelledAt: b.cancellation.cancelledAt,
      cancellationReason: b.cancellation.reason,
      refundAmount: b.cancellation.refundAmount,
      refundPercentage: b.cancellation.refundPercentage,
      cancellationBreakdown: b.cancellation.breakdown,
      holdReleased: b.cancellation.voidOriginalHold,
      createdAt: b.createdAt ?? b.insertedAt,
      driver: b.driver,
      userRatingId: b.userRatingId,
      isRatingSkippedByUser: b.isRatingSkippedByUser,
      isOverdue: b.isOverdue,
      tipAmount: b.fare.tipForDriver,
      canRetryTip: b.payment.canRetryTip,
      tipFailureReason: b.payment.tipFailureReason,
      driverArrivedAt: b.driverArrivedAt,
      rideStartedAt: b.rideStartAt,
      rideEndedAt: b.rideEndAt,
      userRating: b.ratingByUser,
    );
  }

  static TripStatus _status(BookingEntity b) => statusOf(
    b.status,
    driverAccepted:
        b.dispatch.isDriverAllocated ||
        b.dispatch.driverStatus == DriverStatus.accept,
  );

  /// [trip] with a booking topic change applied: status and destination.
  static TripEntity applyLive(TripEntity trip, BookingLiveEvent event) =>
      trip.copyWith(
        status: statusOf(
          event.status,
          driverAccepted:
              (event.driverId ?? '').isNotEmpty &&
              event.driverStatus == DriverStatus.accept,
        ),
        dropOffAddress: event.destName,
        dropOffPoint: event.destLocation,
      );

  /// [trip] with a rating, skip or tip result applied. What [rating] leaves
  /// out keeps the trip's value, except the tip fields, which it always sends.
  static TripEntity applyRating(TripEntity trip, BookingRating rating) {
    final json = TripModel.fromEntity(trip).toJson();
    return TripModel.fromJson({
      ...json,
      'userRatingId': rating.userRatingId ?? trip.userRatingId,
      'isRatingSkippedByUser': rating.isRatingSkippedByUser,
      'amountPaid': rating.totalPayableAmount ?? trip.amountPaid,
      'chargedFare': rating.payableAmount ?? trip.chargedFare,
      'tipAmount': rating.tipForDriver,
      'tipStatus': rating.tipStatus?.name,
      'tipFailureReason': rating.tipFailureReason,
      'canRetryTip': rating.canRetryTip,
      if (rating.driver case final d?)
        'driver': BookingDriverModel.fromEntity(d).toJson(),
      if (rating.ratingByUser case final r?)
        'userRating': RideRatingModel.fromEntity(r).toJson(),
    });
  }

  /// The topic doesn't carry it all: a new driver (their details) or the end
  /// of the ride (final fare) needs the booking fetched once.
  static bool needsFetch(TripEntity trip, BookingLiveEvent event) =>
      event.isFinal || (event.driverId ?? '') != (trip.driver?.id ?? '');

  /// The trip status for a booking [status]; before the ride starts it
  /// depends on whether a driver accepted. A rescheduled booking was
  /// replaced, so it shows as cancelled.
  static TripStatus statusOf(
    BookingStatus? status, {
    required bool driverAccepted,
  }) => switch (status) {
    BookingStatus.completed => TripStatus.completed,
    BookingStatus.cancelled ||
    BookingStatus.rescheduled => TripStatus.cancelled,
    BookingStatus.enRoute => TripStatus.driverEnRoute,
    BookingStatus.arrived => TripStatus.driverArrived,
    BookingStatus.onTrip => TripStatus.onTrip,
    BookingStatus.scheduled || null =>
      driverAccepted ? TripStatus.driverAssigned : TripStatus.driverPending,
  };

  factory TripModel.fromEntity(TripEntity e) => TripModel(
    id: e.id,
    vehicleType: e.vehicleType,
    vehicleImageUrl: e.vehicleImageUrl,
    durationMinutes: e.durationMinutes,
    distanceMiles: e.distanceMiles,
    fare: e.fare,
    currencyCode: e.currencyCode,
    pickupAddress: e.pickupAddress,
    dropOffAddress: e.dropOffAddress,
    scheduledAt: e.scheduledAt,
    status: e.status,
    amountPaid: e.amountPaid,
    chargedFare: e.chargedFare,
    pickupPoint: e.pickupPoint,
    dropOffPoint: e.dropOffPoint,
    ticketId: e.ticketId,
    bookedHours: e.bookedHours,
    includedMiles: e.includedMiles,
    airportPickup: e.airportPickup,
    airportTerminal: e.airportTerminal,
    flightNumber: e.flightNumber,
    meetAndGreet: e.meetAndGreet,
    meetAndGreetName: e.meetAndGreetName,
    boosterSeat: e.boosterSeat,
    note: e.note,
    fareBreakdown: e.fareBreakdown,
    fareDetails: e.fareDetails,
    cardScheme: e.cardScheme,
    maskedCard: e.maskedCard,
    cardId: e.cardId,
    paymentStatus: e.paymentStatus,
    transactionStatus: e.transactionStatus,
    tipStatus: e.tipStatus,
    cancelledBy: e.cancelledBy,
    refundStatus: e.refundStatus,
    cancelledAt: e.cancelledAt,
    cancellationReason: e.cancellationReason,
    refundAmount: e.refundAmount,
    refundPercentage: e.refundPercentage,
    cancellationBreakdown: e.cancellationBreakdown,
    holdReleased: e.holdReleased,
    createdAt: e.createdAt,
    driver: e.driver,
    userRatingId: e.userRatingId,
    isRatingSkippedByUser: e.isRatingSkippedByUser,
    isOverdue: e.isOverdue,
    tipAmount: e.tipAmount,
    canRetryTip: e.canRetryTip,
    tipFailureReason: e.tipFailureReason,
    driverArrivedAt: e.driverArrivedAt,
    rideStartedAt: e.rideStartedAt,
    rideEndedAt: e.rideEndedAt,
    userRating: e.userRating,
  );

  Map<String, dynamic> toJson() => {
    'id': id,
    'vehicleType': vehicleType,
    'vehicleImageUrl': vehicleImageUrl,
    'durationMinutes': durationMinutes,
    'distanceMiles': distanceMiles,
    'fare': fare,
    'currencyCode': currencyCode,
    'pickupAddress': pickupAddress,
    'dropOffAddress': dropOffAddress,
    'scheduledAt': scheduledAt.toUtc().toIso8601String(),
    'status': status.name,
    'amountPaid': amountPaid,
    'chargedFare': chargedFare,
    'pickupPoint': pickupPoint?.toJson(),
    'dropOffPoint': dropOffPoint?.toJson(),
    'ticketId': ticketId,
    'bookedHours': bookedHours,
    'includedMiles': includedMiles,
    'airportPickup': airportPickup,
    'airportTerminal': airportTerminal,
    'flightNumber': flightNumber,
    'meetAndGreet': meetAndGreet,
    'meetAndGreetName': meetAndGreetName,
    'boosterSeat': boosterSeat,
    'note': note,
    'fareBreakdown': [
      for (final item in fareBreakdown)
        FareBreakdownItemModel.fromEntity(item).toJson(),
    ],
    'fareDetails': switch (fareDetails) {
      final d? => FareDetailsModel.fromEntity(d).toJson(),
      null => null,
    },
    'cardScheme': cardScheme?.apiValue,
    'maskedCard': maskedCard,
    'cardId': cardId,
    'paymentStatus': paymentStatus?.apiKey,
    'transactionStatus': transactionStatus?.name,
    'tipStatus': tipStatus?.name,
    'cancelledBy': cancelledBy?.name,
    'refundStatus': refundStatus?.apiKey,
    'cancelledAt': cancelledAt?.toUtc().toIso8601String(),
    'cancellationReason': cancellationReason,
    'refundAmount': refundAmount,
    'refundPercentage': refundPercentage,
    'cancellationBreakdown': switch (cancellationBreakdown) {
      final c? => CancellationBreakdownModel.fromEntity(c).toJson(),
      null => null,
    },
    'holdReleased': holdReleased,
    'createdAt': createdAt?.toUtc().toIso8601String(),
    'driver': switch (driver) {
      final d? => BookingDriverModel.fromEntity(d).toJson(),
      null => null,
    },
    'userRatingId': userRatingId,
    'isRatingSkippedByUser': isRatingSkippedByUser,
    'isOverdue': isOverdue,
    'tipAmount': tipAmount,
    'canRetryTip': canRetryTip,
    'tipFailureReason': tipFailureReason,
    'driverArrivedAt': driverArrivedAt?.toUtc().toIso8601String(),
    'rideStartedAt': rideStartedAt?.toUtc().toIso8601String(),
    'rideEndedAt': rideEndedAt?.toUtc().toIso8601String(),
    'userRating': switch (userRating) {
      final r? => RideRatingModel.fromEntity(r).toJson(),
      null => null,
    },
  };
}
