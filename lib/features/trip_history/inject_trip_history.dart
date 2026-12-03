import '../../injection_container.dart';
import 'presentation/bloc/cancel_trip_cubit.dart';
import 'presentation/bloc/trip_history_cubit.dart';
import 'presentation/bloc/trip_route_cubit.dart';

/// Registers the trip history feature.
void injectTripHistory() {
  getIt
    ..registerFactory(() => TripHistoryCubit(bookingUseCase: getIt()))
    ..registerFactory(() => CancelTripCubit(bookingUseCase: getIt()))
    // param1: the trip id (route cached per trip).
    ..registerFactoryParam<TripRouteCubit, String, void>(
      (tripId, _) => TripRouteCubit(tripId: tripId, mapsService: getIt()),
    );
}
