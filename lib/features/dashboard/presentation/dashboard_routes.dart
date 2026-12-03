import 'package:go_router/go_router.dart';
import 'package:meta/meta.dart';

import '../../../core/enums/enums.dart';
import '../../../core/services/navigation_service/focus_reset_observer.dart';
import '../../../core/services/navigation_service/router.dart';
import '../../home/presentation/screens/home_screen.dart';
import '../../profile/presentation/profile_routes.dart';
import '../../profile/presentation/screens/profile_screen.dart';
import '../../trip_history/presentation/screens/trip_history_screen.dart';
import '../../trip_history/presentation/trip_history_routes.dart';
import 'screens/dashboard_shell.dart';

/// Signed-in tabs. `indexedStack` keeps every tab alive, so switching tabs
/// never rebuilds or refetches one (rules → "Tabs load once").
@immutable
abstract final class DashboardRoutes {
  const DashboardRoutes._();

  static final StatefulShellRoute shell = StatefulShellRoute.indexedStack(
    builder: (_, _, navigationShell) =>
        DashboardShell(navigationShell: navigationShell),
    branches: [
      StatefulShellBranch(
        observers: [FocusResetObserver()],
        routes: [
          appRoute(
            path: HomeScreen.routeName,
            builder: (_, _) => const HomeScreen(),
          ),
        ],
      ),
      StatefulShellBranch(
        observers: [FocusResetObserver()],
        routes: [
          appRoute(
            path: TripHistoryScreen.routeName,
            builder: (_, state) => TripHistoryScreen(
              initialTab: TripHistoryTab.tryParse(
                state.uri.queryParameters[TripHistoryScreen.tabParam],
              ),
            ),
            routes: TripHistoryRoutes.routes,
          ),
        ],
      ),
      StatefulShellBranch(
        observers: [FocusResetObserver()],
        routes: [
          appRoute(
            path: ProfileScreen.routeName,
            builder: (_, _) => const ProfileScreen(),
            routes: ProfileRoutes.routes,
          ),
        ],
      ),
    ],
  );
}
