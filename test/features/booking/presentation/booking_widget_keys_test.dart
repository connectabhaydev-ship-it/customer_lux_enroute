import 'dart:async';

import 'package:customer_lux_enroute/core/design_system/design_system.dart';
import 'package:customer_lux_enroute/core/enums/enums.dart';
import 'package:customer_lux_enroute/core/localization/l10n/app_localizations.dart';
import 'package:customer_lux_enroute/core/services/services.dart';
import 'package:customer_lux_enroute/core/widget_keys/widget_keys.dart';
import 'package:customer_lux_enroute/core/widgets/widgets.dart';
import 'package:customer_lux_enroute/features/auth/domain/use_cases/auth_use_case.dart';
import 'package:customer_lux_enroute/features/booking/domain/entities/booking_draft.dart';
import 'package:customer_lux_enroute/features/booking/domain/entities/fare_estimate.dart';
import 'package:customer_lux_enroute/features/booking/domain/use_cases/booking_use_case.dart';
import 'package:customer_lux_enroute/features/booking/presentation/args/booking_confirmation_args.dart';
import 'package:customer_lux_enroute/features/booking/presentation/args/choose_location_args.dart';
import 'package:customer_lux_enroute/features/booking/presentation/args/choose_vehicle_args.dart';
import 'package:customer_lux_enroute/features/booking/presentation/args/pickup_date_time_args.dart';
import 'package:customer_lux_enroute/features/booking/presentation/args/ride_summary_args.dart';
import 'package:customer_lux_enroute/features/booking/presentation/bloc/booking_request_cubit.dart';
import 'package:customer_lux_enroute/features/booking/presentation/bloc/choose_location_cubit.dart';
import 'package:customer_lux_enroute/features/booking/presentation/bloc/choose_vehicle_cubit.dart';
import 'package:customer_lux_enroute/features/booking/presentation/bloc/pickup_date_time_cubit.dart';
import 'package:customer_lux_enroute/features/booking/presentation/bloc/ride_summary_cubit.dart';
import 'package:customer_lux_enroute/features/booking/presentation/booking_routes.dart';
import 'package:customer_lux_enroute/features/booking/presentation/screens/booking_confirmation_screen.dart';
import 'package:customer_lux_enroute/features/booking/presentation/screens/booking_request_screen.dart';
import 'package:customer_lux_enroute/features/booking/presentation/screens/choose_location_screen.dart';
import 'package:customer_lux_enroute/features/booking/presentation/screens/choose_on_map_screen.dart';
import 'package:customer_lux_enroute/features/booking/presentation/screens/choose_vehicle_screen.dart';
import 'package:customer_lux_enroute/features/booking/presentation/screens/pickup_date_time_screen.dart';
import 'package:customer_lux_enroute/features/booking/presentation/screens/ride_summary_screen.dart';
import 'package:customer_lux_enroute/features/profile/domain/use_cases/card_use_case.dart';
import 'package:customer_lux_enroute/injection_container.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../support/auth_test_harness.dart';
import '../../../support/fake_booking_repository.dart';
import '../../../support/fake_booking_updates_repository.dart';
import '../../../support/fake_map_services.dart';
import '../../../support/fake_vehicle_options.dart';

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
        BookingWidgetKeys.backButton,
        CommonWidgetKeys.mapRecenterButton,
        CommonWidgetKeys.draggableSheet,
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

      // Airport pickup reveals the terminal, flight and Meet & Greet fields.
      expect(find.byKey(BookingWidgetKeys.flightNumberField), findsNothing);
      await tester.ensureVisible(
        find.byKey(BookingWidgetKeys.airportPickupCheckbox),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(BookingWidgetKeys.airportPickupCheckbox));
      await tester.pumpAndSettle();
      for (final key in [
        BookingWidgetKeys.airportTerminalField,
        BookingWidgetKeys.flightNumberField,
        BookingWidgetKeys.meetAndGreetCheckbox,
      ]) {
        expect(find.byKey(key), findsOneWidget, reason: '$key');
      }

      // Hourly swaps the drop-off field for the hours picker.
      await tester.tap(
        find.byKey(CommonWidgetKeys.segment(BookingType.hourly.name)),
      );
      await tester.pumpAndSettle();
      expect(find.byKey(BookingWidgetKeys.dropOffField), findsNothing);
      expect(find.byKey(BookingWidgetKeys.hoursField), findsOneWidget);
      expect(find.byKey(BookingWidgetKeys.hourlyChargeBanner), findsOneWidget);

      // Continue on an incomplete form shows the missing fields.
      await tester.ensureVisible(find.byKey(BookingWidgetKeys.continueButton));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(BookingWidgetKeys.continueButton));
      await tester.pumpAndSettle();
      for (final error in [
        'Please select the hours',
        'Please select the pickup date & time',
        'Terminal number is required',
        'Flight number is required',
      ]) {
        expect(find.text(error), findsOneWidget, reason: error);
      }

      // The hours sheet offers the settings' 2 / 3 / 4 hours; the field shows
      // the choice.
      await tester.ensureVisible(find.byKey(BookingWidgetKeys.hoursField));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(BookingWidgetKeys.hoursField));
      await tester.pumpAndSettle();
      for (final key in [
        CommonWidgetKeys.optionSheet,
        CommonWidgetKeys.optionSheetTitle,
        BookingWidgetKeys.hoursOption(2),
        BookingWidgetKeys.hoursOption(3),
        BookingWidgetKeys.hoursOption(4),
      ]) {
        expect(find.byKey(key), findsOneWidget, reason: '$key');
      }
      await tester.tap(find.byKey(BookingWidgetKeys.hoursOption(3)));
      await tester.pumpAndSettle();
      expect(find.text('3 hours include 60 miles'), findsOneWidget);
      expect(find.text('Please select the hours'), findsNothing);
    },
  );

  testWidgets('Continue with an empty pickup shows its error and stays', (
    tester,
  ) async {
    await setUpAuthScreens();
    await getIt.unregister<BookingRequestCubit>();
    getIt.registerFactory(
      () => BookingRequestCubit(
        locationService: getIt(),
        mapsService: FakeMapsService(hasAddress: false),
      ),
    );
    await tester.pumpWidget(authApp(const BookingRequestScreen()));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.byKey(BookingWidgetKeys.continueButton));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(BookingWidgetKeys.continueButton));
    await tester.pumpAndSettle();
    expect(find.text('Please select a pickup location'), findsOneWidget);
    expect(find.byKey(BookingWidgetKeys.page), findsOneWidget);
  });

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
    await getIt.unregister<ChooseLocationCubit>();
    getIt.registerFactory(
      () => ChooseLocationCubit(
        mapsService: getIt(),
        bookingUseCase: BookingUseCase(
          FakeBookingRepository(recentDropOffs: [recent]),
        ),
      ),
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
      BookingWidgetKeys.chooseLocationPickupMapIcon,
      BookingWidgetKeys.chooseLocationDropOffMapIcon,
      BookingWidgetKeys.chooseLocationPickupClearIcon,
      BookingWidgetKeys.recentDestinationsText,
      BookingWidgetKeys.recentDestinationTile('r1'),
    ]) {
      expect(find.byKey(key), findsOneWidget, reason: '$key');
    }

    // Empty drop-off → no clear icon; typing shows it, tapping empties it.
    expect(
      find.byKey(BookingWidgetKeys.chooseLocationDropOffClearIcon),
      findsNothing,
    );
    final dropOff = find.byKey(BookingWidgetKeys.chooseLocationDropOffField);
    await tester.enterText(dropOff, 'Tim');
    await tester.pumpAndSettle();
    await tester.tap(
      find.byKey(BookingWidgetKeys.chooseLocationDropOffClearIcon),
    );
    await tester.pumpAndSettle();
    expect(
      find.byKey(BookingWidgetKeys.chooseLocationDropOffClearIcon),
      findsNothing,
    );

    await tester.enterText(dropOff, 'Times');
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

    // The dot is centred on the place name's (single) line.
    expect(
      tester.getCenter(find.byType(RouteDot)).dy,
      moreOrLessEquals(
        tester
            .getCenter(find.byKey(BookingWidgetKeys.chooseOnMapPlaceNameText))
            .dy,
        epsilon: 1,
      ),
    );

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
      authApp(ChooseVehicleScreen(args: ChooseVehicleArgs(draft: _draft))),
    );
    await tester.pumpAndSettle();

    final [sedan, suv] = FakeVehicleOptions.options;
    for (final key in [
      BookingWidgetKeys.chooseVehiclePage,
      BookingWidgetKeys.chooseVehicleRouteSummary,
      BookingWidgetKeys.vehicleCard(sedan.id),
      BookingWidgetKeys.vehicleCard(suv.id),
      BookingWidgetKeys.chooseVehicleBookNowButton,
    ]) {
      expect(find.byKey(key), findsOneWidget, reason: '$key');
    }
    // Point-to-point: pickup and drop-off are both shown.
    expect(find.text('Home'), findsOneWidget);
    expect(find.text('TechHub'), findsOneWidget);

    final cubit = BlocProvider.of<ChooseVehicleCubit>(
      tester.element(find.byKey(BookingWidgetKeys.chooseVehicleRouteSummary)),
    );
    expect(cubit.state.selectedId, sedan.id);
    final suvCard = find.byKey(BookingWidgetKeys.vehicleCard(suv.id));
    await tester.ensureVisible(suvCard);
    await tester.pumpAndSettle();
    await tester.tap(suvCard);
    await tester.pumpAndSettle();
    expect(cubit.state.selectedId, suv.id);

    // ⓘ opens the vehicle info dialog; ✕ closes it.
    final info = find.byKey(BookingWidgetKeys.vehicleInfoButton(suv.id));
    await tester.ensureVisible(info);
    await tester.tap(info);
    await tester.pumpAndSettle();
    for (final key in [
      BookingWidgetKeys.vehicleInfoDialog,
      BookingWidgetKeys.vehicleInfoCloseButton,
      BookingWidgetKeys.vehicleInfoNameText,
      BookingWidgetKeys.vehicleInfoSubtitleText,
      BookingWidgetKeys.vehicleInfoPerksList,
    ]) {
      expect(find.byKey(key), findsOneWidget, reason: '$key');
    }
    await tester.tap(find.byKey(BookingWidgetKeys.vehicleInfoCloseButton));
    await tester.pumpAndSettle();
    expect(find.byKey(BookingWidgetKeys.vehicleInfoDialog), findsNothing);
  });

  testWidgets('Choose vehicle empty state keys are wired', (tester) async {
    await setUpAuthScreens();
    await getIt.unregister<ChooseVehicleCubit>();
    getIt.registerFactory(
      () => ChooseVehicleCubit(
        bookingUseCase: BookingUseCase(
          FakeBookingRepository()..failure = Exception('offline'),
        ),
      ),
    );
    await tester.pumpWidget(
      authApp(ChooseVehicleScreen(args: ChooseVehicleArgs(draft: _draft))),
    );
    await tester.pumpAndSettle();

    for (final key in [
      BookingWidgetKeys.chooseVehicleEmptyState,
      BookingWidgetKeys.chooseVehicleRetryButton,
    ]) {
      expect(find.byKey(key), findsOneWidget, reason: '$key');
    }
  });

  testWidgets('Ride Summary keys are wired; the default card is selected', (
    tester,
  ) async {
    await setUpAuthScreens();
    await tester.pumpWidget(
      authApp(
        RideSummaryScreen(
          args: RideSummaryArgs(
            draft: _airportDraft,
            vehicle: FakeVehicleOptions.options.last,
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    for (final key in [
      BookingWidgetKeys.rideSummaryPage,
      BookingWidgetKeys.rideSummaryVehicleRow,
      BookingWidgetKeys.rideSummaryDateTimeText,
      BookingWidgetKeys.rideSummaryDateTimeEditIcon,
      BookingWidgetKeys.rideSummaryRouteBox,
      BookingWidgetKeys.rideSummaryPickupEditIcon,
      BookingWidgetKeys.rideSummaryDropOffEditIcon,
      BookingWidgetKeys.rideSummaryNameField,
      BookingWidgetKeys.rideSummaryNameEditLink,
      BookingWidgetKeys.rideSummaryNotesField,
      BookingWidgetKeys.rideSummaryTerminalRow,
      BookingWidgetKeys.rideSummaryFlightNumberRow,
      BookingWidgetKeys.rideSummaryAirportCard,
      BookingWidgetKeys.rideSummaryAirportEditIcon,
      BookingWidgetKeys.rideSummaryMeetAndGreetRow,
      BookingWidgetKeys.rideSummaryBoosterSeatRow,
      BookingWidgetKeys.rideSummaryFareRow('baseFare'),
      BookingWidgetKeys.rideSummaryFareRow('meetAndGreetService'),
      BookingWidgetKeys.rideSummaryFareRow('distance'),
      BookingWidgetKeys.rideSummaryFareSubtotalRow,
      BookingWidgetKeys.rideSummaryFareRow('couponDiscount'),
      BookingWidgetKeys.rideSummaryFareTotalRow,
      BookingWidgetKeys.rideSummaryAddCardLink,
      BookingWidgetKeys.rideSummaryCardTile('fake-card'),
      BookingWidgetKeys.rideSummaryContinueButton,
    ]) {
      expect(find.byKey(key), findsOneWidget, reason: '$key');
    }
    expect(find.text('Test User'), findsOneWidget);
    expect(find.text('T4'), findsOneWidget);
    expect(find.text('AA100'), findsOneWidget);
    Finder within(Key key, String text) =>
        find.descendant(of: find.byKey(key), matching: find.text(text));
    expect(
      within(BookingWidgetKeys.rideSummaryVehicleRow, r'$80.00'),
      findsOne,
    );
    expect(
      within(BookingWidgetKeys.rideSummaryFareRow('baseFare'), r'$20.00'),
      findsOne,
    );
    expect(
      within(
        BookingWidgetKeys.rideSummaryFareRow('meetAndGreetService'),
        'Included with SUV',
      ),
      findsOne,
    );
    expect(
      within(BookingWidgetKeys.rideSummaryFareSubtotalRow, r'$90.00'),
      findsOne,
    );
    expect(
      find.descendant(
        of: find.byKey(BookingWidgetKeys.rideSummaryFareRow('couponDiscount')),
        matching: find.textContaining(RegExp(r'^-.*10')),
      ),
      findsOne,
    );
    expect(
      within(BookingWidgetKeys.rideSummaryFareTotalRow, r'$80.00'),
      findsOne,
    );
    final cubit = BlocProvider.of<RideSummaryCubit>(
      tester.element(find.byKey(BookingWidgetKeys.rideSummaryNameField)),
    );
    expect(cubit.state.selectedCardId, 'fake-card');

    // The name is locked until "Edit" unlocks it; notes are editable.
    TextField field(Key key) => tester.widget<TextField>(
      find.descendant(of: find.byKey(key), matching: find.byType(TextField)),
    );
    expect(field(BookingWidgetKeys.rideSummaryNameField).readOnly, isTrue);
    expect(field(BookingWidgetKeys.rideSummaryNotesField).readOnly, isFalse);
    await tester.ensureVisible(
      find.byKey(BookingWidgetKeys.rideSummaryNameEditLink),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(BookingWidgetKeys.rideSummaryNameEditLink));
    await tester.pumpAndSettle();
    expect(field(BookingWidgetKeys.rideSummaryNameField).readOnly, isFalse);
    expect(find.byKey(BookingWidgetKeys.rideSummaryNameEditLink), findsNothing);
  });

  testWidgets('Airport details sheet keys are wired; Save updates the card', (
    tester,
  ) async {
    await setUpAuthScreens();
    await tester.pumpWidget(
      authApp(
        RideSummaryScreen(
          args: RideSummaryArgs(
            draft: _airportDraft,
            vehicle: FakeVehicleOptions.options.last,
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    await tester.ensureVisible(
      find.byKey(BookingWidgetKeys.rideSummaryAirportEditIcon),
    );
    await tester.tap(find.byKey(BookingWidgetKeys.rideSummaryAirportEditIcon));
    await tester.pumpAndSettle();
    for (final key in [
      BookingWidgetKeys.airportSheet,
      BookingWidgetKeys.airportSheetTerminalField,
      BookingWidgetKeys.airportSheetFlightNumberField,
      BookingWidgetKeys.airportSheetSaveButton,
    ]) {
      expect(find.byKey(key), findsOneWidget, reason: key.value);
    }
    await tester.enterText(
      find.byKey(BookingWidgetKeys.airportSheetFlightNumberField),
      'LX99',
    );
    await tester.tap(find.byKey(BookingWidgetKeys.airportSheetSaveButton));
    await tester.pumpAndSettle();
    expect(find.byKey(BookingWidgetKeys.airportSheet), findsNothing);
    expect(find.text('LX99'), findsOneWidget);
  });

  testWidgets('Ride Summary without a card: empty state, Continue disabled', (
    tester,
  ) async {
    await setUpAuthScreens();
    await getIt.unregister<RideSummaryCubit>();
    getIt.registerFactory(
      () => RideSummaryCubit(
        bookingUseCase: BookingUseCase(FakeBookingRepository()),
        bookingUpdates: fakeBookingUpdates(),
        cardUseCase: CardUseCase(FakeCardRepository()),
        authUseCase: getIt<AuthUseCase>(),
      ),
    );
    await tester.pumpWidget(
      authApp(
        RideSummaryScreen(
          args: RideSummaryArgs(
            draft: _airportDraft,
            vehicle: FakeVehicleOptions.options.last,
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(
      find.byKey(BookingWidgetKeys.rideSummaryNoCardsState),
      findsOneWidget,
    );
    expect(
      find.byKey(BookingWidgetKeys.rideSummaryNoCardsButton),
      findsOneWidget,
    );
    expect(find.text('No Saved Cards'), findsOneWidget);
    expect(find.byKey(BookingWidgetKeys.rideSummaryAddCardLink), findsNothing);
    final button = tester.widget<AppButton>(
      find.byKey(BookingWidgetKeys.rideSummaryContinueButton),
    );
    expect(button.onPressed, isNull);
  });

  testWidgets('Ride Summary shows the booked hours (hourly)', (tester) async {
    await setUpAuthScreens();
    await tester.pumpWidget(
      authApp(
        RideSummaryScreen(
          args: RideSummaryArgs(
            draft: BookingDraft(
              type: BookingType.hourly,
              pickup: _draft.pickup,
              bookedHours: 3,
              scheduledAt: _pickupAt,
            ),
            vehicle: FakeVehicleOptions.options.last,
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    // Booked hours on their own line, editable like the time.
    String hoursText() => tester
        .widget<Text>(find.byKey(BookingWidgetKeys.rideSummaryHoursText))
        .textSpan!
        .toPlainText();
    expect(hoursText(), contains('3 hours'));
    await tester.tap(find.byKey(BookingWidgetKeys.rideSummaryHoursEditIcon));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(BookingWidgetKeys.hoursOption(4)));
    await tester.pumpAndSettle();
    expect(hoursText(), contains('4 hours'));
    // Editable here: shown unticked when not chosen.
    expect(
      tester
          .widget<AppCheckbox>(
            find.byKey(BookingWidgetKeys.rideSummaryBoosterSeatRow),
          )
          .value,
      isFalse,
    );
    // Customer Details and Notes show even without meet & greet.
    expect(find.text('Customer Details'), findsOneWidget);
    expect(find.byKey(BookingWidgetKeys.rideSummaryNameField), findsOneWidget);
    expect(find.text('Notes'), findsOneWidget);
  });

  testWidgets('Booking confirmation keys are wired', (tester) async {
    await setUpAuthScreens();
    await tester.pumpWidget(
      authApp(
        BookingConfirmationScreen(
          args: BookingConfirmationArgs(
            bookingId: 'fake-booking',
            vehicle: FakeVehicleOptions.options.last.withEstimate(
              const FareEstimate(amount: 120),
            ),
            draft: BookingDraft(
              type: BookingType.pointToPoint,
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
      ),
    );
    await tester.pumpAndSettle();

    for (final key in [
      BookingWidgetKeys.confirmationPage,
      BookingWidgetKeys.confirmationTitleText,
      BookingWidgetKeys.confirmationRoute,
      BookingWidgetKeys.confirmationDateTimeText,
      BookingWidgetKeys.confirmationStatus,
      BookingWidgetKeys.confirmationAmountText,
      BookingWidgetKeys.confirmationHomeButton,
      BookingWidgetKeys.confirmationCancelButton,
    ]) {
      expect(find.byKey(key), findsOneWidget, reason: '$key');
    }
    expect(find.text('Your SUV Ride is booked.'), findsOneWidget);
    expect(find.text('Tue,\u00A013\u00A0Oct · 9:00\u00A0AM'), findsOneWidget);
  });

  testWidgets('Cancel Ride on the confirmation opens the Cancel Ride page', (
    tester,
  ) async {
    await setUpAuthScreens();
    // Booking routes open on the app's root navigator.
    if (!getIt.isRegistered<BaseNavigationService>()) {
      getIt.registerLazySingleton<BaseNavigationService>(NavigationService.new);
    }
    final router = GoRouter(
      navigatorKey: navigationService.navigatorStateKey,
      initialLocation: BookingRequestScreen.routeName,
      routes: BookingRoutes.routes,
    );
    await tester.pumpWidget(
      MaterialApp.router(
        theme: AppLightTheme.theme,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        routerConfig: router,
      ),
    );
    await tester.pumpAndSettle();
    unawaited(
      router.push<void>(
        BookingConfirmationScreen.routeName,
        extra: BookingConfirmationArgs(
          bookingId: 'fake-booking',
          vehicle: FakeVehicleOptions.options.last,
          draft: BookingDraft(
            type: BookingType.hourly,
            pickup: const PlaceAddress(
              name: 'JFK Airport',
              address: '',
              point: FakeLocationService.here,
            ),
            bookedHours: 2,
            scheduledAt: DateTime(2026, 10, 13, 9),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    // The buttons scroll with the content.
    await tester.ensureVisible(
      find.byKey(BookingWidgetKeys.confirmationCancelButton),
    );
    await tester.tap(find.byKey(BookingWidgetKeys.confirmationCancelButton));
    await tester.pumpAndSettle();
    expect(find.byKey(TripHistoryWidgetKeys.cancelPage), findsOneWidget);
    expect(find.text('JFK Airport'), findsOneWidget);
  });

  testWidgets('Pickup date keys are wired; picking a day and slot', (
    tester,
  ) async {
    await setUpAuthScreens();
    final now = DateTime(2026, 7, 18, 10, 10);
    if (getIt.isRegistered<PickupDateTimeCubit>()) {
      await getIt.unregister<PickupDateTimeCubit>();
    }
    getIt.registerFactory(
      () => PickupDateTimeCubit(
        bookingUseCase: BookingUseCase(FakeBookingRepository()),
        now: () => now,
      ),
    );
    await tester.pumpWidget(
      authApp(
        PickupDateTimeScreen(
          args: PickupDateTimeArgs(initial: DateTime(2026, 7, 20, 13)),
        ),
      ),
    );
    await tester.pumpAndSettle();

    for (final key in [
      BookingWidgetKeys.pickupDateTimePage,
      BookingWidgetKeys.pickupDateTimeCalendar,
      BookingWidgetKeys.pickupDateTimeEventText,
      BookingWidgetKeys.pickupDateTimeScheduleButton,
      BookingWidgetKeys.pickupDateTimeTimeField,
      CommonWidgetKeys.calendarMonthText,
      CommonWidgetKeys.calendarPreviousMonthButton,
      CommonWidgetKeys.calendarNextMonthButton,
      CommonWidgetKeys.calendarDay('2026-07-20'),
    ]) {
      expect(find.byKey(key), findsOneWidget, reason: '$key');
    }
    expect(find.text('July\u00A02026'), findsOneWidget);
    expect(find.text('Mon'), findsOneWidget);

    final cubit = BlocProvider.of<PickupDateTimeCubit>(
      tester.element(find.byKey(BookingWidgetKeys.pickupDateTimeCalendar)),
    );
    expect(cubit.state.selected, DateTime(2026, 7, 20, 13));

    // Today keeps the chosen time when it's bookable; past days can't be
    // picked.
    await tester.tap(find.byKey(CommonWidgetKeys.calendarDay('2026-07-18')));
    await tester.pumpAndSettle();
    expect(cubit.state.selected, DateTime(2026, 7, 18, 13));
    expect(cubit.isTooSoon(cubit.timeOnDay(11, 17)), isTrue);
    expect(cubit.isTooSoon(cubit.timeOnDay(12, 17)), isFalse);

    // The time field opens the clock dial.
    final field = find.byKey(BookingWidgetKeys.pickupDateTimeTimeField);
    await tester.ensureVisible(field);
    await tester.tap(field);
    await tester.pumpAndSettle();
    expect(find.byType(TimePickerDialog), findsOneWidget);
    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();
    expect(cubit.state.selected, DateTime(2026, 7, 18, 13));

    // A time under 2 h ahead can be chosen; Schedule shows the too-soon
    // dialog and stays on the screen.
    cubit.selectTime(cubit.timeOnDay(11, 17));
    await tester.pumpAndSettle();
    final schedule = find.byKey(BookingWidgetKeys.pickupDateTimeScheduleButton);
    await tester.ensureVisible(schedule);
    await tester.tap(schedule);
    await tester.pumpAndSettle();
    expect(
      find.byKey(BookingWidgetKeys.pickupDateTimeTooSoonDialog),
      findsOneWidget,
    );
    await tester.tap(find.byKey(CommonWidgetKeys.dialogConfirmButton));
    await tester.pumpAndSettle();
    expect(
      find.byKey(BookingWidgetKeys.pickupDateTimeTooSoonDialog),
      findsNothing,
    );
    await tester.tap(find.byKey(CommonWidgetKeys.calendarDay('2026-07-17')));
    await tester.pumpAndSettle();
    expect(cubit.state.day, DateTime(2026, 7, 18));
  });
}

final _draft = BookingDraft(
  type: BookingType.pointToPoint,
  pickup: const PlaceAddress(
    name: 'Home',
    address: '',
    point: FakeLocationService.here,
  ),
  dropOff: const PlaceAddress(
    name: 'TechHub',
    address: '',
    point: GeoPoint(40.64, -73.77),
  ),
  scheduledAt: _pickupAt,
);

final _pickupAt = DateTime(2026, 10, 13, 9);

final _airportDraft = BookingDraft(
  type: _draft.type,
  pickup: _draft.pickup,
  dropOff: _draft.dropOff,
  scheduledAt: _pickupAt,
  boosterSeat: true,
  airportPickup: true,
  airportTerminal: 'T4',
  flightNumber: 'AA100',
  meetAndGreet: true,
);
