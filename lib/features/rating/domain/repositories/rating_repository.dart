import 'package:dartz/dartz.dart';

import '../../../booking/domain/entities/booking_entity.dart';
import '../entities/rate_driver_params.dart';
import '../entities/rating_question.dart';

abstract class RatingRepository {
  Future<Either<Exception, List<RatingQuestion>>> getQuestions();

  /// The rated (or skipped) booking the server returns, and its readable
  /// message (`''` for a plain "Success"). [booking] is null when the
  /// response carries none.
  Future<Either<Exception, ({BookingEntity? booking, String message})>>
  rateDriver(RateDriverParams params);
}
