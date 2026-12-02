import '../../injection_container.dart';
import 'presentation/bloc/trip_history_cubit.dart';

/// Registers the trip history feature.
void injectTripHistory() {
  getIt.registerFactory(TripHistoryCubit.new);
}
