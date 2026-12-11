import '../../injection_container.dart';
import 'data/data_sources/remote/rating_remote_data_source.dart';
import 'data/repositories/rating_repository_impl.dart';
import 'domain/repositories/rating_repository.dart';
import 'domain/use_cases/rating_use_case.dart';
import 'presentation/bloc/rate_driver_cubit.dart';
import 'presentation/bloc/rating_questions_cubit.dart';
import 'presentation/bloc/retry_tip_cubit.dart';

/// Registers the rating feature (the rider rates the driver).
void injectRating() {
  getIt
    ..registerLazySingleton<RatingRemoteDataSource>(
      () => RatingRemoteDataSourceImpl(getIt()),
    )
    ..registerLazySingleton<RatingRepository>(
      () => RatingRepositoryImpl(getIt()),
    )
    ..registerLazySingleton(() => RatingUseCase(getIt()))
    ..registerFactory(() => RatingQuestionsCubit(ratingUseCase: getIt()))
    // param1: the booking id.
    ..registerFactoryParam<RateDriverCubit, String, void>(
      (bookingId, _) => RateDriverCubit(
        bookingId: bookingId,
        ratingUseCase: getIt(),
        bookingUpdates: getIt(),
      ),
    )
    // param1: the booking id.
    ..registerFactoryParam<RetryTipCubit, String, void>(
      (bookingId, _) => RetryTipCubit(
        bookingId: bookingId,
        ratingUseCase: getIt(),
        bookingUpdates: getIt(),
      ),
    );
}
