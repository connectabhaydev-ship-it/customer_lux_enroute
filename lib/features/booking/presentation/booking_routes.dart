import 'package:go_router/go_router.dart';
import 'package:meta/meta.dart';

import '../../../core/services/navigation_service/router.dart';
import '../../../injection_container.dart';
import 'args/choose_location_args.dart';
import 'screens/booking_request_screen.dart';
import 'screens/choose_location_screen.dart';
import 'screens/choose_on_map_screen.dart';

/// Booking flow. Opens on the root navigator, above the bottom nav.
@immutable
abstract final class BookingRoutes {
  const BookingRoutes._();

  static final List<RouteBase> routes = [
    appRoute(
      path: BookingRequestScreen.routeName,
      parentNavigatorKey: navigationService.navigatorStateKey,
      builder: (_, _) => const BookingRequestScreen(),
      routes: [
        appRoute(
          path: ChooseLocationScreen.path,
          parentNavigatorKey: navigationService.navigatorStateKey,
          redirect: (_, state) => state.extra is ChooseLocationArgs
              ? null
              : BookingRequestScreen.routeName,
          builder: (_, state) =>
              ChooseLocationScreen(args: state.extra! as ChooseLocationArgs),
          routes: [
            appRoute(
              path: ChooseOnMapScreen.path,
              parentNavigatorKey: navigationService.navigatorStateKey,
              redirect: (_, state) => state.extra is ChooseOnMapArgs
                  ? null
                  : BookingRequestScreen.routeName,
              builder: (_, state) =>
                  ChooseOnMapScreen(args: state.extra! as ChooseOnMapArgs),
            ),
          ],
        ),
      ],
    ),
  ];
}
