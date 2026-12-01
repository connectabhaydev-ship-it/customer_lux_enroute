import 'package:get_it/get_it.dart';

import 'core/services/navigation_service/navigation_service.dart';

final GetIt getIt = GetIt.instance;

// Shortcuts for the most-used services.
BaseNavigationService get navigationService => getIt<BaseNavigationService>();

class ServiceLocator {
  Future<void> setup() async {
    // ── Core services ──
    getIt.registerLazySingleton<BaseNavigationService>(NavigationService.new);

    // ── Features ──
    // inject<Feature>();

    await getIt.allReady();
  }
}
