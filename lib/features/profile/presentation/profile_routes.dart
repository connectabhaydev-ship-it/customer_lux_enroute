import 'package:go_router/go_router.dart';
import 'package:meta/meta.dart';

import '../../../core/enums/enums.dart';
import '../../../core/services/navigation_service/router.dart';
import '../../../injection_container.dart';
import '../domain/entities/payment_method_entity.dart';
import 'screens/card_details_screen.dart';
import 'screens/change_password_screen.dart';
import 'screens/payment_screen.dart';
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
          builder: (_, state) => PersonalDetailsScreen(
            editing: true,
            initialField: switch (state.extra) {
              final ProfileField field => field,
              _ => null,
            },
          ),
        ),
      ],
    ),
    appRoute(
      path: ChangePasswordScreen.path,
      parentNavigatorKey: navigationService.navigatorStateKey,
      builder: (_, _) => const ChangePasswordScreen(),
    ),
    appRoute(
      path: PaymentScreen.path,
      parentNavigatorKey: navigationService.navigatorStateKey,
      builder: (_, _) => const PaymentScreen(),
      routes: [
        appRoute(
          path: CardDetailsScreen.addPath,
          parentNavigatorKey: navigationService.navigatorStateKey,
          builder: (_, _) => const CardDetailsScreen(),
        ),
        appRoute(
          path: CardDetailsScreen.path,
          parentNavigatorKey: navigationService.navigatorStateKey,
          builder: (_, state) => CardDetailsScreen(card: _card(state)),
          routes: [
            appRoute(
              path: CardDetailsScreen.editPath,
              parentNavigatorKey: navigationService.navigatorStateKey,
              builder: (_, state) =>
                  CardDetailsScreen(card: _card(state), editing: true),
            ),
          ],
        ),
      ],
    ),
  ];

  /// The saved card passed as `extra`; without one the screen opens in add mode.
  static PaymentMethodEntity? _card(GoRouterState state) {
    final extra = state.extra;
    return extra is PaymentMethodEntity ? extra : null;
  }
}
