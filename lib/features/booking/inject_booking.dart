import '../../injection_container.dart';
import 'presentation/bloc/booking_request_cubit.dart';
import 'presentation/bloc/choose_location_cubit.dart';
import 'presentation/bloc/choose_on_map_cubit.dart';
import 'presentation/bloc/choose_vehicle_cubit.dart';
import 'presentation/bloc/pickup_date_time_cubit.dart';

/// Registers the booking feature.
void injectBooking() {
  getIt
    ..registerFactory(
      () => BookingRequestCubit(locationService: getIt(), mapsService: getIt()),
    )
    ..registerFactory(() => ChooseLocationCubit(mapsService: getIt()))
    ..registerFactory(
      () => ChooseOnMapCubit(locationService: getIt(), mapsService: getIt()),
    )
    ..registerFactory(ChooseVehicleCubit.new)
    ..registerFactory(PickupDateTimeCubit.new);
}
