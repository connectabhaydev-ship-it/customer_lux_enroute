import '../../injection_container.dart';
import 'presentation/bloc/home_cubit.dart';

/// Registers the home feature.
void injectHome() {
  getIt.registerFactory(
    () => HomeCubit(
      authUseCase: getIt(),
      locationService: getIt(),
      bookingUseCase: getIt(),
      mapsService: getIt(),
    ),
  );
}
