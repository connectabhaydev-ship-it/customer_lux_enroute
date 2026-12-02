import 'package:customer_lux_enroute/config/env/env.dart';
import 'package:customer_lux_enroute/core/design_system/design_system.dart';
import 'package:customer_lux_enroute/core/localization/localization.dart';
import 'package:customer_lux_enroute/core/services/services.dart';
import 'package:customer_lux_enroute/features/auth/domain/entities/user_entity.dart';
import 'package:customer_lux_enroute/features/auth/domain/repositories/auth_repository.dart';
import 'package:customer_lux_enroute/features/auth/domain/use_cases/auth_use_case.dart';
import 'package:customer_lux_enroute/features/auth/presentation/bloc/forgot_password/forgot_password_bloc.dart';
import 'package:customer_lux_enroute/features/auth/presentation/bloc/login/login_bloc.dart';
import 'package:customer_lux_enroute/features/auth/presentation/bloc/logout/logout_cubit.dart';
import 'package:customer_lux_enroute/features/auth/presentation/bloc/reset_password/reset_password_bloc.dart';
import 'package:customer_lux_enroute/features/auth/presentation/bloc/sign_up/sign_up_bloc.dart';
import 'package:customer_lux_enroute/features/auth/presentation/bloc/verify_otp/verify_otp_bloc.dart';
import 'package:customer_lux_enroute/features/booking/data/fake/fake_vehicle_options.dart';
import 'package:customer_lux_enroute/features/booking/presentation/bloc/booking_request_cubit.dart';
import 'package:customer_lux_enroute/features/booking/presentation/bloc/choose_location_cubit.dart';
import 'package:customer_lux_enroute/features/booking/presentation/bloc/choose_on_map_cubit.dart';
import 'package:customer_lux_enroute/features/booking/presentation/bloc/choose_vehicle_cubit.dart';
import 'package:customer_lux_enroute/features/home/presentation/bloc/home_cubit.dart';
import 'package:customer_lux_enroute/features/profile/presentation/bloc/profile_cubit.dart';
import 'package:customer_lux_enroute/features/trip_history/presentation/bloc/trip_history_cubit.dart';
import 'package:customer_lux_enroute/injection_container.dart';
import 'package:flutter/material.dart';
import 'package:hydrated_bloc/hydrated_bloc.dart';

import 'fake_env_values.dart';
import 'fake_map_services.dart';
import 'in_memory_hydrated_storage.dart';

/// Records calls; any repository method not overridden throws (unexpected call).
class RecordingAuthRepository implements AuthRepository {
  final List<String> calls = [];

  @override
  UserEntity? currentUser = const UserEntity(
    id: '1',
    fullName: 'Test User',
    email: 'test@example.com',
  );

  @override
  dynamic noSuchMethod(Invocation invocation) {
    calls.add(invocation.memberName.toString());
    return super.noSuchMethod(invocation);
  }
}

class SilentAlertService implements BaseAlertService {
  final List<String> messages = [];
  @override
  void showAlert(String message, {String? title}) => messages.add(message);
  @override
  void showErrorMessage(
    String message, {
    Duration? duration,
    DismissDirection? dismissDirection,
  }) => messages.add(message);
  @override
  void showSuccessMessage(
    String message, {
    Duration? duration,
    DismissDirection? dismissDirection,
  }) => messages.add(message);
}

/// Registers what auth screens resolve from GetIt.
Future<RecordingAuthRepository> setUpAuthScreens() async {
  await getIt.reset();
  EnvironmentConfig.initialize(
    environment: AppEnvironment.development,
    values: const FakeEnvValues(),
  );
  HydratedBloc.storage = InMemoryHydratedStorage();
  final repo = RecordingAuthRepository();
  final useCase = AuthUseCase(repo);
  getIt
    ..registerSingleton<BaseAlertService>(SilentAlertService())
    ..registerFactory(() => LoginBloc(authUseCase: useCase))
    ..registerFactory(() => SignUpBloc(authUseCase: useCase))
    ..registerFactory(() => VerifyOtpBloc(authUseCase: useCase))
    ..registerFactory(() => ForgotPasswordBloc(authUseCase: useCase))
    ..registerFactory(() => ResetPasswordBloc(authUseCase: useCase))
    ..registerFactory(() => LogoutCubit(authUseCase: useCase))
    ..registerFactory(() => ProfileCubit(authUseCase: useCase))
    ..registerFactory(
      () => HomeCubit(authUseCase: useCase, locationService: getIt()),
    )
    ..registerFactory(TripHistoryCubit.new)
    ..registerLazySingleton<BaseLocationService>(FakeLocationService.new)
    ..registerLazySingleton<BaseMapsService>(FakeMapsService.new)
    ..registerFactory(
      () => BookingRequestCubit(locationService: getIt(), mapsService: getIt()),
    )
    ..registerFactory(
      () => ChooseLocationCubit(mapsService: getIt(), recent: const []),
    )
    ..registerFactory(
      () => ChooseOnMapCubit(locationService: getIt(), mapsService: getIt()),
    )
    ..registerFactory(
      () => ChooseVehicleCubit(
        options: FakeVehicleOptions.options,
        distanceKm: FakeVehicleOptions.distanceKm,
      ),
    );
  return repo;
}

Widget authApp(Widget home) => MaterialApp(
  theme: AppLightTheme.theme,
  localizationsDelegates: AppLocalizations.localizationsDelegates,
  supportedLocales: AppLocalizations.supportedLocales,
  home: home,
);
