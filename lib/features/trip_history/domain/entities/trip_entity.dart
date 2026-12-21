import 'package:equatable/equatable.dart';
import 'package:meta/meta.dart';

import '../../../../core/enums/enums.dart';
import '../../../../core/services/location_service/geo_point.dart';
import '../../../booking/domain/entities/booking_driver.dart';
import '../../../booking/domain/entities/cancellation_breakdown.dart';
import '../../../booking/domain/entities/fare_breakdown_item.dart';
import '../../../booking/domain/entities/fare_breakdown_mixin.dart';
import '../../../booking/domain/entities/fare_details.dart';
import '../../../rating/domain/entities/ride_rating.dart';

/// A booked trip as shown in Trip History.
@immutable
class TripEntity extends Equatable with FareBreakdownMixin {
  const TripEntity({
    required this.id,
    required this.vehicleType,
    required this.durationMinutes,
    required this.distanceMiles,
    required this.fare,
    required this.currencyCode,
    required this.pickupAddress,
    required this.dropOffAddress,
    required this.scheduledAt,
    required this.status,
    this.vehicleImageUrl,
    this.amountPaid,
    this.chargedFare,
    this.pickupPoint,
    this.dropOffPoint,
    this.ticketId,
    this.bookedHours,
    this.includedMiles,
    this.airportPickup = false,
    this.airportTerminal,
    this.flightNumber,
    this.meetAndGreet = false,
    this.meetAndGreetName,
    this.boosterSeat = false,
    this.note,
    this.fareBreakdown = const [],
    this.fareDetails,
    this.cardScheme,
    this.maskedCard,
    this.cardId,
    this.paymentStatus,
    this.transactionStatus,
    this.tipStatus,
    this.cancelledBy,
    this.refundStatus,
    this.cancelledAt,
    this.cancellationReason,
    this.refundAmount,
    this.refundPercentage,
    this.cancellationBreakdown,
    this.holdReleased = false,
    this.createdAt,
    this.driver,
    this.userRatingId,
    this.isRatingSkippedByUser = false,
    this.isOverdue = false,
    this.tipAmount,
    this.canRetryTip = false,
    this.tipFailureReason,
    this.driverArrivedAt,
    this.rideStartedAt,
    this.rideEndedAt,
    this.userRating,
  });

  final String id;

  /// Vehicle class name from the API ("Sedan").
  final String vehicleType;
  final String? vehicleImageUrl;
  final int durationMinutes;
  final double distanceMiles;
  final num fare;

  /// ISO 4217 code, e.g. `USD`.
  final String currencyCode;
  final String pickupAddress;
  final String dropOffAddress;

  /// Pickup time (local).
  final DateTime scheduledAt;
  final TripStatus status;

  /// What the rider was charged (completed trips), with the tip once that is
  /// paid; null until paid.
  final num? amountPaid;

  /// [amountPaid] without the tip (`payableAmount`, completed trips).
  final num? chargedFare;

  /// The tip was charged (it is part of [amountPaid]).
  bool get isTipPaid =>
      tipStatus == TipStatus.completed && (tipAmount ?? 0) > 0;

  /// Map pins (drop-off absent on hourly rides).
  final GeoPoint? pickupPoint;
  final GeoPoint? dropOffPoint;

  /// Short booking code shown to riders and support (`61K6XKAZ`).
  final String? ticketId;

  /// Hourly rides: hours booked.
  final num? bookedHours;

  /// Hourly rides: miles included for [bookedHours] (display only).
  final num? includedMiles;

  /// Airport pickup extras.
  final bool airportPickup;
  final String? airportTerminal;
  final String? flightNumber;
  final bool meetAndGreet;

  /// Name on the meet & greet sign.
  final String? meetAndGreetName;
  final bool boosterSeat;
  final String? note;

  /// `amountBreakdown` lines: charged ones on a completed ride, else the
  /// estimate's.
  final List<FareBreakdownItem> fareBreakdown;

  /// The itemised fare (`fareBreakdown`); null when not sent.
  @override
  final FareDetails? fareDetails;

  @override
  List<FareBreakdownItem> get fareItems => fareBreakdown;

  @override
  num get fareAmount => chargedFare ?? amountPaid ?? fare;

  /// The card the ride is paid with; null when unknown.
  final CardScheme? cardScheme;
  final String? maskedCard;

  /// Its saved-card id (preselected when a failed tip is retried).
  final String? cardId;

  /// The card hold (upcoming trips). Each status is null when unknown.
  final PaymentStatus? paymentStatus;

  /// Whether the fare (completed) or cancellation fee (cancelled) is settled.
  final TransactionStatus? transactionStatus;
  final TipStatus? tipStatus;

  /// Cancelled trips: who cancelled, the refund and any fee charged.
  final CancelledBy? cancelledBy;
  final RefundStatus? refundStatus;
  final DateTime? cancelledAt;
  final String? cancellationReason;

  /// Amount returned to the card and its share of the fare.
  final num? refundAmount;
  final num? refundPercentage;

  /// The fee bill; null when not cancelled. Its `amount` is what was
  /// charged (0 for a free cancellation).
  final CancellationBreakdown? cancellationBreakdown;

  /// Whether the fare hold on the card was released instead of captured.
  final bool holdReleased;

  /// When the trip was booked (`creationDate`, "Booked On").
  final DateTime? createdAt;

  /// The assigned driver (`driverDetails`); null until one is assigned.
  final BookingDriver? driver;

  /// The rider's rating of the driver (`userRatingId`); null until rated.
  final String? userRatingId;

  /// The rider skipped rating the driver.
  final bool isRatingSkippedByUser;

  /// The API's `isOverdue`: still scheduled 15+ minutes after pickup.
  final bool isOverdue;

  /// The tip the rider chose (`tipForDriver`); [tipStatus] says whether it
  /// was charged.
  final num? tipAmount;

  /// Whether the failed tip can be charged again, and why it failed.
  final bool canRetryTip;
  final String? tipFailureReason;

  /// When the driver reached the pickup and the ride started and ended;
  /// null until then.
  final DateTime? driverArrivedAt;
  final DateTime? rideStartedAt;
  final DateTime? rideEndedAt;

  /// The rider's rating of the driver (`ratingByUser`); null until rated.
  final RideRating? userRating;

  /// Completed and neither rated nor skipped: Rate Driver can open.
  bool get canRateDriver =>
      status == TripStatus.completed &&
      (userRatingId ?? '').isEmpty &&
      !isRatingSkippedByUser;

  /// Shows the "Overdue" chip: overdue and the ride hasn't started (a live
  /// update may have moved it on since the API said so).
  bool get showsOverdue =>
      isOverdue &&
      (status == TripStatus.driverPending ||
          status == TripStatus.driverAssigned);

  /// Booked by the hour: the driver can go anywhere after the pickup.
  bool get isHourly => bookedHours != null;

  /// The refund of a cancelled trip: from [cancellationBreakdown] (the
  /// booking's own fields are wrong on older bookings), else the booking's
  /// (a trip cached before the bill existed).
  num? get refundedAmount =>
      cancellationBreakdown?.refundAmount ?? refundAmount;
  num? get refundedPercentage =>
      cancellationBreakdown?.refundPercentage ?? refundPercentage;

  /// A copy with a new [status] (e.g. after cancelling) or drop-off (the
  /// destination changed during the ride).
  TripEntity copyWith({
    TripStatus? status,
    String? dropOffAddress,
    GeoPoint? dropOffPoint,
  }) => TripEntity(
    id: id,
    vehicleType: vehicleType,
    vehicleImageUrl: vehicleImageUrl,
    durationMinutes: durationMinutes,
    distanceMiles: distanceMiles,
    fare: fare,
    currencyCode: currencyCode,
    pickupAddress: pickupAddress,
    dropOffAddress: dropOffAddress ?? this.dropOffAddress,
    scheduledAt: scheduledAt,
    status: status ?? this.status,
    amountPaid: amountPaid,
    chargedFare: chargedFare,
    pickupPoint: pickupPoint,
    dropOffPoint: dropOffPoint ?? this.dropOffPoint,
    ticketId: ticketId,
    bookedHours: bookedHours,
    includedMiles: includedMiles,
    airportPickup: airportPickup,
    airportTerminal: airportTerminal,
    flightNumber: flightNumber,
    meetAndGreet: meetAndGreet,
    meetAndGreetName: meetAndGreetName,
    boosterSeat: boosterSeat,
    note: note,
    fareBreakdown: fareBreakdown,
    fareDetails: fareDetails,
    cardScheme: cardScheme,
    maskedCard: maskedCard,
    cardId: cardId,
    paymentStatus: paymentStatus,
    transactionStatus: transactionStatus,
    tipStatus: tipStatus,
    cancelledBy: cancelledBy,
    refundStatus: refundStatus,
    cancelledAt: cancelledAt,
    cancellationReason: cancellationReason,
    refundAmount: refundAmount,
    refundPercentage: refundPercentage,
    cancellationBreakdown: cancellationBreakdown,
    holdReleased: holdReleased,
    createdAt: createdAt,
    driver: driver,
    userRatingId: userRatingId,
    isRatingSkippedByUser: isRatingSkippedByUser,
    isOverdue: isOverdue,
    tipAmount: tipAmount,
    canRetryTip: canRetryTip,
    tipFailureReason: tipFailureReason,
    driverArrivedAt: driverArrivedAt,
    rideStartedAt: rideStartedAt,
    rideEndedAt: rideEndedAt,
    userRating: userRating,
  );

  @override
  List<Object?> get props => [
    id,
    vehicleType,
    vehicleImageUrl,
    durationMinutes,
    distanceMiles,
    fare,
    currencyCode,
    pickupAddress,
    dropOffAddress,
    scheduledAt,
    status,
    amountPaid,
    chargedFare,
    pickupPoint,
    dropOffPoint,
    ticketId,
    bookedHours,
    includedMiles,
    airportPickup,
    airportTerminal,
    flightNumber,
    meetAndGreet,
    meetAndGreetName,
    boosterSeat,
    note,
    fareBreakdown,
    fareDetails,
    cardScheme,
    maskedCard,
    cardId,
    paymentStatus,
    transactionStatus,
    tipStatus,
    cancelledBy,
    refundStatus,
    cancelledAt,
    cancellationReason,
    refundAmount,
    refundPercentage,
    cancellationBreakdown,
    holdReleased,
    createdAt,
    driver,
    userRatingId,
    isRatingSkippedByUser,
    isOverdue,
    tipAmount,
    canRetryTip,
    tipFailureReason,
    driverArrivedAt,
    rideStartedAt,
    rideEndedAt,
    userRating,
  ];
}
