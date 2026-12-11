import 'package:equatable/equatable.dart';
import 'package:meta/meta.dart';

import '../../../../core/enums/enums.dart';

/// What changes on a booking when the rider rates, skips or retries a tip
/// (`data` of `POST /api/rating/user` and `/api/rating/user/tip`): not a whole
/// booking, so it is applied to the trip on screen.
@immutable
class BookingRating extends Equatable {
  const BookingRating({
    required this.bookingId,
    this.userRatingId,
    this.isRatingSkippedByUser = false,
    this.payableAmount,
    this.totalPayableAmount,
    this.tipForDriver,
    this.isTipIncluded = false,
    this.tipStatus,
    this.tipFailureReason,
    this.canRetryTip = false,
    this.driverDetails = const {},
    this.ratingByUser = const {},
  });

  final String bookingId;
  final String? userRatingId;
  final bool isRatingSkippedByUser;

  /// The ride's fare, and with the tip added once that is paid.
  final num? payableAmount;
  final num? totalPayableAmount;
  final num? tipForDriver;
  final bool isTipIncluded;

  /// `transactionStatusForTip`.
  final TipStatus? tipStatus;
  final String? tipFailureReason;
  final bool canRetryTip;

  /// Same shape as on the booking.
  final Map<String, dynamic> driverDetails;
  final Map<String, dynamic> ratingByUser;

  @override
  List<Object?> get props => [
    bookingId,
    userRatingId,
    isRatingSkippedByUser,
    payableAmount,
    totalPayableAmount,
    tipForDriver,
    isTipIncluded,
    tipStatus,
    tipFailureReason,
    canRetryTip,
    driverDetails,
    ratingByUser,
  ];
}
