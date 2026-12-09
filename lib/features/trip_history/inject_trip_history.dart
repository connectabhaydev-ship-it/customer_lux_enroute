import '../../injection_container.dart';
import 'presentation/bloc/cancel_trip_cubit.dart';
import 'presentation/bloc/driver_location_cubit.dart';
import 'presentation/bloc/trip_details_cubit.dart';
import 'presentation/bloc/trip_history_cubit.dart';
import 'presentation/bloc/trip_route_cubit.dart';

/// Registers the trip history feature.
void injectTripHistory() {
  getIt
    ..registerFactory(
      () => TripHistoryCubit(
        bookingUseCase: getIt(),
        bookingUpdates: getIt(),
        rideTracking: getIt(),
      ),
    )
    ..registerFactory(
      () => CancelTripCubit(bookingUseCase: getIt(), bookingUpdates: getIt()),
    )
    // param1: the trip id (cached and kept live per trip).
    ..registerFactoryParam<TripDetailsCubit, String, void>(
      (tripId, _) => TripDetailsCubit(
        tripId: tripId,
        bookingUpdates: getIt(),
        rideTracking: getIt(),
      ),
    )
    ..registerFactory(() => DriverLocationCubit(rideTracking: getIt()))
    // param1: the trip id (route cached per trip).
    ..registerFactoryParam<TripRouteCubit, String, void>(
      (tripId, _) => TripRouteCubit(tripId: tripId, mapsService: getIt()),
    );
}
