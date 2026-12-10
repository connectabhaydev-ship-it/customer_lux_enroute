import 'package:dartz/dartz.dart';

import '../entities/rate_driver_params.dart';
import '../entities/rating_question.dart';
import '../repositories/rating_repository.dart';

class RatingUseCase {
  RatingUseCase(this._repository);

  final RatingRepository _repository;

  Future<Either<Exception, List<RatingQuestion>>> getQuestions() =>
      _repository.getQuestions();

  /// Rates the driver (stars, remarks, questions, tip).
  Future<Either<Exception, String>> rateDriver(RateDriverParams params) =>
      _repository.rateDriver(params);

  /// Skips rating the driver of [bookingId].
  Future<Either<Exception, String>> skipRating(String bookingId) =>
      _repository.rateDriver(RateDriverParams.skip(bookingId));
}
