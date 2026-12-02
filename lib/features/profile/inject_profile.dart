import '../../injection_container.dart';
import 'data/data_sources/remote/profile_remote_data_source.dart';
import 'data/repositories/profile_repository_impl.dart';
import 'domain/repositories/profile_repository.dart';
import 'domain/use_cases/profile_use_case.dart';
import 'presentation/bloc/change_contact/change_contact_cubit.dart';
import 'presentation/bloc/change_password/change_password_cubit.dart';
import 'presentation/bloc/delete_account/delete_account_cubit.dart';
import 'presentation/bloc/payment_methods_cubit.dart';
import 'presentation/bloc/profile/profile_cubit.dart';

/// Registers the profile feature.
void injectProfile() {
  getIt
    ..registerLazySingleton<ProfileRemoteDataSource>(
      () => ProfileRemoteDataSourceImpl(getIt()),
    )
    ..registerLazySingleton<ProfileRepository>(
      () => ProfileRepositoryImpl(
        remote: getIt(),
        authRepository: getIt(),
        fileUploadService: getIt(),
      ),
    )
    ..registerLazySingleton(() => ProfileUseCase(getIt()))
    // Blocs: a new instance per screen.
    ..registerFactory(
      () => ProfileCubit(profileUseCase: getIt(), authUseCase: getIt()),
    )
    ..registerFactory(
      () => ChangeContactCubit(profileUseCase: getIt(), authUseCase: getIt()),
    )
    ..registerFactory(() => ChangePasswordCubit(authUseCase: getIt()))
    ..registerFactory(() => DeleteAccountCubit(authUseCase: getIt()))
    ..registerFactory(PaymentMethodsCubit.new);
}
