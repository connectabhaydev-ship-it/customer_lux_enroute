import 'package:dartz/dartz.dart';

import '../entities/rate_driver_params.dart';
import '../entities/rating_question.dart';

abstract class RatingRepository {
  Future<Either<Exception, List<RatingQuestion>>> getQuestions();

  /// The server's readable message (`''` for a plain "Success").
  Future<Either<Exception, String>> rateDriver(RateDriverParams params);
}
