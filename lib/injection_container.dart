import 'package:dio/dio.dart';
import 'package:get_it/get_it.dart';

import 'core/localization/app_l10n.dart';
import 'core/network/network.dart';
import 'core/services/services.dart';

final GetIt getIt = GetIt.instance;

// Shortcuts for the most-used services.
BaseNavigationService get navigationService => getIt<BaseNavigationService>();
BaseAlertService get alertService => getIt<BaseAlertService>();
StorageService get storageService => getIt<StorageService>();
ApiService get apiService => getIt<ApiService>();

/// Null until the authentication feature registers its `AuthService`.
BaseAuthService? get _authServiceOrNull =>
    getIt.isRegistered<BaseAuthService>() ? getIt<BaseAuthService>() : null;

class ServiceLocator {
  Future<void> setup() async {
    // ── Core services ──
    getIt
      ..registerLazySingleton<BaseNavigationService>(NavigationService.new)
      ..registerLazySingleton<BaseAlertService>(ToastAlertService.new)
      ..registerSingletonAsync<StorageService>(() => StorageService().init())
      ..registerSingletonAsync<InternetService>(
        () => InternetService(getIt()).init(),
      )
      ..registerLazySingleton<PermissionService>(
        () => PermissionService(getIt()),
      )
      ..registerLazySingleton<ApiService>(_createApiService);
    // BaseAuthService: registered by the authentication feature (inject_authentication.dart).

    // ── Features ──
    // inject<Feature>();

    await getIt.allReady();
  }

  /// Interceptor chain, run in this order on every request:
  /// 1. connectivity  – fail fast when offline
  /// 2. auth token    – add `Authorization: Bearer …`
  /// 3. unauthorized  – on 401: refresh token + retry, else sign out
  /// 4. logging       – last, so it logs the final request
  /// Add a new interceptor in `core/network/interceptors/` and insert it here.
  static ApiService _createApiService() {
    final dio = Dio();
    return DioApiService(
      dio: dio,
      interceptors: [
        ConnectivityInterceptor(
          isConnected: () => getIt<InternetService>().isConnected,
        ),
        AuthTokenInterceptor(token: () => _authServiceOrNull?.token),
        UnauthorizedInterceptor(
          dio: dio,
          authService: () => _authServiceOrNull,
          onSessionExpired: (message) =>
              alertService.showErrorMessage(message ?? appL10n.kSessionExpired),
        ),
        LoggingInterceptor(),
      ],
    );
  }
}
