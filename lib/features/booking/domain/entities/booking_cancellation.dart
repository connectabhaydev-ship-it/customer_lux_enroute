import 'package:equatable/equatable.dart';
import 'package:meta/meta.dart';

import '../../../../core/enums/enums.dart';
import 'cancellation_breakdown.dart';

/// Who cancelled a booking, when, and the refund / charges that followed.
/// All empty until it is cancelled.
@immutable
class BookingCancellation extends Equatable {
  const BookingCancellation({
    this.cancelledAt,
    this.cancelledById,
    this.cancelledBy,
    this.cancelledByName,
    this.reason,
    this.refundStatus,
    this.refundPercentage,
    this.refundAmount,
    this.chargesPercentage,
    this.charges,
    this.voidOriginalHold = false,
    this.breakdown,
  });

  final DateTime? cancelledAt;
  final String? cancelledById;

  /// Null until cancelled (the API sends `""`) or when unknown.
  final CancelledBy? cancelledBy;
  final String? cancelledByName;
  final String? reason;

  /// Null when unknown.
  final RefundStatus? refundStatus;
  final num? refundPercentage;
  final num? refundAmount;

  /// Older fee fields; [breakdown] is the reliable one
  /// (`chargesPercentage` was wrong for hourly bookings).
  final num? chargesPercentage;
  final num? charges;

  /// Whether the fare hold on the card was released instead of captured.
  final bool voidOriginalHold;

  /// The fee bill (`cancellationBreakdown`); null when not cancelled.
  final CancellationBreakdown? breakdown;

  @override
  List<Object?> get props => [
    cancelledAt,
    cancelledById,
    cancelledBy,
    cancelledByName,
    reason,
    refundStatus,
    refundPercentage,
    refundAmount,
    chargesPercentage,
    charges,
    voidOriginalHold,
    breakdown,
  ];
}
