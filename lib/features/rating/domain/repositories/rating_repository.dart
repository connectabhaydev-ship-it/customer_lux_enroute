import 'package:dartz/dartz.dart';

import '../../../booking/domain/entities/booking_rating.dart';
import '../entities/rate_driver_params.dart';
import '../entities/rating_question.dart';
import '../entities/retry_tip_params.dart';

abstract class RatingRepository {
  Future<Either<Exception, List<RatingQuestion>>> getQuestions();

  /// What the rating (or skip) changed on the booking, and the server's
  /// readable message (`''` for a plain "Success"). `rating` is null when the
  /// response carries none.
  Future<Either<Exception, ({BookingRating? rating, String message})>>
  rateDriver(RateDriverParams params);

  /// Charges a failed tip again; same result as [rateDriver]. A declined
  /// charge is a result too (its `tipStatus` isn't completed).
  Future<Either<Exception, ({BookingRating? rating, String message})>> retryTip(
    RetryTipParams params,
  );
}
