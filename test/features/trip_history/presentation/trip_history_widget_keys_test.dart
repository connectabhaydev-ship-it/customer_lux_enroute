import 'dart:async';

import 'package:customer_lux_enroute/core/enums/enums.dart';
import 'package:customer_lux_enroute/core/network/network.dart';
import 'package:customer_lux_enroute/core/services/location_service/geo_point.dart';
import 'package:customer_lux_enroute/core/services/maps_service/maps_service.dart';
import 'package:customer_lux_enroute/core/widget_keys/widget_keys.dart';
import 'package:customer_lux_enroute/features/booking/domain/entities/booking_dispatch.dart';
import 'package:customer_lux_enroute/features/booking/domain/entities/booking_entity.dart';
import 'package:customer_lux_enroute/features/booking/domain/entities/booking_fare.dart';
import 'package:customer_lux_enroute/features/booking/domain/entities/cancellation_breakdown.dart';
import 'package:customer_lux_enroute/features/booking/domain/entities/fare_breakdown_item.dart';
import 'package:customer_lux_enroute/features/booking/domain/use_cases/booking_updates_use_case.dart';
import 'package:customer_lux_enroute/features/booking/domain/use_cases/booking_use_case.dart';
import 'package:customer_lux_enroute/features/trip_history/data/models/trip_model.dart';
import 'package:customer_lux_enroute/features/trip_history/domain/entities/trip_driver.dart';
import 'package:customer_lux_enroute/features/trip_history/domain/entities/trip_entity.dart';
import 'package:customer_lux_enroute/features/trip_history/presentation/bloc/cancel_trip_cubit.dart';
import 'package:customer_lux_enroute/features/trip_history/presentation/bloc/driver_location_cubit.dart';
import 'package:customer_lux_enroute/features/trip_history/presentation/bloc/trip_details_cubit.dart';
import 'package:customer_lux_enroute/features/trip_history/presentation/bloc/trip_history_cubit.dart';
import 'package:customer_lux_enroute/features/trip_history/presentation/bloc/trip_history_state.dart';
import 'package:customer_lux_enroute/features/trip_history/presentation/bloc/trip_route_cubit.dart';
import 'package:customer_lux_enroute/features/trip_history/presentation/screens/active_ride_screen.dart';
import 'package:customer_lux_enroute/features/trip_history/presentation/screens/cancel_trip_screen.dart';
import 'package:customer_lux_enroute/features/trip_history/presentation/screens/ride_support_screen.dart';
import 'package:customer_lux_enroute/features/trip_history/presentation/screens/trip_details_screen.dart';
import 'package:customer_lux_enroute/features/trip_history/presentation/screens/trip_history_screen.dart';
import 'package:customer_lux_enroute/features/trip_history/presentation/screens/trip_receipt_screen.dart';
import 'package:customer_lux_enroute/features/trip_history/presentation/widgets/trip_scope.dart';
import 'package:customer_lux_enroute/injection_container.dart';
import 'package:dartz/dartz.dart' show Either;
import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hydrated_bloc/hydrated_bloc.dart';

import '../../../support/auth_test_harness.dart';
import '../../../support/fake_booking_repository.dart';
import '../../../support/fake_booking_updates_repository.dart';
import '../../../support/fake_map_services.dart';
import '../../../support/fake_ride_tracking_repository.dart';
import '../../../support/in_memory_hydrated_storage.dart';

TripEntity trip(String id, TripStatus status, {num? amountPaid}) => TripEntity(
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
  amountPaid: amountPaid,
);

/// A cubit showing [state]; its refresh is cancelled, so [state] stays.
TripHistoryCubit cubitWith(TripHistoryState state) => TripHistoryCubit(
  rideTracking: fakeRideTracking(),
  bookingUseCase: BookingUseCase(
    FakeBookingRepository()..failure = const RequestCancelledException(),
  ),
  bookingUpdates: fakeBookingUpdates(),
  initialState: state,
);

Future<void> pumpScreen(WidgetTester tester, TripHistoryState state) async {
  await getIt.reset();
  HydratedBloc.storage = InMemoryHydratedStorage();
  getIt
    ..registerFactory(() => cubitWith(state))
    ..registerFactory(
      () => CancelTripCubit(
        bookingUseCase: BookingUseCase(FakeBookingRepository()),
        bookingUpdates: fakeBookingUpdates(),
      ),
    )
    ..registerLazySingleton<BaseMapsService>(FakeMapsService.new)
    ..registerFactoryParam<TripRouteCubit, String, void>(
      (id, _) => TripRouteCubit(tripId: id, mapsService: getIt()),
    )
    ..registerFactory(
      () => DriverLocationCubit(rideTracking: fakeRideTracking()),
    );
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
    final cubit = cubitWith(const TripHistoryState());
    expect(cubit.fromJson(cubit.toJson(state)!), state);
    expect(cubit.fromJson({'upcoming': 'bad'}), isNull);
  });

  group('TripHistoryCubit.load', () {
    final at = DateTime(2026, 12, 10, 9);

    test('maps upcoming and past bookings into trips', () async {
      HydratedBloc.storage = InMemoryHydratedStorage();
      final repo = FakeBookingRepository();
      repo.bookings[BookingTimeFilter.presentAndFuture] = [
        BookingEntity(
          id: 'b1',
          status: BookingStatus.scheduled,
          scheduledAt: at,
        ),
        BookingEntity(
          id: 'b2',
          status: BookingStatus.scheduled,
          scheduledAt: at,
          dispatch: const BookingDispatch(isDriverAllocated: true),
        ),
        // No date at all: skipped.
        const BookingEntity(id: 'b3', status: BookingStatus.scheduled),
      ];
      repo.bookings[BookingTimeFilter.past] = [
        BookingEntity(
          id: 'p1',
          status: BookingStatus.completed,
          scheduledAt: at,
          fare: const BookingFare(
            estimatedAmount: 50,
            totalPayableAmount: 55,
            timeTaken: 600,
            milesCovered: 10,
          ),
        ),
        BookingEntity(
          id: 'p2',
          status: BookingStatus.rescheduled,
          scheduledAt: at,
        ),
      ];
      final cubit = TripHistoryCubit(
        rideTracking: fakeRideTracking(),
        bookingUseCase: BookingUseCase(repo),
        bookingUpdates: fakeBookingUpdates(),
      );
      await cubit.load();

      expect(cubit.state.apiStatus, ApiStatus.success);
      expect(cubit.state.upcoming.map((t) => (t.id, t.status)), [
        ('b1', TripStatus.driverPending),
        ('b2', TripStatus.driverAssigned),
      ]);
      final done = cubit.state.past.first;
      expect(done.status, TripStatus.completed);
      expect(done.amountPaid, 55);
      expect(done.durationMinutes, 10);
      expect(done.distanceKm, closeTo(16.09, 0.01));
      expect(cubit.state.past.last.status, TripStatus.cancelled);
    });

    test('a failure keeps the shown trips and reports the error', () async {
      HydratedBloc.storage = InMemoryHydratedStorage();
      final shown = TripHistoryState(
        upcoming: [trip('u1', TripStatus.driverAssigned)],
      );
      final cubit = TripHistoryCubit(
        rideTracking: fakeRideTracking(),
        bookingUseCase: BookingUseCase(
          FakeBookingRepository()..failure = Exception('offline'),
        ),
        bookingUpdates: fakeBookingUpdates(),
        initialState: shown,
      );
      await cubit.load();

      expect(cubit.state.upcoming, shown.upcoming);
      expect(cubit.state.apiStatus, ApiStatus.error);
      expect(cubit.state.errorMessage, isNotNull);
    });
  });

  group('TripDetails', () {
    Future<void> pumpDetails(WidgetTester tester, TripStatus status) async {
      await tester.pumpWidget(
        authApp(TripDetailsScreen(trip: trip('t1', status))),
      );
      await tester.pumpAndSettle();
    }

    testWidgets('TripHistoryWidgetKeys are wired (details)', (tester) async {
      await pumpDetails(tester, TripStatus.driverAssigned);
      for (final key in [
        TripHistoryWidgetKeys.detailsPage,
        TripHistoryWidgetKeys.detailsMoreButton,
        TripHistoryWidgetKeys.detailsMap,
        TripHistoryWidgetKeys.detailsDateTimeText,
        TripHistoryWidgetKeys.detailsStatusLabel,
        TripHistoryWidgetKeys.detailsVehicleRow,
        TripHistoryWidgetKeys.detailsRouteBox,
        TripHistoryWidgetKeys.detailsGoToRideButton,
        TripHistoryWidgetKeys.detailsCancelRideButton,
      ]) {
        expect(find.byKey(key), findsOneWidget, reason: '$key');
      }
      expect(find.text('Driver assigned'), findsOneWidget);
      expect(
        find.byKey(TripHistoryWidgetKeys.detailsPendingBanner),
        findsNothing,
      );
      expect(find.text('Tue, 13 Oct · 9:00 AM'), findsOneWidget);

      await tester.tap(find.byKey(TripHistoryWidgetKeys.detailsMoreButton));
      await tester.pumpAndSettle();
      expect(
        find.byKey(TripHistoryWidgetKeys.detailsGetHelpMenuItem),
        findsOneWidget,
      );
    });

    testWidgets('pending trips show the notice and Cancel Ride', (
      tester,
    ) async {
      await pumpDetails(tester, TripStatus.driverPending);
      expect(
        find.byKey(TripHistoryWidgetKeys.detailsPendingBanner),
        findsOneWidget,
      );
      expect(find.text('Driver pending'), findsOneWidget);
      expect(
        find.byKey(TripHistoryWidgetKeys.detailsCancelRideButton),
        findsOneWidget,
      );
    });

    testWidgets('TripHistoryWidgetKeys are wired (details summary)', (
      tester,
    ) async {
      final full = TripEntity(
        id: 't1',
        vehicleType: 'Sedan',
        durationMinutes: 12,
        distanceKm: 4.6,
        fare: 80,
        currencyCode: 'USD',
        pickupAddress: 'Pickup address',
        dropOffAddress: 'Drop-off address',
        scheduledAt: DateTime(2026, 10, 13, 9),
        status: TripStatus.driverAssigned,
        ticketId: '61K6XKAZ',
        bookedHours: 3,
        airportPickup: true,
        airportTerminal: 'T1',
        flightNumber: 'AA100',
        meetAndGreet: true,
        meetAndGreetName: 'Jane',
        boosterSeat: true,
        note: 'Gate 4',
        fareBreakdown: const [
          FareBreakdownItem(
            type: FareComponentType.baseFare,
            amount: 80,
            isCalculated: true,
          ),
        ],
        cardScheme: CardScheme.visa,
        maskedCard: 'xxxx-xxxx-xxxx-4242',
        paymentStatus: PaymentStatus.hold,
      );
      await tester.pumpWidget(authApp(TripDetailsScreen(trip: full)));
      await tester.pumpAndSettle();
      for (final key in [
        TripHistoryWidgetKeys.detailsBookingIdRow,
        TripHistoryWidgetKeys.detailsHoursRow,
        TripHistoryWidgetKeys.detailsTerminalRow,
        TripHistoryWidgetKeys.detailsFlightNumberRow,
        TripHistoryWidgetKeys.detailsMeetAndGreetRow,
        TripHistoryWidgetKeys.detailsMeetAndGreetNameRow,
        TripHistoryWidgetKeys.detailsBoosterSeatRow,
        TripHistoryWidgetKeys.detailsNotesText,
        TripHistoryWidgetKeys.detailsFareRow(FareComponentType.baseFare.name),
        TripHistoryWidgetKeys.detailsFareTotalRow,
        TripHistoryWidgetKeys.detailsPaymentCardTile,
        TripHistoryWidgetKeys.detailsPaymentStatusRow,
      ]) {
        expect(
          find.byKey(key, skipOffstage: false),
          findsOneWidget,
          reason: '$key',
        );
      }
    });

    testWidgets('TripHistoryWidgetKeys are wired (payment statuses)', (
      tester,
    ) async {
      Future<void> expectRows(TripEntity t, List<ValueKey<String>> keys) async {
        await tester.pumpWidget(authApp(TripDetailsScreen(trip: t)));
        await tester.pumpAndSettle();
        for (final key in keys) {
          expect(
            find.byKey(key, skipOffstage: false),
            findsOneWidget,
            reason: '$key',
          );
        }
      }

      await expectRows(
        TripEntity(
          id: 't2',
          vehicleType: 'Sedan',
          durationMinutes: 12,
          distanceKm: 4.6,
          fare: 80,
          currencyCode: 'USD',
          pickupAddress: 'Pickup address',
          dropOffAddress: 'Drop-off address',
          scheduledAt: DateTime(2026, 10, 13, 9),
          status: TripStatus.completed,
          transactionStatus: TransactionStatus.completed,
          tipStatus: TipStatus.notPaid,
        ),
        [
          TripHistoryWidgetKeys.detailsPaymentStatusRow,
          TripHistoryWidgetKeys.detailsTipRow,
        ],
      );
      await expectRows(
        TripEntity(
          id: 't2',
          vehicleType: 'Sedan',
          durationMinutes: 12,
          distanceKm: 4.6,
          fare: 80,
          currencyCode: 'USD',
          pickupAddress: 'Pickup address',
          dropOffAddress: 'Drop-off address',
          scheduledAt: DateTime(2026, 10, 13, 9),
          status: TripStatus.cancelled,
          transactionStatus: TransactionStatus.failure,
          cancelledBy: CancelledBy.driver,
          refundStatus: RefundStatus.feeCharged,
          // Old booking fields are wrong; the bill wins.
          refundAmount: 0,
          refundPercentage: 0,
          cancellationBreakdown: const CancellationBreakdown(
            label: r'Cancellation charge (20% of $80)',
            amount: 15,
            percentage: 20,
            bookingAmount: 80,
            refundAmount: 65,
            refundPercentage: 80,
          ),
          cancelledAt: DateTime(2026, 10, 12, 18),
          cancellationReason: 'Change of plans',
        ),
        [
          TripHistoryWidgetKeys.detailsCancelledByRow,
          TripHistoryWidgetKeys.detailsCancelledAtRow,
          TripHistoryWidgetKeys.detailsCancellationReasonRow,
          TripHistoryWidgetKeys.detailsRefundRow,
          TripHistoryWidgetKeys.detailsRefundAmountRow,
          TripHistoryWidgetKeys.detailsCancellationChargesRow,
          TripHistoryWidgetKeys.detailsPaymentStatusRow,
          TripHistoryWidgetKeys.detailsFeeUnpaidBanner,
        ],
      );
      await expectRows(
        TripEntity(
          id: 't3',
          vehicleType: 'Sedan',
          durationMinutes: 12,
          distanceKm: 4.6,
          fare: 80,
          currencyCode: 'USD',
          pickupAddress: 'Pickup address',
          dropOffAddress: 'Drop-off address',
          scheduledAt: DateTime(2026, 10, 13, 9),
          status: TripStatus.cancelled,
          refundStatus: RefundStatus.refunded,
          refundAmount: 80,
          refundPercentage: 100,
          holdReleased: true,
        ),
        [
          TripHistoryWidgetKeys.detailsRefundRow,
          TripHistoryWidgetKeys.detailsNoCancellationChargeText,
          TripHistoryWidgetKeys.detailsHoldReleasedBanner,
        ],
      );
    });

    testWidgets('completed trips show amount paid, receipt and book again', (
      tester,
    ) async {
      await tester.pumpWidget(
        authApp(
          TripDetailsScreen(
            trip: trip('t1', TripStatus.completed, amountPaid: 70.99),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(
        find.byKey(TripHistoryWidgetKeys.detailsCancelRideButton),
        findsNothing,
      );
      expect(
        find.byKey(TripHistoryWidgetKeys.detailsPendingBanner),
        findsNothing,
      );
      expect(find.text(r'$70.99'), findsOneWidget);
      expect(
        find.byKey(TripHistoryWidgetKeys.detailsBookAgainButton),
        findsNothing,
      );

      await tester.tap(find.byKey(TripHistoryWidgetKeys.detailsMoreButton));
      await tester.pumpAndSettle();
      expect(
        find.byKey(TripHistoryWidgetKeys.detailsViewReceiptMenuItem),
        findsOneWidget,
      );
      expect(
        find.byKey(TripHistoryWidgetKeys.detailsGetHelpMenuItem),
        findsOneWidget,
      );
    });
  });

  testWidgets('TripHistoryWidgetKeys are wired (receipt)', (tester) async {
    await tester.pumpWidget(
      authApp(
        TripReceiptScreen(
          trip: trip('t1', TripStatus.completed, amountPaid: 70.99),
        ),
      ),
    );
    await tester.pumpAndSettle();
    for (final key in [
      TripHistoryWidgetKeys.receiptPage,
      TripHistoryWidgetKeys.receiptDateTimeText,
      TripHistoryWidgetKeys.receiptPickupText,
      TripHistoryWidgetKeys.receiptDropOffText,
      TripHistoryWidgetKeys.receiptRideFareText,
      TripHistoryWidgetKeys.receiptTotalPaidText,
    ]) {
      expect(find.byKey(key), findsOneWidget, reason: '$key');
    }
    expect(find.text(r'$70.99'), findsNWidgets(2));
  });

  testWidgets('TripHistoryWidgetKeys are wired (cancel ride)', (tester) async {
    await tester.pumpWidget(
      authApp(CancelTripScreen(trip: trip('t1', TripStatus.driverAssigned))),
    );
    await tester.pumpAndSettle();
    for (final key in [
      TripHistoryWidgetKeys.cancelPage,
      TripHistoryWidgetKeys.cancelMap,
      TripHistoryWidgetKeys.cancelTitleText,
      TripHistoryWidgetKeys.cancelSubtitleText,
      TripHistoryWidgetKeys.cancelVehicleRow,
      TripHistoryWidgetKeys.cancelRouteBox,
      TripHistoryWidgetKeys.cancelKeepRideButton,
      TripHistoryWidgetKeys.cancelConfirmButton,
    ]) {
      expect(find.byKey(key), findsOneWidget, reason: '$key');
    }

    final confirm = find.byKey(TripHistoryWidgetKeys.cancelConfirmButton);
    await tester.ensureVisible(confirm);
    await tester.pumpAndSettle();
    await tester.tap(confirm);
    await tester.pumpAndSettle();
    expect(find.byKey(CommonWidgetKeys.dialog), findsOneWidget);
    expect(find.text('Yes, Cancel'), findsOneWidget);
  });

  testWidgets('TripHistoryWidgetKeys are wired (active ride)', (tester) async {
    final live = TripEntity(
      id: 't1',
      vehicleType: 'Sedan',
      durationMinutes: 12,
      distanceKm: 4.6,
      fare: 80,
      currencyCode: 'USD',
      pickupAddress: 'Pickup address',
      dropOffAddress: 'Drop-off address',
      scheduledAt: DateTime(2026, 10, 13, 9),
      status: TripStatus.driverEnRoute,
      ticketId: '61K6XKAZ',
      createdAt: DateTime(2026, 10, 1, 8),
      pickupPoint: const GeoPoint(30.70, 76.71),
      dropOffPoint: const GeoPoint(30.73, 76.78),
      driver: const TripDriver(
        id: 'd1',
        fullName: 'Jane Driver',
        mobile: '+15551234567',
        vehiclePlateNumber: 'AB12 CDE',
        vehicleMakerType: 'Mercedes S-Class',
        currentLocation: GeoPoint(30.71, 76.72),
        avgRating: 4.8,
      ),
    );
    await tester.pumpWidget(authApp(_activeRide(live)));
    await tester.pumpAndSettle();
    for (final key in [
      TripHistoryWidgetKeys.activePage,
      TripHistoryWidgetKeys.activeMap,
      TripHistoryWidgetKeys.activeBackButton,
      TripHistoryWidgetKeys.activeRecenterButton,
      TripHistoryWidgetKeys.activeTitleText,
      TripHistoryWidgetKeys.activeDriverHeader,
      TripHistoryWidgetKeys.activeChatButton,
      TripHistoryWidgetKeys.activeCallButton,
      TripHistoryWidgetKeys.activeBookingIdText,
      TripHistoryWidgetKeys.activeBookedOnText,
      TripHistoryWidgetKeys.activePickupTimeRow,
      TripHistoryWidgetKeys.activeRouteBox,
      TripHistoryWidgetKeys.activeCancelLink,
    ]) {
      expect(find.byKey(key), findsOneWidget, reason: '$key');
    }
    expect(find.text('Driver on the way'), findsOneWidget);
    expect(find.text('Jane Driver'), findsOneWidget);
    expect(find.text('Mercedes S-Class · AB12 CDE'), findsOneWidget);
  });

  testWidgets('active ride hides Cancel once the trip starts', (tester) async {
    await tester.pumpWidget(
      authApp(_activeRide(trip('t1', TripStatus.onTrip))),
    );
    await tester.pumpAndSettle();
    expect(find.byKey(TripHistoryWidgetKeys.activeCancelLink), findsNothing);
    expect(find.byKey(TripHistoryWidgetKeys.activeDriverHeader), findsNothing);
  });

  testWidgets('active ride offers Rate your driver once completed', (
    tester,
  ) async {
    await tester.pumpWidget(
      authApp(_activeRide(trip('t1', TripStatus.completed))),
    );
    await tester.pumpAndSettle();
    expect(find.byKey(TripHistoryWidgetKeys.activeRateButton), findsOneWidget);
  });

  testWidgets('trip details offers Rate your driver until rated', (
    tester,
  ) async {
    await tester.pumpWidget(
      authApp(TripDetailsScreen(trip: trip('t1', TripStatus.completed))),
    );
    await tester.pumpAndSettle();
    expect(find.byKey(TripHistoryWidgetKeys.detailsRateButton), findsOneWidget);

    await tester.pumpWidget(
      authApp(
        TripDetailsScreen(
          trip: TripModel.fromJson({
            ...TripModel.fromEntity(trip('t2', TripStatus.completed)).toJson(),
            'isRatingSkippedByUser': true,
          }),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.byKey(TripHistoryWidgetKeys.detailsRateButton), findsNothing);
  });

  test('TripEntity.canRateDriver: completed, not rated or skipped', () {
    final done = trip('t1', TripStatus.completed);
    TripEntity rated({String? id, bool skipped = false}) => TripModel.fromJson({
      ...TripModel.fromEntity(done).toJson(),
      'userRatingId': id,
      'isRatingSkippedByUser': skipped,
    });
    expect(done.canRateDriver, isTrue);
    expect(rated(id: 'r1').canRateDriver, isFalse);
    expect(rated(skipped: true).canRateDriver, isFalse);
    expect(trip('t1', TripStatus.onTrip).canRateDriver, isFalse);
  });

  test('TripModel caches the driver and booked-on date', () {
    final at = DateTime(2026, 12, 1, 8);
    final model = TripModel.fromBooking(
      BookingEntity(
        id: 'b1',
        status: BookingStatus.enRoute,
        scheduledAt: at,
        createdAt: at,
        driverDetails: const {
          'driverId': 'd1',
          'fullName': 'Jane Driver',
          'mobile': '+15551234567',
          'vehiclePlateNumber': 'AB12 CDE',
          'vehicleMakerType': 'Mercedes S-Class',
          'currentLocation': {'lat': 30.7, 'lng': 76.7},
          'currentLocationUpdatedAt': 1764576000,
          'avgRating': 4.8,
        },
      ),
    )!;
    expect(model.createdAt, at);
    expect(model.driver?.fullName, 'Jane Driver');
    expect(model.driver?.currentLocation?.latitude, 30.7);
    expect(TripModel.fromJson(model.toJson()), model);
  });

  testWidgets('TripHistoryWidgetKeys are wired (ride support)', (tester) async {
    await tester.pumpWidget(
      authApp(RideSupportScreen(trip: trip('t1', TripStatus.driverAssigned))),
    );
    await tester.pumpAndSettle();
    for (final key in [
      TripHistoryWidgetKeys.supportPage,
      TripHistoryWidgetKeys.supportTitleText,
      for (final topic in RideSupportTopic.values)
        TripHistoryWidgetKeys.supportTopicTile(topic.name),
      TripHistoryWidgetKeys.supportBackButton,
    ]) {
      expect(find.byKey(key), findsOneWidget, reason: '$key');
    }
    expect(find.text('How can we help?'), findsOneWidget);
  });

  testWidgets('cancelled view shows the fee charged', (tester) async {
    await tester.pumpWidget(
      authApp(
        CancelTripScreen(
          trip: TripEntity(
            id: 't1',
            vehicleType: 'Sedan',
            durationMinutes: 12,
            distanceKm: 4.6,
            fare: 80,
            currencyCode: 'USD',
            pickupAddress: 'Pickup address',
            dropOffAddress: 'Drop-off address',
            scheduledAt: DateTime(2026, 10, 13, 9),
            status: TripStatus.cancelled,
            refundStatus: RefundStatus.feeCharged,
            cancellationBreakdown: const CancellationBreakdown(amount: 15),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(
      find.text('A cancellation fee of \$15 was charged.'),
      findsOneWidget,
    );
    expect(find.text('No cancellation charge'), findsNothing);
  });

  testWidgets('cancelled trip shows the cancelled view', (tester) async {
    await tester.pumpWidget(
      authApp(CancelTripScreen(trip: trip('t1', TripStatus.cancelled))),
    );
    await tester.pumpAndSettle();
    for (final key in [
      TripHistoryWidgetKeys.cancelPage,
      TripHistoryWidgetKeys.cancelTitleText,
      TripHistoryWidgetKeys.cancelSubtitleText,
      TripHistoryWidgetKeys.cancelViewDetailsButton,
      TripHistoryWidgetKeys.cancelBackToPastButton,
    ]) {
      expect(
        find.byKey(key, skipOffstage: false),
        findsOneWidget,
        reason: '$key',
      );
    }
    expect(find.text('This ride was cancelled'), findsOneWidget);
    expect(find.text('No cancellation charge'), findsOneWidget);
    expect(find.byKey(TripHistoryWidgetKeys.cancelConfirmButton), findsNothing);
    expect(
      find.byKey(TripHistoryWidgetKeys.cancelKeepRideButton),
      findsNothing,
    );
  });

  testWidgets('a ?tab= update switches the Trip History tab', (tester) async {
    await getIt.reset();
    HydratedBloc.storage = InMemoryHydratedStorage();
    getIt.registerFactory(() => cubitWith(const TripHistoryState()));
    await tester.pumpWidget(authApp(const TripHistoryScreen()));
    await tester.pumpAndSettle();
    expect(
      find.byKey(TripHistoryWidgetKeys.upcomingEmptyState),
      findsOneWidget,
    );

    await tester.pumpWidget(
      authApp(const TripHistoryScreen(initialTab: TripHistoryTab.past)),
    );
    await tester.pumpAndSettle();
    expect(find.byKey(TripHistoryWidgetKeys.pastEmptyState), findsOneWidget);
    expect(TripHistoryTab.tryParse('past'), TripHistoryTab.past);
    expect(TripHistoryTab.tryParse('nope'), isNull);
  });

  testWidgets('Trip loading page key is wired (opened by id only)', (
    tester,
  ) async {
    await getIt.reset();
    HydratedBloc.storage = InMemoryHydratedStorage();
    getIt.registerFactoryParam<TripDetailsCubit, String, void>(
      (id, _) => TripDetailsCubit(
        tripId: id,
        bookingUpdates: BookingUpdatesUseCase(_PendingUpdates()),
        rideTracking: fakeRideTracking(),
      ),
    );
    await tester.pumpWidget(
      authApp(
        TripScope(tripId: 't1', builder: (_, _) => const SizedBox.shrink()),
      ),
    );
    await tester.pump();
    expect(find.byKey(TripHistoryWidgetKeys.tripLoadingPage), findsOneWidget);
  });
}

/// Active Ride under its trip's [TripDetailsCubit], as `TripScope` gives it.
Widget _activeRide(TripEntity trip) {
  HydratedBloc.storage = InMemoryHydratedStorage();
  return BlocProvider(
    create: (_) => TripDetailsCubit(
      tripId: trip.id,
      bookingUpdates: BookingUpdatesUseCase(FakeBookingUpdatesRepository()),
      rideTracking: fakeRideTracking(),
    ),
    child: ActiveRideScreen(trip: trip),
  );
}

/// A fetch that never answers: the trip stays loading.
class _PendingUpdates extends FakeBookingUpdatesRepository {
  @override
  Future<Either<Exception, BookingEntity>> refresh(String bookingId) =>
      Completer<Either<Exception, BookingEntity>>().future;
}
