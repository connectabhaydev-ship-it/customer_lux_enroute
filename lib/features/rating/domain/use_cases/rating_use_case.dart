import 'package:dartz/dartz.dart';

import '../../../booking/domain/entities/booking_rating.dart';
import '../entities/rate_driver_params.dart';
import '../entities/rating_question.dart';
import '../entities/retry_tip_params.dart';
import '../repositories/rating_repository.dart';

class RatingUseCase {
  RatingUseCase(this._repository);

  final RatingRepository _repository;

  Future<Either<Exception, List<RatingQuestion>>> getQuestions() =>
      _repository.getQuestions();

  /// Rates the driver (stars, remarks, questions, tip).
  Future<Either<Exception, ({BookingRating? rating, String message})>>
  rateDriver(RateDriverParams params) => _repository.rateDriver(params);

  /// Skips rating the driver of [bookingId].
  Future<Either<Exception, ({BookingRating? rating, String message})>>
  skipRating(String bookingId) =>
      _repository.rateDriver(RateDriverParams.skip(bookingId));

  /// Charges the failed tip of a booking again.
  Future<Either<Exception, ({BookingRating? rating, String message})>> retryTip(
    RetryTipParams params,
  ) => _repository.retryTip(params);
}
