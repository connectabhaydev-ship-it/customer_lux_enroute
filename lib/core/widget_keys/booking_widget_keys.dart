import 'package:flutter/foundation.dart';

/// Appium / `find.byKey` keys for the booking feature (`lib/features/booking`).
/// Every value starts with `booking_`.
///
/// Format (read by `tool/generate_key_mapping.py`): `// ══ Feature:` and
/// `// ── Screen: <name> | <path>` headers, and a `/// Element | Widget | Action`
/// line above each key (`| added YYYY-MM-DD` for keys after the 2026-12-01
/// rollout). Rules: docs/project/rules.md → "Appium widget keys"; guide: docs/project/widget-keys.md.
@immutable
abstract final class BookingWidgetKeys {
  const BookingWidgetKeys._();

  // ══ Feature: Booking

  // ── Screen: Where to | lib/features/booking/presentation/screens/booking_request_screen.dart
  /// Page root | Scaffold | wait | added 2026-12-02
  static const page = ValueKey<String>('booking_whereTo_page');

  /// Map with the route and pins | AppMap | read | added 2026-12-02
  static const map = ValueKey<String>('booking_whereTo_map');

  /// "Pickup / Drop Off" ↔ "Option for Hourly" switch (options: `common_segmentedControl_option_<type>`) | AppSegmentedControl | tap | added 2026-12-02
  static const typeControl = ValueKey<String>('booking_whereTo_typeControl');

  /// Floating back button above the sheet | AppCircleButton.back | tap | added 2026-12-03
  static const backButton = ValueKey<String>('booking_whereTo_backButton');

  /// "Where to?" title | Text | read | added 2026-12-02
  static const whereToText = ValueKey<String>('booking_whereTo_whereToText');

  /// "Enter Pickup Location" field | CustomFormField | type | added 2026-12-02
  static const pickupField = ValueKey<String>('booking_whereTo_pickupField');

  /// "Enter Dropoff Location" field (Pickup / Drop Off) | CustomFormField | type | added 2026-12-02
  static const dropOffField = ValueKey<String>('booking_whereTo_dropOffField');

  /// "Select Hours" field (Hourly) | AppSelectField | tap | added 2026-12-02
  static const hoursField = ValueKey<String>('booking_whereTo_hoursField');

  /// Hours option in the "Select Hours" sheet (admin's min → max by gap, e.g. 2 or 2.5) | AppOptionSheet row | tap | added 2026-12-03
  static ValueKey<String> hoursOption(num hours) =>
      ValueKey<String>('booking_whereTo_hoursOption_$hours');

  /// "Charged for all booked hours" warning (Hourly) | AppInfoBanner | read | added 2026-12-03
  static const hourlyChargeBanner = ValueKey<String>(
    'booking_whereTo_hourlyChargeBanner',
  );

  /// Pickup date and time field | AppSelectField | tap | added 2026-12-02
  static const dateTimeField = ValueKey<String>(
    'booking_whereTo_dateTimeField',
  );

  /// "Including Kids booster seat" | AppCheckbox | tap | added 2026-12-02
  static const boosterSeatCheckbox = ValueKey<String>(
    'booking_whereTo_boosterSeatCheckbox',
  );

  /// "Is it Airport Pickup Location" | AppCheckbox | tap | added 2026-12-02
  static const airportPickupCheckbox = ValueKey<String>(
    'booking_whereTo_airportPickupCheckbox',
  );

  /// Terminal number (airport pickup only) | CustomFormField | type | added 2026-12-03
  static const airportTerminalField = ValueKey<String>(
    'booking_whereTo_airportTerminalField',
  );

  /// Flight number (airport pickup only) | CustomFormField | type | added 2026-12-03
  static const flightNumberField = ValueKey<String>(
    'booking_whereTo_flightNumberField',
  );

  /// "Meet & Greet Service" (airport pickup only) | AppCheckbox | tap | added 2026-12-03
  static const meetAndGreetCheckbox = ValueKey<String>(
    'booking_whereTo_meetAndGreetCheckbox',
  );

  /// Continue (enabled once the form is complete) | AppButton | tap | added 2026-12-02
  static const continueButton = ValueKey<String>(
    'booking_whereTo_continueButton',
  );

  // ── Screen: Choose Locations | lib/features/booking/presentation/screens/choose_location_screen.dart
  /// Page root | Scaffold | wait | added 2026-12-02
  static const chooseLocationPage = ValueKey<String>(
    'booking_chooseLocation_page',
  );

  /// "Current Location" pickup field | CustomFormField | type | added 2026-12-02
  static const chooseLocationPickupField = ValueKey<String>(
    'booking_chooseLocation_pickupField',
  );

  /// "Where are you going?" drop-off field | CustomFormField | type | added 2026-12-02
  static const chooseLocationDropOffField = ValueKey<String>(
    'booking_chooseLocation_dropOffField',
  );

  // removed 2026-12-10: booking_chooseLocation_mapButton (replaced by the map icon in each field)

  /// Pickup field map icon (open the pin picker) | FieldIcon | tap | added 2026-12-10
  static const chooseLocationPickupMapIcon = ValueKey<String>(
    'booking_chooseLocation_pickupMapIcon',
  );

  /// Drop-off field map icon (open the pin picker) | FieldIcon | tap | added 2026-12-10
  static const chooseLocationDropOffMapIcon = ValueKey<String>(
    'booking_chooseLocation_dropOffMapIcon',
  );

  /// Pickup field clear icon (empty the field) | FieldIcon | tap | added 2026-12-21
  static const chooseLocationPickupClearIcon = ValueKey<String>(
    'booking_chooseLocation_pickupClearIcon',
  );

  /// Drop-off field clear icon (empty the field) | FieldIcon | tap | added 2026-12-21
  static const chooseLocationDropOffClearIcon = ValueKey<String>(
    'booking_chooseLocation_dropOffClearIcon',
  );

  /// Search suggestion by place id | AppTile | tap | added 2026-12-02
  static ValueKey<String> placeSuggestionTile(String placeId) =>
      ValueKey<String>('booking_chooseLocation_placeSuggestionTile_$placeId');

  /// "Recent Destinations" title | Text | read | added 2026-12-02
  static const recentDestinationsText = ValueKey<String>(
    'booking_chooseLocation_recentDestinationsText',
  );

  /// Recent destination by place id (long-press: remove) | AppTile | tap | added 2026-12-02
  static ValueKey<String> recentDestinationTile(String id) =>
      ValueKey<String>('booking_chooseLocation_recentDestinationTile_$id');

  // ── Screen: Choose on map | lib/features/booking/presentation/screens/choose_on_map_screen.dart
  /// Page root | Scaffold | wait | added 2026-12-02
  static const chooseOnMapPage = ValueKey<String>('booking_chooseOnMap_page');

  /// Map | AppMap | drag | added 2026-12-02
  static const chooseOnMapMap = ValueKey<String>('booking_chooseOnMap_map');

  /// Centre pin | SizedBox | read | added 2026-12-02
  static const chooseOnMapPin = ValueKey<String>('booking_chooseOnMap_pin');

  /// Back | AppCircleButton | tap | added 2026-12-02
  static const chooseOnMapBackButton = ValueKey<String>(
    'booking_chooseOnMap_backButton',
  );

  /// "Select your location" title | Text | read | added 2026-12-02
  static const chooseOnMapTitleText = ValueKey<String>(
    'booking_chooseOnMap_titleText',
  );

  /// "Change" (back to search) | AppButton | tap | added 2026-12-02
  static const chooseOnMapChangeButton = ValueKey<String>(
    'booking_chooseOnMap_changeButton',
  );

  /// Place name under the pin ("203") | Text | read | added 2026-12-02
  static const chooseOnMapPlaceNameText = ValueKey<String>(
    'booking_chooseOnMap_placeNameText',
  );

  /// Address under the pin | Text | read | added 2026-12-02
  static const chooseOnMapAddressText = ValueKey<String>(
    'booking_chooseOnMap_addressText',
  );

  /// "Select Pickup" / "Select Drop" | AppButton | tap | added 2026-12-02
  static const chooseOnMapConfirmButton = ValueKey<String>(
    'booking_chooseOnMap_confirmButton',
  );
  // ── Screen: Choose vehicle | lib/features/booking/presentation/screens/choose_vehicle_screen.dart
  /// Page root | Scaffold | wait | added 2026-12-02
  static const chooseVehiclePage = ValueKey<String>(
    'booking_chooseVehicle_page',
  );

  // removed 2026-12-11: booking_chooseVehicle_titleText (the app bar already shows the title)

  /// "Home → TechHub | 3.4km" route summary | Container | read | added 2026-12-02
  static const chooseVehicleRouteSummary = ValueKey<String>(
    'booking_chooseVehicle_routeSummary',
  );

  /// Vehicle card by vehicle id (tap selects) | PressableContainer | tap | added 2026-12-02
  static ValueKey<String> vehicleCard(String id) =>
      ValueKey<String>('booking_chooseVehicle_vehicleCard_$id');

  /// ⓘ on a vehicle card by vehicle id (opens the info dialog) | PressableContainer | tap | added 2026-12-12
  static ValueKey<String> vehicleInfoButton(String id) =>
      ValueKey<String>('booking_chooseVehicle_vehicleInfoButton_$id');

  /// "No rides available" (no vehicle for the trip, or loading failed) | AppEmptyState | read | added 2026-12-03
  static const chooseVehicleEmptyState = ValueKey<String>(
    'booking_chooseVehicle_emptyState',
  );

  /// Retry under the empty state | AppButton | tap | added 2026-12-03
  static const chooseVehicleRetryButton = ValueKey<String>(
    'booking_chooseVehicle_retryButton',
  );

  /// "Continue" (opens Ride Summary; was "Book Now", same key) | AppButton | tap | added 2026-12-02
  static const chooseVehicleBookNowButton = ValueKey<String>(
    'booking_chooseVehicle_bookNowButton',
  );

  // ── Screen: Vehicle info dialog | lib/features/booking/presentation/widgets/vehicle_info_dialog.dart
  /// Dialog root | VehicleInfoDialog | wait | added 2026-12-12
  static const vehicleInfoDialog = ValueKey<String>(
    'booking_vehicleInfo_dialog',
  );

  /// Close ✕ | AppCircleButton | tap | added 2026-12-12
  static const vehicleInfoCloseButton = ValueKey<String>(
    'booking_vehicleInfo_closeButton',
  );

  /// Vehicle name ("Sedan") | WordFitText | read | added 2026-12-14
  static const vehicleInfoNameText = ValueKey<String>(
    'booking_vehicleInfo_nameText',
  );

  /// Tagline ("(Most Popular)") | Text | read | added 2026-12-14
  static const vehicleInfoTaglineText = ValueKey<String>(
    'booking_vehicleInfo_taglineText',
  );

  /// Subtitle ("(Mercedes S class or similar)") | Text | read | added 2026-12-21
  static const vehicleInfoSubtitleText = ValueKey<String>(
    'booking_vehicleInfo_subtitleText',
  );

  /// "Max 3" passengers | Text | read | added 2026-12-12
  static const vehicleInfoPassengersText = ValueKey<String>(
    'booking_vehicleInfo_passengersText',
  );

  /// "Max 2" luggage | Text | read | added 2026-12-12
  static const vehicleInfoLuggageText = ValueKey<String>(
    'booking_vehicleInfo_luggageText',
  );

  /// Perks list (tick bullets) | Column | read | added 2026-12-12
  static const vehicleInfoPerksList = ValueKey<String>(
    'booking_vehicleInfo_perksList',
  );

  // ── Screen: Pickup date | lib/features/booking/presentation/screens/pickup_date_time_screen.dart
  /// Page root | Scaffold | wait | added 2026-12-02
  static const pickupDateTimePage = ValueKey<String>(
    'booking_pickupDateTime_page',
  );

  /// Calendar | AppCalendar | tap | added 2026-12-02
  static const pickupDateTimeCalendar = ValueKey<String>(
    'booking_pickupDateTime_calendar',
  );

  // removed 2026-12-23: booking_pickupDateTime_timeSlot_<HH:mm> (slot chips replaced by the clock picker)

  /// Pickup time field (opens the clock dial) | AppSelectField | tap | added 2026-12-23
  static const pickupDateTimeTimeField = ValueKey<String>(
    'booking_pickupDateTime_timeField',
  );

  /// "Pickup: July 20 at 11:00 AM" | Text | read | added 2026-12-02
  static const pickupDateTimeEventText = ValueKey<String>(
    'booking_pickupDateTime_eventText',
  );

  /// "Schedule" | AppButton | tap | added 2026-12-02
  static const pickupDateTimeScheduleButton = ValueKey<String>(
    'booking_pickupDateTime_scheduleButton',
  );

  /// Too-soon "Alert" dialog | AppDialog | wait | added 2026-12-23
  static const pickupDateTimeTooSoonDialog = ValueKey<String>(
    'booking_pickupDateTime_tooSoonDialog',
  );

  // ── Screen: Ride Summary | lib/features/booking/presentation/screens/ride_summary_screen.dart
  /// Page root | Scaffold | wait | added 2026-12-03
  static const rideSummaryPage = ValueKey<String>('booking_rideSummary_page');

  /// Car, vehicle name and fare below it | TripVehicleRow | read | added 2026-12-03
  static const rideSummaryVehicleRow = ValueKey<String>(
    'booking_rideSummary_vehicleRow',
  );

  /// Pickup date and time | Text | read | added 2026-12-03
  static const rideSummaryDateTimeText = ValueKey<String>(
    'booking_rideSummary_dateTimeText',
  );

  /// Pickup / drop-off with the time above | RouteCard | read | added 2026-12-03
  static const rideSummaryRouteBox = ValueKey<String>(
    'booking_rideSummary_routeBox',
  );

  /// Customer name (prefilled with the rider's name) | CustomFormField | type | added 2026-12-03
  static const rideSummaryNameField = ValueKey<String>(
    'booking_rideSummary_nameField',
  );

  /// Edit icon on the customer name (unlocks and focuses the field) | FieldIcon | tap | added 2026-12-03
  static const rideSummaryNameEditLink = ValueKey<String>(
    'booking_rideSummary_nameEditLink',
  );

  /// Edit icon on the pickup time (opens Pickup date) | PressableContainer | tap | added 2026-12-21
  static const rideSummaryDateTimeEditIcon = ValueKey<String>(
    'booking_rideSummary_dateTimeEditIcon',
  );

  /// Booked hours, with included miles (Hourly) | Text | read | added 2026-12-21
  static const rideSummaryHoursText = ValueKey<String>(
    'booking_rideSummary_hoursText',
  );

  /// Edit icon on the booked hours (opens Select Hours; Hourly) | PressableContainer | tap | added 2026-12-21
  static const rideSummaryHoursEditIcon = ValueKey<String>(
    'booking_rideSummary_hoursEditIcon',
  );

  /// Edit icon on Airport Details (opens the airport details sheet) | PressableContainer | tap | added 2026-12-21
  static const rideSummaryAirportEditIcon = ValueKey<String>(
    'booking_rideSummary_airportEditIcon',
  );

  /// Edit icon on the pickup stop (opens Choose Location) | PressableContainer | tap | added 2026-12-21
  static const rideSummaryPickupEditIcon = ValueKey<String>(
    'booking_rideSummary_pickupEditIcon',
  );

  /// Edit icon on the drop-off stop (opens Choose Location) | PressableContainer | tap | added 2026-12-21
  static const rideSummaryDropOffEditIcon = ValueKey<String>(
    'booking_rideSummary_dropOffEditIcon',
  );

  /// Notes for the driver | CustomFormField | type | added 2026-12-03
  static const rideSummaryNotesField = ValueKey<String>(
    'booking_rideSummary_notesField',
  );

  // removed 2026-12-16: booking_rideSummary_notesEditLink (no longer on the screen)

  // removed 2026-12-14: booking_rideSummary_hoursRow (booked hours moved into the date line, as on Trip Details)

  /// Airport terminal line (airport pickup) | AppDetailRow | read | added 2026-12-03
  static const rideSummaryTerminalRow = ValueKey<String>(
    'booking_rideSummary_terminalRow',
  );

  /// Flight number line (airport pickup) | AppDetailRow | read | added 2026-12-03
  static const rideSummaryFlightNumberRow = ValueKey<String>(
    'booking_rideSummary_flightNumberRow',
  );

  /// "Meet & Greet Service" tick (airport pickup; changes re-estimate the fare) | AppCheckbox | tap | added 2026-12-03
  static const rideSummaryMeetAndGreetRow = ValueKey<String>(
    'booking_rideSummary_meetAndGreetRow',
  );

  /// "Kids Booster Seat" tick (changes re-estimate the fare) | AppCheckbox | tap | added 2026-12-03
  static const rideSummaryBoosterSeatRow = ValueKey<String>(
    'booking_rideSummary_boosterSeatRow',
  );

  /// Airport details card (terminal, flight) | AppSectionCard | read | added 2026-12-14
  static const rideSummaryAirportCard = ValueKey<String>(
    'booking_rideSummary_airportCard',
  );

  /// Fare breakdown line, by its charge key | AppDetailRow | read | added 2026-12-04
  static ValueKey<String> rideSummaryFareRow(String fareType) =>
      ValueKey<String>('booking_rideSummary_fareRow_$fareType');

  /// Subtotal (only when there are discounts) | AppDetailRow | read | added 2026-12-04
  static const rideSummaryFareSubtotalRow = ValueKey<String>(
    'booking_rideSummary_fareSubtotalRow',
  );

  /// Fare total | AppDetailRow | read | added 2026-12-04
  static const rideSummaryFareTotalRow = ValueKey<String>(
    'booking_rideSummary_fareTotalRow',
  );

  /// "Add card" (opens Add Card) | AppTextLink | tap | added 2026-12-03
  static const rideSummaryAddCardLink = ValueKey<String>(
    'booking_rideSummary_addCardLink',
  );

  /// Saved card row (tap selects it; radio on the end) | AppTile | tap | added 2026-12-03
  static ValueKey<String> rideSummaryCardTile(String cardId) =>
      ValueKey<String>('booking_rideSummary_cardTile_$cardId');

  /// No Saved Cards empty state (payment slot) | AppEmptyState | read | added 2026-12-21
  static const rideSummaryNoCardsState = ValueKey<String>(
    'booking_rideSummary_noCardsState',
  );

  /// "Add your card" (opens Add Card) / "Retry" (failed load) | AppButton | tap | added 2026-12-21
  static const rideSummaryNoCardsButton = ValueKey<String>(
    'booking_rideSummary_noCardsButton',
  );

  /// Continue (creates the booking) | AppButton | tap | added 2026-12-03
  static const rideSummaryContinueButton = ValueKey<String>(
    'booking_rideSummary_continueButton',
  );

  // ── Screen: Airport details sheet | lib/features/booking/presentation/widgets/airport_details_sheet.dart

  /// Sheet root | AirportDetailsSheet | read | added 2026-12-21
  static const airportSheet = ValueKey<String>('booking_airportSheet_sheet');

  /// Terminal number field | CustomFormField | type | added 2026-12-21
  static const airportSheetTerminalField = ValueKey<String>(
    'booking_airportSheet_terminalField',
  );

  /// Flight number field | CustomFormField | type | added 2026-12-21
  static const airportSheetFlightNumberField = ValueKey<String>(
    'booking_airportSheet_flightNumberField',
  );

  /// "Save Changes" | AppButton | tap | added 2026-12-21
  static const airportSheetSaveButton = ValueKey<String>(
    'booking_airportSheet_saveButton',
  );

  // ── Screen: Booking confirmation | lib/features/booking/presentation/screens/booking_confirmation_screen.dart
  /// Page root | Scaffold | wait | added 2026-12-02
  static const confirmationPage = ValueKey<String>('booking_confirmation_page');

  // removed 2026-12-03: booking_confirmation_backButton (replaced by the Back to Home button)

  /// "Your SUV Ride is booked." | Text | read | added 2026-12-02
  static const confirmationTitleText = ValueKey<String>(
    'booking_confirmation_titleText',
  );

  /// Pickup → drop-off | RouteCard | read | added 2026-12-02
  static const confirmationRoute = ValueKey<String>(
    'booking_confirmation_route',
  );

  /// "Tue, 13 Oct · 9:00 AM" pickup time | Text | read | added 2026-12-02
  static const confirmationDateTimeText = ValueKey<String>(
    'booking_confirmation_dateTimeText',
  );

  /// "Driver pending" status | AppStatusLabel | read | added 2026-12-02
  static const confirmationStatus = ValueKey<String>(
    'booking_confirmation_status',
  );

  /// "$120.00" booked fare | Text | read | added 2026-12-14
  static const confirmationAmountText = ValueKey<String>(
    'booking_confirmation_amountText',
  );

  // removed 2026-12-03: booking_confirmation_shareButton (Share Ride hidden for now)

  /// "Back to Home" | AppButton | tap | added 2026-12-03
  static const confirmationHomeButton = ValueKey<String>(
    'booking_confirmation_homeButton',
  );

  /// "Cancel" | AppTextLink | tap | added 2026-12-02
  static const confirmationCancelButton = ValueKey<String>(
    'booking_confirmation_cancelButton',
  );
}
