import 'package:meta/meta.dart';

import '../../../../core/enums/enums.dart';
import '../../../../core/utils/json_utils.dart';
import '../../domain/entities/booking_rating.dart';

/// JSON mapping for [BookingRating].
@immutable
class BookingRatingModel extends BookingRating {
  const BookingRatingModel({
    required super.bookingId,
    super.userRatingId,
    super.isRatingSkippedByUser,
    super.payableAmount,
    super.totalPayableAmount,
    super.tipForDriver,
    super.isTipIncluded,
    super.tipStatus,
    super.tipFailureReason,
    super.canRetryTip,
    super.driverDetails,
    super.ratingByUser,
  });

  /// Null unless [value] is an object with a `bookingId`.
  static BookingRatingModel? fromJson(Object? value) {
    final json = JsonUtils.toMap(value);
    final bookingId = JsonUtils.toText(json?['bookingId']);
    if (json == null || bookingId == null) return null;
    return BookingRatingModel(
      bookingId: bookingId,
      userRatingId: JsonUtils.toText(json['userRatingId']),
      isRatingSkippedByUser: JsonUtils.toBool(json['isRatingSkippedByUser']),
      payableAmount: JsonUtils.toNum(json['payableAmount']),
      totalPayableAmount: JsonUtils.toNum(json['totalPayableAmount']),
      tipForDriver: JsonUtils.toNum(json['tipForDriver']),
      isTipIncluded: JsonUtils.toBool(json['isTipIncluded']),
      tipStatus: TipStatus.fromApi(json['transactionStatusForTip'] as String?),
      tipFailureReason: JsonUtils.toText(json['tipFailureReason']),
      canRetryTip: JsonUtils.toBool(json['canRetryTip']),
      driverDetails: JsonUtils.toMap(json['driverDetails']) ?? const {},
      ratingByUser: JsonUtils.toMap(json['ratingByUser']) ?? const {},
    );
  }
}
