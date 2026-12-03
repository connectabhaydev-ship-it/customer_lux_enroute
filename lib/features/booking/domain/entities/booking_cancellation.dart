import 'package:equatable/equatable.dart';
import 'package:meta/meta.dart';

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
  });

  final DateTime? cancelledAt;
  final String? cancelledById;

  /// Role that cancelled (`user`, `driver`, `admin`); the API doc lists no
  /// values.
  final String? cancelledBy;
  final String? cancelledByName;
  final String? reason;

  /// e.g. `noRefund`; the API doc lists no values.
  final String? refundStatus;
  final num? refundPercentage;
  final num? refundAmount;
  final num? chargesPercentage;
  final num? charges;

  /// Whether the fare hold on the card was released instead of captured.
  final bool voidOriginalHold;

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
  ];
}
