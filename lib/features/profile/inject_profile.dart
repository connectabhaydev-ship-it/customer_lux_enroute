import '../../injection_container.dart';
import 'presentation/bloc/payment_methods_cubit.dart';
import 'presentation/bloc/profile_cubit.dart';

/// Registers the profile feature.
void injectProfile() {
  getIt
    ..registerFactory(() => ProfileCubit(authUseCase: getIt()))
    ..registerFactory(PaymentMethodsCubit.new);
}
