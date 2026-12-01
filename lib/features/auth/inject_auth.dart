import '../../core/services/services.dart';
import '../../injection_container.dart';
import 'data/data_sources/local/auth_local_data_source.dart';
import 'data/data_sources/remote/auth_remote_data_source.dart';
import 'data/repositories/auth_repository_impl.dart';
import 'data/services/auth_service.dart';
import 'domain/repositories/auth_repository.dart';
import 'domain/use_cases/auth_use_case.dart';

/// Registers the auth feature. `AuthService` is also registered as
/// [BaseAuthService], which turns on Bearer tokens and 401 refresh.
void injectAuth() {
  getIt
    ..registerLazySingleton<AuthLocalDataSource>(
      () => AuthLocalDataSourceImpl(getIt()),
    )
    ..registerSingletonAsync<AuthService>(() async {
      final service = AuthService(getIt(), getIt());
      await service.init();
      return service;
    }, dependsOn: [BaseStorageService])
    ..registerSingletonWithDependencies<BaseAuthService>(
      getIt.get<AuthService>,
      dependsOn: [AuthService],
    )
    ..registerLazySingleton<AuthRemoteDataSource>(
      () => AuthRemoteDataSourceImpl(getIt()),
    )
    ..registerLazySingleton<AuthRepository>(
      () => AuthRepositoryImpl(remote: getIt(), authService: getIt()),
    )
    ..registerLazySingleton(() => AuthUseCase(getIt()));
}
