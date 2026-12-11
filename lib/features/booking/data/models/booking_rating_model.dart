import 'package:meta/meta.dart';

import '../../../../core/enums/enums.dart';
import '../../../../core/utils/json_utils.dart';
import '../../../rating/data/models/ride_rating_model.dart';
import '../../domain/entities/booking_rating.dart';
import 'booking_driver_model.dart';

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
    super.driver,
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
      driver: BookingDriverModel.fromJson(json['driverDetails']),
      ratingByUser: RideRatingModel.fromJson(json['ratingByUser']),
    );
  }
}
