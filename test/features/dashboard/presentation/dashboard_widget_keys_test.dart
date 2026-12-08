import 'package:customer_lux_enroute/core/design_system/design_system.dart';
import 'package:customer_lux_enroute/core/localization/l10n/app_localizations.dart';
import 'package:customer_lux_enroute/core/services/services.dart';
import 'package:customer_lux_enroute/core/widget_keys/widget_keys.dart';
import 'package:customer_lux_enroute/features/dashboard/presentation/dashboard_routes.dart';
import 'package:customer_lux_enroute/features/home/presentation/screens/home_screen.dart';
import 'package:customer_lux_enroute/injection_container.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

import '../../../support/auth_test_harness.dart';
import '../../../support/fake_notification_service.dart';

void main() {
  late FakeNotificationService notifications;

  setUp(() async {
    notifications = FakeNotificationService();
    await setUpAuthScreens();
    // Profile sub-routes open on the app's root navigator.
    getIt.registerLazySingleton<BaseNavigationService>(NavigationService.new);
    getIt.registerSingleton<BaseNotificationService>(notifications);
  });
  tearDown(getIt.reset);

  Widget app() => MaterialApp.router(
    theme: AppLightTheme.theme,
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    routerConfig: GoRouter(
      navigatorKey: navigationService.navigatorStateKey,
      initialLocation: HomeScreen.routeName,
      routes: [DashboardRoutes.shell],
    ),
  );

  testWidgets('DashboardWidgetKeys are wired; tabs switch and stay alive', (
    tester,
  ) async {
    await tester.pumpWidget(app());
    // Home's drop-off hint cycles while Home is shown, so it never settles.
    await tester.pump(AppMotion.textCycleInterval);
    expect(find.byKey(DashboardWidgetKeys.page), findsOneWidget);
    expect(find.byKey(HomeWidgetKeys.page), findsOneWidget);

    await tester.tap(find.byKey(CommonWidgetKeys.bottomNavTab('tripHistory')));
    await tester.pumpAndSettle();
    expect(find.byKey(TripHistoryWidgetKeys.page), findsOneWidget);

    await tester.tap(find.byKey(CommonWidgetKeys.bottomNavTab('profile')));
    await tester.pumpAndSettle();
    expect(find.byKey(ProfileWidgetKeys.page), findsOneWidget);

    // Home is kept alive offstage by the indexed stack.
    expect(
      find.byKey(HomeWidgetKeys.page, skipOffstage: false),
      findsOneWidget,
    );

    // Notification permission is asked once on reaching the dashboard,
    // not again on tab switches.
    expect(notifications.permissionRequests, 1);
  });
}
