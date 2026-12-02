import 'package:customer_lux_enroute/core/widget_keys/widget_keys.dart';
import 'package:customer_lux_enroute/features/trip_history/data/models/trip_model.dart';
import 'package:customer_lux_enroute/features/trip_history/domain/entities/trip_entity.dart';
import 'package:customer_lux_enroute/features/trip_history/presentation/bloc/trip_history_cubit.dart';
import 'package:customer_lux_enroute/features/trip_history/presentation/bloc/trip_history_state.dart';
import 'package:customer_lux_enroute/features/trip_history/presentation/screens/trip_history_screen.dart';
import 'package:customer_lux_enroute/injection_container.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hydrated_bloc/hydrated_bloc.dart';

import '../../../support/auth_test_harness.dart';
import '../../../support/in_memory_hydrated_storage.dart';

TripEntity trip(String id, TripStatus status) => TripEntity(
  id: id,
  vehicleType: 'Sedan',
  durationMinutes: 12,
  distanceKm: 4.6,
  fare: 80,
  currencyCode: 'USD',
  pickupAddress: 'Pickup address',
  dropOffAddress: 'Drop-off address',
  scheduledAt: DateTime(2026, 10, 13, 9),
  status: status,
);

Future<void> pumpScreen(WidgetTester tester, TripHistoryState state) async {
  await getIt.reset();
  HydratedBloc.storage = InMemoryHydratedStorage();
  getIt.registerFactory(() => TripHistoryCubit(state));
  await tester.pumpWidget(authApp(const TripHistoryScreen()));
  await tester.pumpAndSettle();
}

Future<void> tapPast(WidgetTester tester) async {
  await tester.tap(
    find.byKey(CommonWidgetKeys.segment(TripHistoryTab.past.name)),
  );
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('TripHistoryWidgetKeys are wired (empty)', (tester) async {
    await pumpScreen(tester, const TripHistoryState());
    expect(find.byKey(TripHistoryWidgetKeys.page), findsOneWidget);
    expect(find.byKey(TripHistoryWidgetKeys.tabsSegmented), findsOneWidget);
    expect(
      find.byKey(TripHistoryWidgetKeys.upcomingEmptyState),
      findsOneWidget,
    );

    await tapPast(tester);
    expect(find.byKey(TripHistoryWidgetKeys.pastEmptyState), findsOneWidget);
    expect(find.byKey(TripHistoryWidgetKeys.upcomingEmptyState), findsNothing);
  });

  testWidgets('TripHistoryWidgetKeys are wired (trips)', (tester) async {
    await pumpScreen(
      tester,
      TripHistoryState(
        upcoming: [
          trip('u1', TripStatus.driverPending),
          trip('u2', TripStatus.driverAssigned),
        ],
        past: [trip('p1', TripStatus.cancelled)],
      ),
    );
    expect(find.byKey(TripHistoryWidgetKeys.upcomingList), findsOneWidget);
    expect(find.byKey(TripHistoryWidgetKeys.tripCard('u1')), findsOneWidget);
    expect(
      find.byKey(TripHistoryWidgetKeys.viewDetailsLink('u2')),
      findsOneWidget,
    );
    expect(find.text(r'$80'), findsNWidgets(2));
    expect(find.text('Tue, 13 Oct · 9:00 AM'), findsNWidgets(2));

    await tapPast(tester);
    expect(find.byKey(TripHistoryWidgetKeys.pastList), findsOneWidget);
    expect(find.byKey(TripHistoryWidgetKeys.tripCard('p1')), findsOneWidget);
  });

  test('TripHistoryCubit cache round-trips trips', () {
    HydratedBloc.storage = InMemoryHydratedStorage();
    final state = TripHistoryState(
      upcoming: [TripModel.fromEntity(trip('u1', TripStatus.driverAssigned))],
      past: [TripModel.fromEntity(trip('p1', TripStatus.completed))],
    );
    final cubit = TripHistoryCubit();
    expect(cubit.fromJson(cubit.toJson(state)!), state);
    expect(cubit.fromJson({'upcoming': 'bad'}), isNull);
  });
}
