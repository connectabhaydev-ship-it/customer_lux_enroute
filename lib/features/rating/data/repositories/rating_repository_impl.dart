import 'package:dartz/dartz.dart';

import '../../../../core/network/network.dart';
import '../../../booking/domain/entities/booking_entity.dart';
import '../../domain/entities/rate_driver_params.dart';
import '../../domain/entities/rating_question.dart';
import '../../domain/repositories/rating_repository.dart';
import '../data_sources/remote/rating_remote_data_source.dart';

class RatingRepositoryImpl implements RatingRepository {
  RatingRepositoryImpl(this._remote);

  final RatingRemoteDataSource _remote;

  @override
  Future<Either<Exception, List<RatingQuestion>>> getQuestions() =>
      guardCall(_remote.getQuestions);

  @override
  Future<Either<Exception, ({BookingEntity? booking, String message})>>
  rateDriver(RateDriverParams params) =>
      guardCall(() => _remote.rateDriver(params));
}
