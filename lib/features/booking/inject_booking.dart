import '../../injection_container.dart';
import 'data/data_sources/remote/booking_remote_data_source.dart';
import 'data/repositories/booking_repository_impl.dart';
import 'domain/repositories/booking_repository.dart';
import 'domain/use_cases/booking_use_case.dart';
import 'presentation/bloc/booking_request_cubit.dart';
import 'presentation/bloc/choose_location_cubit.dart';
import 'presentation/bloc/choose_on_map_cubit.dart';
import 'presentation/bloc/choose_vehicle_cubit.dart';
import 'presentation/bloc/pickup_date_time_cubit.dart';
import 'presentation/bloc/ride_summary_cubit.dart';

/// Registers the booking feature.
void injectBooking() {
  getIt
    ..registerLazySingleton<BookingRemoteDataSource>(
      () => BookingRemoteDataSourceImpl(getIt()),
    )
    ..registerLazySingleton<BookingRepository>(
      () => BookingRepositoryImpl(getIt()),
    )
    ..registerLazySingleton(() => BookingUseCase(getIt()))
    ..registerFactory(
      () => BookingRequestCubit(locationService: getIt(), mapsService: getIt()),
    )
    ..registerFactory(() => ChooseLocationCubit(mapsService: getIt()))
    ..registerFactory(
      () => ChooseOnMapCubit(locationService: getIt(), mapsService: getIt()),
    )
    ..registerFactory(() => ChooseVehicleCubit(bookingUseCase: getIt()))
    ..registerFactory(
      () => RideSummaryCubit(
        bookingUseCase: getIt(),
        cardUseCase: getIt(),
        authUseCase: getIt(),
      ),
    )
    ..registerFactory(() => PickupDateTimeCubit(bookingUseCase: getIt()));
}
