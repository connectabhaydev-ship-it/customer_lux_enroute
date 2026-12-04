import 'package:equatable/equatable.dart';
import 'package:meta/meta.dart';

import '../../../../core/enums/enums.dart';
import '../../../../core/localization/l10n/app_localizations.dart';
import '../../../../core/services/location_service/geo_point.dart';
import '../../../booking/domain/entities/fare_breakdown_item.dart';
import '../../../booking/domain/entities/fare_breakdown_mixin.dart';
import '../../../booking/domain/entities/fare_details.dart';

/// A booked trip as shown in Trip History.
@immutable
class TripEntity extends Equatable with FareBreakdownMixin {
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
    this.ticketId,
    this.bookedHours,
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
    this.paymentStatus,
    this.transactionStatus,
    this.tipStatus,
    this.cancelledBy,
    this.refundStatus,
    this.cancellationCharges,
    this.cancelledAt,
    this.cancellationReason,
    this.refundAmount,
    this.refundPercentage,
    this.cancellationChargesPercentage,
    this.holdReleased = false,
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

  /// Short booking code shown to riders and support (`61K6XKAZ`).
  final String? ticketId;

  /// Hourly rides: hours booked.
  final int? bookedHours;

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
  num get fareAmount => amountPaid ?? fare;

  /// The card the ride is paid with; null when unknown.
  final CardScheme? cardScheme;
  final String? maskedCard;

  /// The card hold (upcoming trips). Each status is null when unknown.
  final PaymentStatus? paymentStatus;

  /// Whether the fare (completed) or cancellation fee (cancelled) is settled.
  final TransactionStatus? transactionStatus;
  final TipStatus? tipStatus;

  /// Cancelled trips: who cancelled, the refund and any fee charged.
  final CancelledBy? cancelledBy;
  final RefundStatus? refundStatus;
  final num? cancellationCharges;
  final DateTime? cancelledAt;
  final String? cancellationReason;

  /// Amount returned to the card and its share of the fare.
  final num? refundAmount;
  final num? refundPercentage;

  /// The fee's share of the fare.
  final num? cancellationChargesPercentage;

  /// Whether the fare hold on the card was released instead of captured.
  final bool holdReleased;

  /// Whether any booking choice (hours, airport, extras) applies.
  bool get hasExtras => bookedHours != null || airportPickup || boosterSeat;

  bool get _isCancelled => status == TripStatus.cancelled;

  /// The ride's fare ("Fare Breakdown"). A cancelled trip's `fareBreakdown`
  /// is the cancellation bill, so its fare comes from the booked
  /// (`amountBreakdown`) lines instead; the fee shows on its own.
  FareBreakdownMixin get rideFare => _isCancelled
      ? LineItemFare(
          fareItems: [
            for (final item in fareBreakdown)
              if (item.type != FareComponentType.cancellationCharges) item,
          ],
          fareAmount: fare,
        )
      : this;

  /// A cancelled trip's fee: the server's bill line, else one built from
  /// `cancellationCharges`. Null when nothing was charged.
  FareCharge? cancellationFee(AppLocalizations l10n) {
    if (!_isCancelled) return null;
    const type = FareComponentType.cancellationCharges;
    final line =
        fareCharges(l10n).where((c) => c.key == type.name).firstOrNull ??
        FareCharge(
          key: type.name,
          label: type.label(l10n),
          amount: cancellationCharges ?? 0,
          percentage: cancellationChargesPercentage,
        );
    return line.amount > 0 ? line : null;
  }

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
    ticketId: ticketId,
    bookedHours: bookedHours,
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
    paymentStatus: paymentStatus,
    transactionStatus: transactionStatus,
    tipStatus: tipStatus,
    cancelledBy: cancelledBy,
    refundStatus: refundStatus,
    cancellationCharges: cancellationCharges,
    cancelledAt: cancelledAt,
    cancellationReason: cancellationReason,
    refundAmount: refundAmount,
    refundPercentage: refundPercentage,
    cancellationChargesPercentage: cancellationChargesPercentage,
    holdReleased: holdReleased,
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
    ticketId,
    bookedHours,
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
    paymentStatus,
    transactionStatus,
    tipStatus,
    cancelledBy,
    refundStatus,
    cancellationCharges,
    cancelledAt,
    cancellationReason,
    refundAmount,
    refundPercentage,
    cancellationChargesPercentage,
    holdReleased,
  ];
}
