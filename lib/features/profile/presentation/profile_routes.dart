import 'package:go_router/go_router.dart';
import 'package:meta/meta.dart';

import '../../../core/services/navigation_service/router.dart';
import '../../../injection_container.dart';
import 'screens/personal_details_screen.dart';

/// Profile sub-screens, nested under the Profile tab. They open on the root
/// navigator so they cover the bottom nav.
@immutable
abstract final class ProfileRoutes {
  const ProfileRoutes._();

  static final List<RouteBase> routes = [
    appRoute(
      path: PersonalDetailsScreen.path,
      parentNavigatorKey: navigationService.navigatorStateKey,
      builder: (_, _) => const PersonalDetailsScreen(),
      routes: [
        appRoute(
          path: PersonalDetailsScreen.editPath,
          parentNavigatorKey: navigationService.navigatorStateKey,
          builder: (_, _) => const PersonalDetailsScreen(editing: true),
        ),
      ],
    ),
  ];
}
