import '../../injection_container.dart';
import 'data/data_sources/local/booking_local_data_source.dart';
import 'data/data_sources/realtime/ride_tracking_realtime_data_source.dart';
import 'data/data_sources/remote/booking_remote_data_source.dart';
import 'data/repositories/booking_repository_impl.dart';
import 'data/repositories/booking_updates_repository_impl.dart';
import 'data/repositories/ride_tracking_repository_impl.dart';
import 'domain/repositories/booking_repository.dart';
import 'domain/repositories/booking_updates_repository.dart';
import 'domain/repositories/ride_tracking_repository.dart';
import 'domain/use_cases/booking_updates_use_case.dart';
import 'domain/use_cases/booking_use_case.dart';
import 'domain/use_cases/ride_tracking_use_case.dart';
import 'presentation/args/ride_summary_args.dart';
import 'presentation/bloc/booking_request_cubit.dart';
import 'presentation/bloc/choose_location_cubit.dart';
import 'presentation/bloc/choose_on_map_cubit.dart';
import 'presentation/bloc/choose_vehicle_cubit.dart';
import 'presentation/bloc/hourly_settings_cubit.dart';
import 'presentation/bloc/pickup_date_time_cubit.dart';
import 'presentation/bloc/ride_estimate_cubit.dart';
import 'presentation/bloc/ride_summary_cubit.dart';
import 'presentation/bloc/ride_trip_cubit.dart';

/// Registers the booking feature.
void injectBooking() {
  getIt
    ..registerLazySingleton<BookingRemoteDataSource>(
      () => BookingRemoteDataSourceImpl(getIt()),
    )
    ..registerLazySingleton<BookingLocalDataSource>(
      () => BookingLocalDataSourceImpl(getIt()),
      dispose: (source) => source.dispose(),
    )
    ..registerLazySingleton<BookingRepository>(
      () => BookingRepositoryImpl(getIt(), getIt()),
    )
    ..registerLazySingleton(() => BookingUseCase(getIt()))
    // One instance: every screen showing a booking shares its fetches.
    ..registerLazySingleton<BookingUpdatesRepository>(
      () => BookingUpdatesRepositoryImpl(getIt(), getIt(), getIt()),
      dispose: (repo) => (repo as BookingUpdatesRepositoryImpl).dispose(),
    )
    ..registerLazySingleton(() => BookingUpdatesUseCase(getIt()))
    ..registerLazySingleton<RideTrackingRealtimeDataSource>(
      () => RideTrackingRealtimeDataSourceImpl(getIt()),
    )
    ..registerLazySingleton<RideTrackingRepository>(
      () => RideTrackingRepositoryImpl(getIt()),
    )
    ..registerLazySingleton(() => RideTrackingUseCase(getIt()))
    ..registerFactory(
      () => BookingRequestCubit(locationService: getIt(), mapsService: getIt()),
    )
    ..registerFactory(
      () => ChooseLocationCubit(mapsService: getIt(), bookingUseCase: getIt()),
    )
    ..registerFactory(
      () => ChooseOnMapCubit(locationService: getIt(), mapsService: getIt()),
    )
    ..registerFactory(() => ChooseVehicleCubit(bookingUseCase: getIt()))
    ..registerFactory(() => HourlySettingsCubit(bookingUseCase: getIt()))
    ..registerFactory(
      () => RideSummaryCubit(
        bookingUseCase: getIt(),
        bookingUpdates: getIt(),
        cardUseCase: getIt(),
        authUseCase: getIt(),
      ),
    )
    ..registerFactoryParam<RideTripCubit, RideSummaryArgs, void>(
      (args, _) => RideTripCubit(
        draft: args.draft,
        vehicle: args.vehicle,
        bookingUseCase: getIt(),
      ),
    )
    ..registerFactory(() => RideEstimateCubit(mapsService: getIt()))
    ..registerFactory(() => PickupDateTimeCubit(bookingUseCase: getIt()));
}
