import 'package:customer_lux_enroute/core/design_system/design_system.dart';
import 'package:customer_lux_enroute/core/enums/enums.dart';
import 'package:customer_lux_enroute/core/localization/l10n/app_localizations.dart';
import 'package:customer_lux_enroute/core/network/network.dart';
import 'package:customer_lux_enroute/core/services/services.dart';
import 'package:customer_lux_enroute/core/widget_keys/widget_keys.dart';
import 'package:customer_lux_enroute/features/booking/domain/use_cases/booking_use_case.dart';
import 'package:customer_lux_enroute/features/dashboard/presentation/dashboard_routes.dart';
import 'package:customer_lux_enroute/features/dashboard/presentation/widgets/on_trip_cards.dart';
import 'package:customer_lux_enroute/features/home/presentation/screens/home_screen.dart';
import 'package:customer_lux_enroute/features/trip_history/domain/entities/trip_entity.dart';
import 'package:customer_lux_enroute/features/trip_history/presentation/bloc/trip_history_cubit.dart';
import 'package:customer_lux_enroute/features/trip_history/presentation/bloc/trip_history_state.dart';
import 'package:customer_lux_enroute/features/trip_history/presentation/screens/active_ride_screen.dart';
import 'package:customer_lux_enroute/injection_container.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../support/auth_test_harness.dart';
import '../../../support/fake_booking_repository.dart';
import '../../../support/fake_booking_updates_repository.dart';
import '../../../support/fake_notification_service.dart';
import '../../../support/fake_ride_tracking_repository.dart';

void main() {
  late FakeNotificationService notifications;
  // One for all tests: the static routes keep the first navigator key.
  final navigation = NavigationService();

  setUp(() async {
    notifications = FakeNotificationService();
    await setUpAuthScreens();
    // Profile sub-routes open on the app's root navigator.
    getIt.registerSingleton<BaseNavigationService>(navigation);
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

  group('floating ride card', () {
    TripEntity trip(String id, TripStatus status, {int? hours}) => TripEntity(
      id: id,
      vehicleType: 'Sedan',
      durationMinutes: 12,
      distanceKm: 4.6,
      fare: 80,
      currencyCode: 'USD',
      pickupAddress: 'Pickup address',
      dropOffAddress: 'Drop-off $id',
      scheduledAt: DateTime(2026, 12, 11, 9),
      status: status,
      bookedHours: hours,
    );

    Future<void> pump(WidgetTester tester, List<TripEntity> upcoming) async {
      await getIt.unregister<TripHistoryCubit>();
      getIt.registerFactory(
        () => TripHistoryCubit(
          rideTracking: fakeRideTracking(),
          bookingUpdates: fakeBookingUpdates(),
          bookingUseCase: BookingUseCase(
            FakeBookingRepository()
              ..failure = const RequestCancelledException(),
          ),
          initialState: TripHistoryState(upcoming: upcoming),
        ),
      );
      await tester.pumpWidget(app());
      await tester.pump(AppMotion.textCycleInterval);
    }

    Finder card(String id) => find.byKey(DashboardWidgetKeys.onTripCard(id));

    testWidgets('shows only rides under way, on every tab, opens Active Ride', (
      tester,
    ) async {
      await pump(tester, [
        trip('assigned', TripStatus.driverAssigned),
        trip('live', TripStatus.onTrip),
      ]);
      expect(card('assigned'), findsNothing);
      expect(find.byKey(DashboardWidgetKeys.onTripCarousel), findsNothing);

      for (final tab in ['tripHistory', 'profile', 'home']) {
        await tester.tap(find.byKey(CommonWidgetKeys.bottomNavTab(tab)));
        await tester.pump(AppMotion.slow);
        expect(card('live').hitTestable(), findsOneWidget, reason: tab);
      }

      await tester.tap(card('live'));
      await tester.pump();
      await tester.pump(AppMotion.slower);
      expect(
        tester.widget<ActiveRideScreen>(find.byType(ActiveRideScreen)).trip.id,
        'live',
      );
    });

    testWidgets('no ride under way: no card', (tester) async {
      await pump(tester, [
        trip('a', TripStatus.driverPending),
        trip('b', TripStatus.driverAssigned),
      ]);
      expect(card('a'), findsNothing);
      expect(card('b'), findsNothing);
      expect(tester.getSize(find.byType(OnTripCards)).height, 0);
    });

    for (final status in [
      TripStatus.driverEnRoute,
      TripStatus.driverArrived,
      TripStatus.onTrip,
    ]) {
      testWidgets('${status.name}: card shown', (tester) async {
        await pump(tester, [trip('a', status)]);
        expect(card('a').hitTestable(), findsOneWidget);
      });
    }

    for (final (hours, type) in [
      (null, 'Pickup / Drop Off'),
      (1, 'Hourly · 1 hour'),
      (3, 'Hourly · 3 hours'),
    ]) {
      testWidgets('booking type and its addresses: $type', (tester) async {
        await pump(tester, [trip('a', TripStatus.onTrip, hours: hours)]);
        Finder inside(Key key, String text) =>
            find.descendant(of: find.byKey(key), matching: find.text(text));
        final route = DashboardWidgetKeys.onTripRoute('a');
        expect(
          inside(DashboardWidgetKeys.onTripBookingType('a'), type),
          findsOneWidget,
        );
        expect(inside(route, 'Pickup address'), findsOneWidget);
        expect(
          inside(route, 'Drop-off a'),
          hours == null ? findsOneWidget : findsNothing,
        );
      });
    }

    testWidgets('tab content scrolls clear of the card', (tester) async {
      await pump(tester, [trip('live', TripStatus.onTrip)]);
      await tester.tap(find.byKey(CommonWidgetKeys.bottomNavTab('profile')));
      await tester.pump(AppMotion.slow);
      await tester.drag(
        find.byKey(ProfileWidgetKeys.scrollView),
        const Offset(0, -2000),
      );
      await tester.pump(AppMotion.slower);
      await tester.pump(AppMotion.slower);
      expect(
        tester.getBottomLeft(find.byKey(ProfileWidgetKeys.logoutButton)).dy,
        lessThanOrEqualTo(tester.getTopLeft(card('live')).dy),
      );
    });

    testWidgets('several rides: the carousel slides, swipes and loops', (
      tester,
    ) async {
      await pump(tester, [
        trip('a', TripStatus.onTrip),
        trip('b', TripStatus.onTrip),
      ]);
      Future<void> settle() async {
        for (var i = 0; i < 10; i++) {
          await tester.pump(AppMotion.instant);
        }
      }

      void expectFirst(String id) => expect(
        tester.getTopLeft(card(id).first).dx,
        moreOrLessEquals(AppSpacing.screenHorizontal, epsilon: 1),
      );

      final carousel = find.byKey(DashboardWidgetKeys.onTripCarousel);
      expect(carousel, findsOneWidget);
      // The next card peeks in.
      expect(card('b'), findsOneWidget);

      // Swiping back from the first card loops to the last.
      await tester.fling(carousel, const Offset(300, 0), 1000);
      await settle();
      expectFirst('b');

      await tester.pump(AppMotion.carouselInterval);
      await settle();
      expectFirst('a');
    });
  });
}
