import 'dart:async';

import 'package:customer_lux_enroute/core/enums/enums.dart';
import 'package:customer_lux_enroute/core/services/location_service/geo_point.dart';
import 'package:customer_lux_enroute/core/services/maps_service/place_address.dart';
import 'package:customer_lux_enroute/core/widget_keys/widget_keys.dart';
import 'package:customer_lux_enroute/features/booking/data/fake/fake_vehicle_options.dart';
import 'package:customer_lux_enroute/features/booking/presentation/args/booking_confirmation_args.dart';
import 'package:customer_lux_enroute/features/booking/presentation/args/choose_location_args.dart';
import 'package:customer_lux_enroute/features/booking/presentation/args/choose_vehicle_args.dart';
import 'package:customer_lux_enroute/features/booking/presentation/bloc/choose_location_cubit.dart';
import 'package:customer_lux_enroute/features/booking/presentation/bloc/choose_vehicle_cubit.dart';
import 'package:customer_lux_enroute/features/booking/presentation/screens/booking_confirmation_screen.dart';
import 'package:customer_lux_enroute/features/booking/presentation/screens/booking_request_screen.dart';
import 'package:customer_lux_enroute/features/booking/presentation/screens/choose_location_screen.dart';
import 'package:customer_lux_enroute/features/booking/presentation/screens/choose_on_map_screen.dart';
import 'package:customer_lux_enroute/features/booking/presentation/screens/choose_vehicle_screen.dart';
import 'package:customer_lux_enroute/injection_container.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../support/auth_test_harness.dart';
import '../../../support/fake_map_services.dart';

void main() {
  testWidgets(
    'BookingWidgetKeys are wired; pickup starts at current location',
    (tester) async {
      await setUpAuthScreens();
      await tester.pumpWidget(authApp(const BookingRequestScreen()));
      await tester.pumpAndSettle();

      for (final key in [
        BookingWidgetKeys.page,
        BookingWidgetKeys.map,
        BookingWidgetKeys.typeControl,
        BookingWidgetKeys.whereToText,
        BookingWidgetKeys.pickupField,
        BookingWidgetKeys.dropOffField,
        BookingWidgetKeys.dateTimeField,
        BookingWidgetKeys.boosterSeatCheckbox,
        BookingWidgetKeys.airportPickupCheckbox,
        BookingWidgetKeys.continueButton,
      ]) {
        expect(find.byKey(key), findsOneWidget, reason: '$key');
      }
      // FakeMapsService.addressAt → "203, Phase 8B, Sector 74".
      expect(find.text('203, Phase 8B, Sector 74'), findsOneWidget);

      // Hourly swaps the drop-off field for the hours picker.
      await tester.tap(
        find.byKey(CommonWidgetKeys.segment(BookingType.hourly.name)),
      );
      await tester.pumpAndSettle();
      expect(find.byKey(BookingWidgetKeys.dropOffField), findsNothing);
      expect(find.byKey(BookingWidgetKeys.hoursField), findsOneWidget);
    },
  );

  testWidgets('Choose Locations keys are wired; search fills the drop-off', (
    tester,
  ) async {
    await setUpAuthScreens();
    const recent = PlaceAddress(
      placeId: 'r1',
      name: 'JFK Airport',
      address: 'Queens',
      point: GeoPoint(40.64, -73.77),
    );
    getIt
      ..unregister<ChooseLocationCubit>()
      ..registerFactory(
        () => ChooseLocationCubit(mapsService: getIt(), recent: [recent]),
      );
    ChosenLocations? result;
    // Pushed on top of an empty page, so it can pop with its result.
    await tester.pumpWidget(authApp(const SizedBox()));
    final navigator = tester.state<NavigatorState>(find.byType(Navigator));
    unawaited(
      navigator
          .push<ChosenLocations>(
            PageRouteBuilder(
              pageBuilder: (_, _, _) => const ChooseLocationScreen(
                args: ChooseLocationArgs(
                  focus: LocationField.dropOff,
                  pickup: PlaceAddress(
                    name: '203',
                    address: '',
                    point: FakeLocationService.here,
                  ),
                ),
              ),
            ),
          )
          .then((value) => result = value),
    );
    await tester.pumpAndSettle();

    for (final key in [
      BookingWidgetKeys.chooseLocationPage,
      BookingWidgetKeys.chooseLocationPickupField,
      BookingWidgetKeys.chooseLocationDropOffField,
      BookingWidgetKeys.chooseLocationMapButton,
      BookingWidgetKeys.recentDestinationsText,
      BookingWidgetKeys.recentDestinationTile('r1'),
    ]) {
      expect(find.byKey(key), findsOneWidget, reason: '$key');
    }

    await tester.enterText(
      find.byKey(BookingWidgetKeys.chooseLocationDropOffField),
      'Times',
    );
    await tester.pumpAndSettle();
    final tile = find.byKey(
      BookingWidgetKeys.placeSuggestionTile(FakeMapsService.suggestion.placeId),
    );
    expect(tile, findsOneWidget);
    await tester.tap(tile);
    await tester.pumpAndSettle();

    // Pickup was set and the drop-off chosen → the screen returns both.
    expect(result?.pickup.name, '203');
    expect(result?.dropOff?.name, 'Times Square');
  });

  testWidgets('Choose on map keys are wired', (tester) async {
    await setUpAuthScreens();
    await tester.pumpWidget(
      authApp(
        const ChooseOnMapScreen(
          args: ChooseOnMapArgs(
            field: LocationField.dropOff,
            initial: FakeLocationService.here,
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    for (final key in [
      BookingWidgetKeys.chooseOnMapPage,
      BookingWidgetKeys.chooseOnMapMap,
      BookingWidgetKeys.chooseOnMapPin,
      BookingWidgetKeys.chooseOnMapBackButton,
      BookingWidgetKeys.chooseOnMapTitleText,
      BookingWidgetKeys.chooseOnMapChangeButton,
      BookingWidgetKeys.chooseOnMapPlaceNameText,
      BookingWidgetKeys.chooseOnMapConfirmButton,
    ]) {
      expect(find.byKey(key), findsOneWidget, reason: '$key');
    }
  });

  testWidgets('Choose vehicle keys are wired; tapping a card selects it', (
    tester,
  ) async {
    await setUpAuthScreens();
    await tester.pumpWidget(
      authApp(
        const ChooseVehicleScreen(
          args: ChooseVehicleArgs(
            pickup: PlaceAddress(
              name: 'Home',
              address: '',
              point: FakeLocationService.here,
            ),
            dropOff: PlaceAddress(
              name: 'TechHub',
              address: '',
              point: GeoPoint(40.64, -73.77),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    final [sedan, suv] = FakeVehicleOptions.options;
    for (final key in [
      BookingWidgetKeys.chooseVehiclePage,
      BookingWidgetKeys.chooseVehicleTitleText,
      BookingWidgetKeys.chooseVehicleRouteSummary,
      BookingWidgetKeys.vehicleCard(sedan.id),
      BookingWidgetKeys.vehicleCard(suv.id),
      BookingWidgetKeys.chooseVehicleBookNowButton,
    ]) {
      expect(find.byKey(key), findsOneWidget, reason: '$key');
    }
    expect(find.text('Home → TechHub | 3.4km'), findsOneWidget);

    final cubit = BlocProvider.of<ChooseVehicleCubit>(
      tester.element(find.byKey(BookingWidgetKeys.chooseVehicleTitleText)),
    );
    expect(cubit.state.selectedId, sedan.id);
    await tester.tap(find.byKey(BookingWidgetKeys.vehicleCard(suv.id)));
    await tester.pumpAndSettle();
    expect(cubit.state.selectedId, suv.id);
  });

  testWidgets('Booking confirmation keys are wired', (tester) async {
    await setUpAuthScreens();
    await tester.pumpWidget(
      authApp(
        BookingConfirmationScreen(
          args: BookingConfirmationArgs(
            vehicle: FakeVehicleOptions.options.last,
            pickup: const PlaceAddress(
              name: 'JFK Airport',
              address: '',
              point: FakeLocationService.here,
            ),
            dropOff: const PlaceAddress(
              name: '24W, 24th Street',
              address: '',
              point: GeoPoint(40.74, -73.99),
            ),
            scheduledAt: DateTime(2026, 10, 13, 9),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    for (final key in [
      BookingWidgetKeys.confirmationPage,
      BookingWidgetKeys.confirmationTitleText,
      BookingWidgetKeys.confirmationRoute,
      BookingWidgetKeys.confirmationDateTimeText,
      BookingWidgetKeys.confirmationStatus,
      BookingWidgetKeys.confirmationShareButton,
      BookingWidgetKeys.confirmationCancelButton,
    ]) {
      expect(find.byKey(key), findsOneWidget, reason: '$key');
    }
    expect(find.text('Your SUV Ride is booked.'), findsOneWidget);
    expect(find.text('Tue, 13 Oct · 9:00 AM'), findsOneWidget);
  });
}
