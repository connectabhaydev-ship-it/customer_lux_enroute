# Appium Key Mapping

Generated 2026-12-23 from the widget-keys classes in `lib/core/widget_keys/` by `tool/generate_key_mapping.py`. **Do not edit by hand**: change the keys file and re-run the script. Spreadsheet version: `docs/appium_keys_mapping.xlsx`.

**399 keys** · 36 of them are key builders that end with an id (shown as `<id>`).

## How to use

- Naming: `<feature>_<screen>_<element>` in lowerCamelCase parts, e.g. `auth_signIn_phoneField`.
- Find by key with the Appium Flutter integration driver: `{ using: 'key', value: 'auth_signIn_phoneField' }` (e.g. `driver.execute('flutter: waitForVisible', { locator: { using: 'key', value: '…' }, timeout: 10000 })`), or `find.byValueKey('…')` in Flutter tests.
- Dynamic keys end with an id from the data: a booking id, a vehicle id, a server field key, a date (`yyyy-MM-dd`) or a position (`0`, `1`, …).
- Shared keys (`common_*`) appear on many screens. When one may be on screen more than once (media ⋮ button, document “change” link, item rows), find it as a descendant of the keyed card or page.

## New keys

Keys added, renamed or removed after the first rollout (2026-12-01), newest first. New keys also appear in their normal screen table below.

| Date | Change | Key | Feature | Screen | Widget (element) | Type | Action | Dart | File |
|---|---|---|---|---|---|---|---|---|---|
| 2026-12-23 | added | `common_dialog_messageLink` | Common | Confirmation dialog | Tappable part of the message (e.g. a phone number) | `AppTextLink` | tap | `CommonWidgetKeys.dialogMessageLink` | `lib/core/widgets/dialogs/app_dialog.dart` |
| 2026-12-23 | added | `booking_pickupDateTime_timeField` | Booking | Pickup date | Pickup time field (opens the clock dial) | `AppSelectField` | tap | `BookingWidgetKeys.pickupDateTimeTimeField` | `lib/features/booking/presentation/screens/pickup_date_time_screen.dart` |
| 2026-12-23 | added | `booking_pickupDateTime_tooSoonDialog` | Booking | Pickup date | Too-soon "Alert" dialog | `AppDialog` | wait | `BookingWidgetKeys.pickupDateTimeTooSoonDialog` | `lib/features/booking/presentation/screens/pickup_date_time_screen.dart` |
| 2026-12-23 | removed (slot chips replaced by the clock picker) | `booking_pickupDateTime_timeSlot_<HH:mm>` | Booking | Pickup date |  |  |  |  | `lib/features/booking/presentation/screens/pickup_date_time_screen.dart` |
| 2026-12-21 | added | `auth_signUp_termsLink` | Auth | Sign up | "Terms and Conditions" link in the checkbox label | `Text` | tap | `AuthWidgetKeys.signUpTermsLink` | `lib/features/auth/presentation/screens/sign_up_screen.dart` |
| 2026-12-21 | added | `auth_signUp_privacyLink` | Auth | Sign up | "Privacy Policy" link in the checkbox label | `Text` | tap | `AuthWidgetKeys.signUpPrivacyLink` | `lib/features/auth/presentation/screens/sign_up_screen.dart` |
| 2026-12-21 | added | `booking_chooseLocation_pickupClearIcon` | Booking | Choose Locations | Pickup field clear icon (empty the field) | `FieldIcon` | tap | `BookingWidgetKeys.chooseLocationPickupClearIcon` | `lib/features/booking/presentation/screens/choose_location_screen.dart` |
| 2026-12-21 | added | `booking_chooseLocation_dropOffClearIcon` | Booking | Choose Locations | Drop-off field clear icon (empty the field) | `FieldIcon` | tap | `BookingWidgetKeys.chooseLocationDropOffClearIcon` | `lib/features/booking/presentation/screens/choose_location_screen.dart` |
| 2026-12-21 | added | `booking_vehicleInfo_subtitleText` | Booking | Vehicle info dialog | Subtitle ("(Mercedes S class or similar)") | `Text` | read | `BookingWidgetKeys.vehicleInfoSubtitleText` | `lib/features/booking/presentation/widgets/vehicle_info_dialog.dart` |
| 2026-12-21 | added | `booking_rideSummary_dateTimeEditIcon` | Booking | Ride Summary | Edit icon on the pickup time (opens Pickup date) | `PressableContainer` | tap | `BookingWidgetKeys.rideSummaryDateTimeEditIcon` | `lib/features/booking/presentation/screens/ride_summary_screen.dart` |
| 2026-12-21 | added | `booking_rideSummary_hoursText` | Booking | Ride Summary | Booked hours, with included miles (Hourly) | `Text` | read | `BookingWidgetKeys.rideSummaryHoursText` | `lib/features/booking/presentation/screens/ride_summary_screen.dart` |
| 2026-12-21 | added | `booking_rideSummary_hoursEditIcon` | Booking | Ride Summary | Edit icon on the booked hours (opens Select Hours; Hourly) | `PressableContainer` | tap | `BookingWidgetKeys.rideSummaryHoursEditIcon` | `lib/features/booking/presentation/screens/ride_summary_screen.dart` |
| 2026-12-21 | added | `booking_rideSummary_airportEditIcon` | Booking | Ride Summary | Edit icon on Airport Details (opens the airport details sheet) | `PressableContainer` | tap | `BookingWidgetKeys.rideSummaryAirportEditIcon` | `lib/features/booking/presentation/screens/ride_summary_screen.dart` |
| 2026-12-21 | added | `booking_rideSummary_pickupEditIcon` | Booking | Ride Summary | Edit icon on the pickup stop (opens Choose Location) | `PressableContainer` | tap | `BookingWidgetKeys.rideSummaryPickupEditIcon` | `lib/features/booking/presentation/screens/ride_summary_screen.dart` |
| 2026-12-21 | added | `booking_rideSummary_dropOffEditIcon` | Booking | Ride Summary | Edit icon on the drop-off stop (opens Choose Location) | `PressableContainer` | tap | `BookingWidgetKeys.rideSummaryDropOffEditIcon` | `lib/features/booking/presentation/screens/ride_summary_screen.dart` |
| 2026-12-21 | added | `booking_rideSummary_noCardsState` | Booking | Ride Summary | No Saved Cards empty state (payment slot) | `AppEmptyState` | read | `BookingWidgetKeys.rideSummaryNoCardsState` | `lib/features/booking/presentation/screens/ride_summary_screen.dart` |
| 2026-12-21 | added | `booking_rideSummary_noCardsButton` | Booking | Ride Summary | "Add your card" (opens Add Card) / "Retry" (failed load) | `AppButton` | tap | `BookingWidgetKeys.rideSummaryNoCardsButton` | `lib/features/booking/presentation/screens/ride_summary_screen.dart` |
| 2026-12-21 | added | `booking_airportSheet_sheet` | Booking | Airport details sheet | Sheet root | `AirportDetailsSheet` | read | `BookingWidgetKeys.airportSheet` | `lib/features/booking/presentation/widgets/airport_details_sheet.dart` |
| 2026-12-21 | added | `booking_airportSheet_terminalField` | Booking | Airport details sheet | Terminal number field | `CustomFormField` | type | `BookingWidgetKeys.airportSheetTerminalField` | `lib/features/booking/presentation/widgets/airport_details_sheet.dart` |
| 2026-12-21 | added | `booking_airportSheet_flightNumberField` | Booking | Airport details sheet | Flight number field | `CustomFormField` | type | `BookingWidgetKeys.airportSheetFlightNumberField` | `lib/features/booking/presentation/widgets/airport_details_sheet.dart` |
| 2026-12-21 | added | `booking_airportSheet_saveButton` | Booking | Airport details sheet | "Save Changes" | `AppButton` | tap | `BookingWidgetKeys.airportSheetSaveButton` | `lib/features/booking/presentation/widgets/airport_details_sheet.dart` |
| 2026-12-21 | added | `tripHistory_tripDetails_chatUnreadBadge` | Trip History | Trip Details | Unread messages from the driver on the chat button | `ChatUnreadBadge` | read | `TripHistoryWidgetKeys.detailsChatUnreadBadge` | `lib/features/trip_history/presentation/screens/trip_details_screen.dart` |
| 2026-12-21 | added | `tripHistory_activeRide_chatUnreadBadge` | Trip History | Active Ride | Unread messages from the driver on the chat button | `ChatUnreadBadge` | read | `TripHistoryWidgetKeys.activeChatUnreadBadge` | `lib/features/trip_history/presentation/screens/active_ride_screen.dart` |
| 2026-12-18 | added | `tripHistory_tripDetails_includedMilesRow` | Trip History | Trip Details | Miles included on an hourly ride | `AppDetailRow` | read | `TripHistoryWidgetKeys.detailsIncludedMilesRow` | `lib/features/trip_history/presentation/screens/trip_details_screen.dart` |
| 2026-12-16 | removed (no longer on the screen) | `booking_rideSummary_notesEditLink` | Booking | Ride Summary |  |  |  |  | `lib/features/booking/presentation/screens/ride_summary_screen.dart` |
| 2026-12-16 | removed (bell is hidden) | `home_home_notificationsButton` | Home | Home |  |  |  |  | `lib/features/home/presentation/screens/home_screen.dart` |
| 2026-12-16 | removed (never wired; line is hidden) | `tripHistory_tripDetails_amountPaidText` | Trip History | Trip Details |  |  |  |  | `lib/features/trip_history/presentation/screens/trip_details_screen.dart` |
| 2026-12-16 | removed (never wired; button is hidden) | `tripHistory_tripDetails_bookAgainButton` | Trip History | Trip Details |  |  |  |  | `lib/features/trip_history/presentation/screens/trip_details_screen.dart` |
| 2026-12-14 | added | `booking_vehicleInfo_nameText` | Booking | Vehicle info dialog | Vehicle name ("Sedan") | `WordFitText` | read | `BookingWidgetKeys.vehicleInfoNameText` | `lib/features/booking/presentation/widgets/vehicle_info_dialog.dart` |
| 2026-12-14 | added | `booking_vehicleInfo_taglineText` | Booking | Vehicle info dialog | Tagline ("(Most Popular)") | `Text` | read | `BookingWidgetKeys.vehicleInfoTaglineText` | `lib/features/booking/presentation/widgets/vehicle_info_dialog.dart` |
| 2026-12-14 | added | `booking_rideSummary_airportCard` | Booking | Ride Summary | Airport details card (terminal, flight) | `AppSectionCard` | read | `BookingWidgetKeys.rideSummaryAirportCard` | `lib/features/booking/presentation/screens/ride_summary_screen.dart` |
| 2026-12-14 | added | `booking_confirmation_amountText` | Booking | Booking confirmation | "$120.00" booked fare | `Text` | read | `BookingWidgetKeys.confirmationAmountText` | `lib/features/booking/presentation/screens/booking_confirmation_screen.dart` |
| 2026-12-14 | added | `tripHistory_tripHistory_overdueBadge_<id>` | Trip History | Trip History | "Overdue" chip on a card by trip id | `AppToneBadge` | read | `TripHistoryWidgetKeys.overdueBadge(String id)` | `lib/features/trip_history/presentation/screens/trip_history_screen.dart` |
| 2026-12-14 | added | `tripHistory_tripDetails_overdueBadge` | Trip History | Trip Details | "Overdue" chip | `AppToneBadge` | read | `TripHistoryWidgetKeys.detailsOverdueBadge` | `lib/features/trip_history/presentation/screens/trip_details_screen.dart` |
| 2026-12-14 | added | `tripHistory_tripDetails_airportCard` | Trip History | Trip Details | Airport details card (customer name, terminal, flight) | `AppSectionCard` | read | `TripHistoryWidgetKeys.detailsAirportCard` | `lib/features/trip_history/presentation/screens/trip_details_screen.dart` |
| 2026-12-14 | added | `tripHistory_tripDetails_chatButton` | Trip History | Trip Details | Chat with the assigned driver | `AppCircleButton` | tap | `TripHistoryWidgetKeys.detailsChatButton` | `lib/features/trip_history/presentation/screens/trip_details_screen.dart` |
| 2026-12-14 | added | `tripHistory_tripDetails_callButton` | Trip History | Trip Details | Call the assigned driver | `AppCircleButton` | tap | `TripHistoryWidgetKeys.detailsCallButton` | `lib/features/trip_history/presentation/screens/trip_details_screen.dart` |
| 2026-12-14 | removed (booked hours moved into the date line, as on Trip Details) | `booking_rideSummary_hoursRow` | Booking | Ride Summary |  |  |  |  | `lib/features/booking/presentation/screens/ride_summary_screen.dart` |
| 2026-12-14 | removed (booked hours moved into the date line) | `tripHistory_tripDetails_hoursRow` | Trip History | Trip Details |  |  |  |  | `lib/features/trip_history/presentation/screens/trip_details_screen.dart` |
| 2026-12-12 | added | `auth_socialPhone_page` | Auth | Social phone | Page root | `Scaffold` | wait | `AuthWidgetKeys.socialPhonePage` | `lib/features/auth/presentation/screens/social_phone_screen.dart` |
| 2026-12-12 | added | `auth_socialPhone_phoneField` | Auth | Social phone | Phone number | `PhoneField` | type | `AuthWidgetKeys.socialPhonePhoneField` | `lib/features/auth/presentation/screens/social_phone_screen.dart` |
| 2026-12-12 | added | `auth_socialPhone_sendButton` | Auth | Social phone | "Send Verification Code" | `AppButton` | tap | `AuthWidgetKeys.socialPhoneSendButton` | `lib/features/auth/presentation/screens/social_phone_screen.dart` |
| 2026-12-12 | added | `booking_chooseVehicle_vehicleInfoButton_<id>` | Booking | Choose vehicle | ⓘ on a vehicle card by vehicle id (opens the info dialog) | `PressableContainer` | tap | `BookingWidgetKeys.vehicleInfoButton(String id)` | `lib/features/booking/presentation/screens/choose_vehicle_screen.dart` |
| 2026-12-12 | added | `booking_vehicleInfo_dialog` | Booking | Vehicle info dialog | Dialog root | `VehicleInfoDialog` | wait | `BookingWidgetKeys.vehicleInfoDialog` | `lib/features/booking/presentation/widgets/vehicle_info_dialog.dart` |
| 2026-12-12 | added | `booking_vehicleInfo_closeButton` | Booking | Vehicle info dialog | Close ✕ | `AppCircleButton` | tap | `BookingWidgetKeys.vehicleInfoCloseButton` | `lib/features/booking/presentation/widgets/vehicle_info_dialog.dart` |
| 2026-12-12 | added | `booking_vehicleInfo_passengersText` | Booking | Vehicle info dialog | "Max 3" passengers | `Text` | read | `BookingWidgetKeys.vehicleInfoPassengersText` | `lib/features/booking/presentation/widgets/vehicle_info_dialog.dart` |
| 2026-12-12 | added | `booking_vehicleInfo_luggageText` | Booking | Vehicle info dialog | "Max 2" luggage | `Text` | read | `BookingWidgetKeys.vehicleInfoLuggageText` | `lib/features/booking/presentation/widgets/vehicle_info_dialog.dart` |
| 2026-12-12 | added | `booking_vehicleInfo_perksList` | Booking | Vehicle info dialog | Perks list (tick bullets) | `Column` | read | `BookingWidgetKeys.vehicleInfoPerksList` | `lib/features/booking/presentation/widgets/vehicle_info_dialog.dart` |
| 2026-12-12 | added | `profile_profile_disclaimerTile` | Profile | Profile | "Disclaimer" row | `ProfileMenuTile` | tap | `ProfileWidgetKeys.disclaimerTile` | `lib/features/profile/presentation/screens/profile_screen.dart` |
| 2026-12-12 | added | `profile_profile_termsTile` | Profile | Profile | "Terms and Conditions" row | `ProfileMenuTile` | tap | `ProfileWidgetKeys.termsTile` | `lib/features/profile/presentation/screens/profile_screen.dart` |
| 2026-12-12 | added | `profile_profile_privacyPolicyTile` | Profile | Profile | "Privacy Policy" row | `ProfileMenuTile` | tap | `ProfileWidgetKeys.privacyPolicyTile` | `lib/features/profile/presentation/screens/profile_screen.dart` |
| 2026-12-12 | added | `profile_profile_refundPolicyTile` | Profile | Profile | "Refund Policy" row | `ProfileMenuTile` | tap | `ProfileWidgetKeys.refundPolicyTile` | `lib/features/profile/presentation/screens/profile_screen.dart` |
| 2026-12-12 | added | `profile_profile_copyrightTile` | Profile | Profile | "Copyright" row | `ProfileMenuTile` | tap | `ProfileWidgetKeys.copyrightTile` | `lib/features/profile/presentation/screens/profile_screen.dart` |
| 2026-12-12 | added | `profile_profile_helpTile` | Profile | Profile | "Help" row | `ProfileMenuTile` | tap | `ProfileWidgetKeys.helpTile` | `lib/features/profile/presentation/screens/profile_screen.dart` |
| 2026-12-12 | added | `tripHistory_activeRide_openInMapsButton` | Trip History | Active Ride | Open directions in Google Maps | `AppCircleButton` | tap | `TripHistoryWidgetKeys.activeOpenInMapsButton` | `lib/features/trip_history/presentation/screens/active_ride_screen.dart` |
| 2026-12-11 | added | `common_pageNotFound_page` | Common | Page not found | Page not found root (unknown route) | `AppScaffold` | wait | `CommonWidgetKeys.pageNotFoundPage` | `lib/core/widgets/page_not_found_screen.dart` |
| 2026-12-11 | added | `common_pageNotFound_backButton` | Common | Page not found | "Go Back" / "Back to Home" | `AppButton` | tap | `CommonWidgetKeys.pageNotFoundBackButton` | `lib/core/widgets/page_not_found_screen.dart` |
| 2026-12-11 | added | `dashboard_onTrip_tripCard_<id>` | Dashboard | On-trip card | Floating ride card by trip id, opens Active Ride | `PressableContainer` | tap | `DashboardWidgetKeys.onTripCard(String id)` | `lib/features/dashboard/presentation/widgets/on_trip_cards.dart` |
| 2026-12-11 | added | `dashboard_onTrip_bookingType_<id>` | Dashboard | On-trip card | Booking type by trip id ("Pickup / Drop Off", "Hourly · 3 hours") | `AppToneBadge` | read | `DashboardWidgetKeys.onTripBookingType(String id)` | `lib/features/dashboard/presentation/widgets/on_trip_cards.dart` |
| 2026-12-11 | added | `dashboard_onTrip_route_<id>` | Dashboard | On-trip card | Addresses by trip id (pickup only on hourly rides) | `RouteStops` | read | `DashboardWidgetKeys.onTripRoute(String id)` | `lib/features/dashboard/presentation/widgets/on_trip_cards.dart` |
| 2026-12-11 | added | `dashboard_onTrip_carousel` | Dashboard | On-trip card | Swipeable cards when several rides are under way | `PageView` | scroll | `DashboardWidgetKeys.onTripCarousel` | `lib/features/dashboard/presentation/widgets/on_trip_cards.dart` |
| 2026-12-11 | added | `rating_retryTip_sheet` | Rating | Retry Tip | Sheet root | `RetryTipSheet` | wait | `RatingWidgetKeys.retryTipSheet` | `lib/features/rating/presentation/widgets/retry_tip_sheet.dart` |
| 2026-12-11 | added | `rating_retryTip_amountField` | Rating | Retry Tip | Tip amount (starts on the failed tip) | `CustomFormField` | type | `RatingWidgetKeys.retryTipAmountField` | `lib/features/rating/presentation/widgets/retry_tip_sheet.dart` |
| 2026-12-11 | added | `rating_retryTip_addCardLink` | Rating | Retry Tip | "Add card" | `AppTextLink` | tap | `RatingWidgetKeys.retryTipAddCardLink` | `lib/features/rating/presentation/widgets/retry_tip_sheet.dart` |
| 2026-12-11 | added | `rating_retryTip_cardTile_<cardId>` | Rating | Retry Tip | Saved card by card id | `AppTile` | tap | `RatingWidgetKeys.retryTipCardTile(String cardId)` | `lib/features/rating/presentation/widgets/retry_tip_sheet.dart` |
| 2026-12-11 | added | `rating_retryTip_rideCardText` | Rating | Retry Tip | "The card used for this ride will be charged" (no saved cards) | `Text` | read | `RatingWidgetKeys.retryTipRideCardText` | `lib/features/rating/presentation/widgets/retry_tip_sheet.dart` |
| 2026-12-11 | added | `rating_retryTip_payButton` | Rating | Retry Tip | "Pay Tip" | `AppButton` | tap | `RatingWidgetKeys.retryTipPayButton` | `lib/features/rating/presentation/widgets/retry_tip_sheet.dart` |
| 2026-12-11 | added | `tripHistory_tripDetails_driverHeader` | Trip History | Trip Details | Assigned driver (name, vehicle, plate, rating) | `AppPersonHeader` | read | `TripHistoryWidgetKeys.detailsDriverHeader` | `lib/features/trip_history/presentation/screens/trip_details_screen.dart` |
| 2026-12-11 | added | `tripHistory_tripDetails_bookedOnRow` | Trip History | Trip Details | "Booked On: …" below the booking ID | `Text.rich` | read | `TripHistoryWidgetKeys.detailsBookedOnRow` | `lib/features/trip_history/presentation/screens/trip_details_screen.dart` |
| 2026-12-11 | added | `tripHistory_tripDetails_driverArrivedRow` | Trip History | Trip Details | When the driver reached the pickup | `AppDetailRow` | read | `TripHistoryWidgetKeys.detailsDriverArrivedRow` | `lib/features/trip_history/presentation/screens/trip_details_screen.dart` |
| 2026-12-11 | added | `tripHistory_tripDetails_rideStartedRow` | Trip History | Trip Details | When the ride started | `AppDetailRow` | read | `TripHistoryWidgetKeys.detailsRideStartedRow` | `lib/features/trip_history/presentation/screens/trip_details_screen.dart` |
| 2026-12-11 | added | `tripHistory_tripDetails_rideEndedRow` | Trip History | Trip Details | When the ride ended | `AppDetailRow` | read | `TripHistoryWidgetKeys.detailsRideEndedRow` | `lib/features/trip_history/presentation/screens/trip_details_screen.dart` |
| 2026-12-11 | added | `tripHistory_tripDetails_ratingRow` | Trip History | Trip Details | Rider's rating of the driver (rated trips) | `AppDetailRow` | read | `TripHistoryWidgetKeys.detailsRatingRow` | `lib/features/trip_history/presentation/screens/trip_details_screen.dart` |
| 2026-12-11 | added | `tripHistory_tripDetails_ratingHighlightsRow` | Trip History | Trip Details | Feedback the rider picked (rated trips) | `AppDetailRow` | read | `TripHistoryWidgetKeys.detailsRatingHighlightsRow` | `lib/features/trip_history/presentation/screens/trip_details_screen.dart` |
| 2026-12-11 | added | `tripHistory_tripDetails_ratingCommentsRow` | Trip History | Trip Details | Rider's comments (rated trips) | `AppDetailRow` | read | `TripHistoryWidgetKeys.detailsRatingCommentsRow` | `lib/features/trip_history/presentation/screens/trip_details_screen.dart` |
| 2026-12-11 | added | `tripHistory_tripDetails_tipFailedBanner` | Trip History | Trip Details | "Tip not paid" notice with the reason | `AppInfoBanner` | read | `TripHistoryWidgetKeys.detailsTipFailedBanner` | `lib/features/trip_history/presentation/screens/trip_details_screen.dart` |
| 2026-12-11 | added | `tripHistory_tripDetails_retryTipButton` | Trip History | Trip Details | "Retry Tip" (failed tip the server lets retry) | `AppButton` | tap | `TripHistoryWidgetKeys.detailsRetryTipButton` | `lib/features/trip_history/presentation/screens/trip_details_screen.dart` |
| 2026-12-11 | added | `tripHistory_tripReceipt_tipText` | Trip History | Trip Receipt | Driver tip amount (once paid) | `Text` | read | `TripHistoryWidgetKeys.receiptTipText` | `lib/features/trip_history/presentation/screens/trip_receipt_screen.dart` |
| 2026-12-11 | removed (the app bar already shows the title) | `booking_chooseVehicle_titleText` | Booking | Choose vehicle |  |  |  |  | `lib/features/booking/presentation/screens/choose_vehicle_screen.dart` |
| 2026-12-10 | added | `common_ratingBar_starButton_<star>` | Common | Rating bar | Star by its number (1–5) | `PressableContainer` | tap | `CommonWidgetKeys.ratingStar(int star)` | `lib/core/widgets/rating/app_rating_bar.dart` |
| 2026-12-10 | added | `common_webPage_page` | Common | Web page | Web page root | `AppScaffold` | wait | `CommonWidgetKeys.webPagePage` | `lib/core/widgets/web_view/app_web_view_screen.dart` |
| 2026-12-10 | added | `common_webPage_webView` | Common | Web page | The page content | `WebViewWidget` | read | `CommonWidgetKeys.webPageView` | `lib/core/widgets/web_view/app_web_view_screen.dart` |
| 2026-12-10 | added | `common_webPage_errorState` | Common | Web page | Load error | `AppEmptyState` | read | `CommonWidgetKeys.webPageErrorState` | `lib/core/widgets/web_view/app_web_view_screen.dart` |
| 2026-12-10 | added | `common_webPage_retryButton` | Common | Web page | Retry after a load error | `AppButton` | tap | `CommonWidgetKeys.webPageRetryButton` | `lib/core/widgets/web_view/app_web_view_screen.dart` |
| 2026-12-10 | added | `common_imageViewer_page` | Common | Image viewer | Image viewer root | `Scaffold` | wait | `CommonWidgetKeys.imageViewerPage` | `lib/core/widgets/image_viewer/image_viewer_screen.dart` |
| 2026-12-10 | added | `common_imageViewer_image` | Common | Image viewer | The zoomable image | `InteractiveViewer` | pinch | `CommonWidgetKeys.imageViewerImage` | `lib/core/widgets/image_viewer/image_viewer_screen.dart` |
| 2026-12-10 | added | `common_imageViewer_closeButton` | Common | Image viewer | Close (✕) button | `AppCircleButton.close` | tap | `CommonWidgetKeys.imageViewerCloseButton` | `lib/core/widgets/image_viewer/image_viewer_screen.dart` |
| 2026-12-10 | added | `booking_chooseLocation_pickupMapIcon` | Booking | Choose Locations | Pickup field map icon (open the pin picker) | `FieldIcon` | tap | `BookingWidgetKeys.chooseLocationPickupMapIcon` | `lib/features/booking/presentation/screens/choose_location_screen.dart` |
| 2026-12-10 | added | `booking_chooseLocation_dropOffMapIcon` | Booking | Choose Locations | Drop-off field map icon (open the pin picker) | `FieldIcon` | tap | `BookingWidgetKeys.chooseLocationDropOffMapIcon` | `lib/features/booking/presentation/screens/choose_location_screen.dart` |
| 2026-12-10 | added | `chat_chat_imageMessage_<id>` | Chat | Chat | Photo in an image message by message id; opens the viewer | `UniversalImage` | tap | `ChatWidgetKeys.imageMessage(String id)` | `lib/features/chat/presentation/screens/chat_screen.dart` |
| 2026-12-10 | added | `profile_profile_messagesTile` | Profile | Profile | "Messages" row | `ProfileMenuTile` | tap | `ProfileWidgetKeys.messagesTile` | `lib/features/profile/presentation/screens/profile_screen.dart` |
| 2026-12-10 | added | `profile_profile_messagesUnreadBadge` | Profile | Profile | Unread chats count on "Messages" | `ChatUnreadBadge` | read | `ProfileWidgetKeys.messagesUnreadBadge` | `lib/features/profile/presentation/screens/profile_screen.dart` |
| 2026-12-10 | added | `rating_rateDriver_page` | Rating | Rate Driver | Page root | `Scaffold` | wait | `RatingWidgetKeys.page` | `lib/features/rating/presentation/screens/rate_driver_screen.dart` |
| 2026-12-10 | added | `rating_rateDriver_appBar` | Rating | Rate Driver | App bar: "Rate your driver" | `AppAppBar` | read | `RatingWidgetKeys.appBar` | `lib/features/rating/presentation/screens/rate_driver_screen.dart` |
| 2026-12-10 | added | `rating_rateDriver_skipLink` | Rating | Rate Driver | "Skip" | `AppTextLink` | tap | `RatingWidgetKeys.skipLink` | `lib/features/rating/presentation/screens/rate_driver_screen.dart` |
| 2026-12-10 | added | `rating_rateDriver_titleText` | Rating | Rate Driver | "Your ride is complete!" | `Text` | read | `RatingWidgetKeys.titleText` | `lib/features/rating/presentation/screens/rate_driver_screen.dart` |
| 2026-12-10 | added | `rating_rateDriver_bookedOnText` | Rating | Rate Driver | "Booked on: …" | `Text` | read | `RatingWidgetKeys.bookedOnText` | `lib/features/rating/presentation/screens/rate_driver_screen.dart` |
| 2026-12-10 | added | `rating_rateDriver_ratingBar` | Rating | Rate Driver | Stars | `AppRatingBar` | tap | `RatingWidgetKeys.ratingBar` | `lib/features/rating/presentation/screens/rate_driver_screen.dart` |
| 2026-12-10 | added | `rating_rateDriver_driverHeader` | Rating | Rate Driver | Driver photo, name and rating | `AppPersonHeader` | read | `RatingWidgetKeys.driverHeader` | `lib/features/rating/presentation/screens/rate_driver_screen.dart` |
| 2026-12-10 | added | `rating_rateDriver_questionChip_<questionId>` | Rating | Rate Driver | Feedback question by question id | `AppChip` | tap | `RatingWidgetKeys.questionChip(String questionId)` | `lib/features/rating/presentation/screens/rate_driver_screen.dart` |
| 2026-12-10 | added | `rating_rateDriver_tipChip_<option>` | Rating | Rate Driver | Tip chip by option name (five, ten, fifteen, other) | `AppChip` | tap | `RatingWidgetKeys.tipChip(String option)` | `lib/features/rating/presentation/screens/rate_driver_screen.dart` |
| 2026-12-10 | added | `rating_rateDriver_tipAmountField` | Rating | Rate Driver | Custom tip amount (after "Other") | `CustomFormField` | type | `RatingWidgetKeys.tipAmountField` | `lib/features/rating/presentation/screens/rate_driver_screen.dart` |
| 2026-12-10 | added | `rating_rateDriver_remarksField` | Rating | Rate Driver | Feedback and suggestion | `CustomFormField` | type | `RatingWidgetKeys.remarksField` | `lib/features/rating/presentation/screens/rate_driver_screen.dart` |
| 2026-12-10 | added | `rating_rateDriver_submitButton` | Rating | Rate Driver | "Submit" | `AppButton` | tap | `RatingWidgetKeys.submitButton` | `lib/features/rating/presentation/screens/rate_driver_screen.dart` |
| 2026-12-10 | added | `tripHistory_tripDetails_rateButton` | Trip History | Trip Details | "Rate your driver" (completed, not rated or skipped) | `AppButton` | tap | `TripHistoryWidgetKeys.detailsRateButton` | `lib/features/trip_history/presentation/screens/trip_details_screen.dart` |
| 2026-12-10 | added | `tripHistory_activeRide_rateButton` | Trip History | Active Ride | "Rate your driver" (completed, not rated yet) | `AppButton` | tap | `TripHistoryWidgetKeys.activeRateButton` | `lib/features/trip_history/presentation/screens/active_ride_screen.dart` |
| 2026-12-10 | added | `tripHistory_activeRide_chatButton` | Trip History | Active Ride | Chat with the driver | `AppCircleButton` | tap | `TripHistoryWidgetKeys.activeChatButton` | `lib/features/trip_history/presentation/screens/active_ride_screen.dart` |
| 2026-12-10 | removed (replaced by the map icon in each field) | `booking_chooseLocation_mapButton` | Booking | Choose Locations |  |  |  |  | `lib/features/booking/presentation/screens/choose_location_screen.dart` |
| 2026-12-09 | added | `chat_chat_page` | Chat | Chat | Page root | `Scaffold` | wait | `ChatWidgetKeys.page` | `lib/features/chat/presentation/screens/chat_screen.dart` |
| 2026-12-09 | added | `chat_chat_appBar` | Chat | Chat | App bar: other person's name and subtitle | `AppAppBar` | read | `ChatWidgetKeys.appBar` | `lib/features/chat/presentation/screens/chat_screen.dart` |
| 2026-12-09 | added | `chat_chat_messageList` | Chat | Chat | Message list | `ListView` | scroll | `ChatWidgetKeys.messageList` | `lib/features/chat/presentation/screens/chat_screen.dart` |
| 2026-12-09 | added | `chat_chat_emptyState` | Chat | Chat | No conversations yet | `AppEmptyState` | read | `ChatWidgetKeys.emptyState` | `lib/features/chat/presentation/screens/chat_screen.dart` |
| 2026-12-09 | added | `chat_chat_messageBubble_<id>` | Chat | Chat | Message bubble by message id | `ChatBubble` | read | `ChatWidgetKeys.messageBubble(String id)` | `lib/features/chat/presentation/screens/chat_screen.dart` |
| 2026-12-09 | added | `chat_chat_retryLink_<id>` | Chat | Chat | Retry a failed message by message id | `PressableContainer` | tap | `ChatWidgetKeys.retryLink(String id)` | `lib/features/chat/presentation/screens/chat_screen.dart` |
| 2026-12-09 | added | `chat_chat_messageField` | Chat | Chat | Message input | `CustomFormField` | type | `ChatWidgetKeys.messageField` | `lib/features/chat/presentation/screens/chat_screen.dart` |
| 2026-12-09 | added | `chat_chat_attachButton` | Chat | Chat | Send a photo (camera or gallery) | `PressableContainer` | tap | `ChatWidgetKeys.attachButton` | `lib/features/chat/presentation/screens/chat_screen.dart` |
| 2026-12-09 | added | `chat_chat_sendButton` | Chat | Chat | Send message | `PressableContainer` | tap | `ChatWidgetKeys.sendButton` | `lib/features/chat/presentation/screens/chat_screen.dart` |
| 2026-12-09 | added | `chat_conversations_page` | Chat | Messages | Page root | `Scaffold` | wait | `ChatWidgetKeys.conversationsPage` | `lib/features/chat/presentation/screens/conversations_screen.dart` |
| 2026-12-09 | added | `chat_conversations_searchField` | Chat | Messages | Search by name | `CustomFormField` | type | `ChatWidgetKeys.conversationsSearchField` | `lib/features/chat/presentation/screens/conversations_screen.dart` |
| 2026-12-09 | added | `chat_conversations_list` | Chat | Messages | Conversation list | `CustomScrollView` | scroll | `ChatWidgetKeys.conversationsList` | `lib/features/chat/presentation/screens/conversations_screen.dart` |
| 2026-12-09 | added | `chat_conversations_emptyState` | Chat | Messages | No conversations | `AppEmptyState` | read | `ChatWidgetKeys.conversationsEmptyState` | `lib/features/chat/presentation/screens/conversations_screen.dart` |
| 2026-12-09 | added | `chat_conversations_tile_<id>` | Chat | Messages | Conversation row by conversation id | `ConversationTile` | tap, long-press | `ChatWidgetKeys.conversationTile(String id)` | `lib/features/chat/presentation/screens/conversations_screen.dart` |
| 2026-12-09 | added | `chat_conversations_nameText_<id>` | Chat | Messages | Other person's name by conversation id | `Text` | read | `ChatWidgetKeys.conversationNameText(String id)` | `lib/features/chat/presentation/screens/conversations_screen.dart` |
| 2026-12-09 | added | `chat_conversations_unreadBadge_<id>` | Chat | Messages | Unread count by conversation id | `ChatUnreadBadge` | read | `ChatWidgetKeys.conversationUnreadBadge(String id)` | `lib/features/chat/presentation/screens/conversations_screen.dart` |
| 2026-12-09 | added | `chat_conversations_deleteDialog` | Chat | Messages | Delete chat confirmation | `AppDialog` | wait | `ChatWidgetKeys.deleteDialog` | `lib/features/chat/presentation/screens/conversations_screen.dart` |
| 2026-12-09 | added | `chat_conversations_deleteConfirmButton` | Chat | Messages | Confirm delete | `AppButton` | tap | `ChatWidgetKeys.deleteConfirmButton` | `lib/features/chat/presentation/screens/conversations_screen.dart` |
| 2026-12-09 | added | `tripHistory_tripDetails_goToRideButton` | Trip History | Trip Details | "Go to Ride" (driver assigned → on trip) | `AppButton` | tap | `TripHistoryWidgetKeys.detailsGoToRideButton` | `lib/features/trip_history/presentation/screens/trip_details_screen.dart` |
| 2026-12-09 | added | `tripHistory_activeRide_page` | Trip History | Active Ride | Page root | `Scaffold` | wait | `TripHistoryWidgetKeys.activePage` | `lib/features/trip_history/presentation/screens/active_ride_screen.dart` |
| 2026-12-09 | added | `tripHistory_activeRide_map` | Trip History | Active Ride | Route map with the driver's position | `AppMap` | read | `TripHistoryWidgetKeys.activeMap` | `lib/features/trip_history/presentation/screens/active_ride_screen.dart` |
| 2026-12-09 | added | `tripHistory_activeRide_backButton` | Trip History | Active Ride | Back over the map | `AppCircleButton` | tap | `TripHistoryWidgetKeys.activeBackButton` | `lib/features/trip_history/presentation/screens/active_ride_screen.dart` |
| 2026-12-09 | added | `tripHistory_activeRide_recenterButton` | Trip History | Active Ride | Re-center on the route, pins and driver | `MapFocusButton` | tap | `TripHistoryWidgetKeys.activeRecenterButton` | `lib/features/trip_history/presentation/screens/active_ride_screen.dart` |
| 2026-12-09 | added | `tripHistory_activeRide_titleText` | Trip History | Active Ride | Trip status title ("Driver on the way") | `Text` | read | `TripHistoryWidgetKeys.activeTitleText` | `lib/features/trip_history/presentation/screens/active_ride_screen.dart` |
| 2026-12-09 | added | `tripHistory_activeRide_driverHeader` | Trip History | Active Ride | Driver photo, name, vehicle and rating | `AppPersonHeader` | read | `TripHistoryWidgetKeys.activeDriverHeader` | `lib/features/trip_history/presentation/screens/active_ride_screen.dart` |
| 2026-12-09 | added | `tripHistory_activeRide_callButton` | Trip History | Active Ride | Call the driver | `AppCircleButton` | tap | `TripHistoryWidgetKeys.activeCallButton` | `lib/features/trip_history/presentation/screens/active_ride_screen.dart` |
| 2026-12-09 | added | `tripHistory_activeRide_bookingIdText` | Trip History | Active Ride | Booking code | `Text` | read | `TripHistoryWidgetKeys.activeBookingIdText` | `lib/features/trip_history/presentation/screens/active_ride_screen.dart` |
| 2026-12-09 | added | `tripHistory_activeRide_bookedOnText` | Trip History | Active Ride | Booked-on date | `Text` | read | `TripHistoryWidgetKeys.activeBookedOnText` | `lib/features/trip_history/presentation/screens/active_ride_screen.dart` |
| 2026-12-09 | added | `tripHistory_activeRide_pickupTimeRow` | Trip History | Active Ride | Pickup time line | `AppDetailRow` | read | `TripHistoryWidgetKeys.activePickupTimeRow` | `lib/features/trip_history/presentation/screens/active_ride_screen.dart` |
| 2026-12-09 | added | `tripHistory_activeRide_routeBox` | Trip History | Active Ride | Pickup / drop-off | `RouteCard` | read | `TripHistoryWidgetKeys.activeRouteBox` | `lib/features/trip_history/presentation/screens/active_ride_screen.dart` |
| 2026-12-09 | added | `tripHistory_activeRide_cancelLink` | Trip History | Active Ride | "Cancel" (until the trip starts) | `AppTextLink` | tap | `TripHistoryWidgetKeys.activeCancelLink` | `lib/features/trip_history/presentation/screens/active_ride_screen.dart` |
| 2026-12-04 | added | `common_map_recenterButton` | Common | Map focus button | Re-centre the map on its route / pins (default) | `MapFocusButton.recenter` | tap | `CommonWidgetKeys.mapRecenterButton` | `lib/core/widgets/maps/map_focus_button.dart` |
| 2026-12-04 | added | `booking_rideSummary_fareRow_<fareType>` | Booking | Ride Summary | Fare breakdown line, by its charge key | `AppDetailRow` | read | `BookingWidgetKeys.rideSummaryFareRow(String fareType)` | `lib/features/booking/presentation/screens/ride_summary_screen.dart` |
| 2026-12-04 | added | `booking_rideSummary_fareSubtotalRow` | Booking | Ride Summary | Subtotal (only when there are discounts) | `AppDetailRow` | read | `BookingWidgetKeys.rideSummaryFareSubtotalRow` | `lib/features/booking/presentation/screens/ride_summary_screen.dart` |
| 2026-12-04 | added | `booking_rideSummary_fareTotalRow` | Booking | Ride Summary | Fare total | `AppDetailRow` | read | `BookingWidgetKeys.rideSummaryFareTotalRow` | `lib/features/booking/presentation/screens/ride_summary_screen.dart` |
| 2026-12-04 | added | `tripHistory_tripDetails_bookingIdRow` | Trip History | Trip Details | Booking code line | `Text.rich` | read | `TripHistoryWidgetKeys.detailsBookingIdRow` | `lib/features/trip_history/presentation/screens/trip_details_screen.dart` |
| 2026-12-04 | added | `tripHistory_tripDetails_terminalRow` | Trip History | Trip Details | Airport terminal line (airport pickup) | `AppDetailRow` | read | `TripHistoryWidgetKeys.detailsTerminalRow` | `lib/features/trip_history/presentation/screens/trip_details_screen.dart` |
| 2026-12-04 | added | `tripHistory_tripDetails_flightNumberRow` | Trip History | Trip Details | Flight number line (airport pickup) | `AppDetailRow` | read | `TripHistoryWidgetKeys.detailsFlightNumberRow` | `lib/features/trip_history/presentation/screens/trip_details_screen.dart` |
| 2026-12-04 | added | `tripHistory_tripDetails_meetAndGreetRow` | Trip History | Trip Details | Meet & greet line (when chosen) | `AppCheckbox` | read | `TripHistoryWidgetKeys.detailsMeetAndGreetRow` | `lib/features/trip_history/presentation/screens/trip_details_screen.dart` |
| 2026-12-04 | added | `tripHistory_tripDetails_meetAndGreetNameRow` | Trip History | Trip Details | Meet & greet sign name line | `AppDetailRow` | read | `TripHistoryWidgetKeys.detailsMeetAndGreetNameRow` | `lib/features/trip_history/presentation/screens/trip_details_screen.dart` |
| 2026-12-04 | added | `tripHistory_tripDetails_boosterSeatRow` | Trip History | Trip Details | Kids booster seat line (when chosen) | `AppCheckbox` | read | `TripHistoryWidgetKeys.detailsBoosterSeatRow` | `lib/features/trip_history/presentation/screens/trip_details_screen.dart` |
| 2026-12-04 | added | `tripHistory_tripDetails_notesText` | Trip History | Trip Details | Rider notes (when sent) | `Text` | read | `TripHistoryWidgetKeys.detailsNotesText` | `lib/features/trip_history/presentation/screens/trip_details_screen.dart` |
| 2026-12-04 | added | `tripHistory_tripDetails_fareRow_<fareType>` | Trip History | Trip Details | Fare line by fare type | `AppDetailRow` | read | `TripHistoryWidgetKeys.detailsFareRow(String fareType)` | `lib/features/trip_history/presentation/screens/trip_details_screen.dart` |
| 2026-12-04 | added | `tripHistory_tripDetails_fareSubtotalRow` | Trip History | Trip Details | Fare subtotal (only with discounts) | `AppDetailRow` | read | `TripHistoryWidgetKeys.detailsFareSubtotalRow` | `lib/features/trip_history/presentation/screens/trip_details_screen.dart` |
| 2026-12-04 | added | `tripHistory_tripDetails_fareTotalRow` | Trip History | Trip Details | Fare total | `AppDetailRow` | read | `TripHistoryWidgetKeys.detailsFareTotalRow` | `lib/features/trip_history/presentation/screens/trip_details_screen.dart` |
| 2026-12-04 | added | `tripHistory_tripDetails_paymentCardTile` | Trip History | Trip Details | Card the ride is paid with | `AppTile` | read | `TripHistoryWidgetKeys.detailsPaymentCardTile` | `lib/features/trip_history/presentation/screens/trip_details_screen.dart` |
| 2026-12-04 | added | `tripHistory_tripDetails_cancelledByRow` | Trip History | Trip Details | Who cancelled (cancelled trips) | `AppDetailRow` | read | `TripHistoryWidgetKeys.detailsCancelledByRow` | `lib/features/trip_history/presentation/screens/trip_details_screen.dart` |
| 2026-12-04 | added | `tripHistory_tripDetails_paymentStatusRow` | Trip History | Trip Details | Payment status (card hold, fare or fee) | `AppDetailRow` | read | `TripHistoryWidgetKeys.detailsPaymentStatusRow` | `lib/features/trip_history/presentation/screens/trip_details_screen.dart` |
| 2026-12-04 | added | `tripHistory_tripDetails_tipRow` | Trip History | Trip Details | Driver tip status (completed trips) | `AppDetailRow` | read | `TripHistoryWidgetKeys.detailsTipRow` | `lib/features/trip_history/presentation/screens/trip_details_screen.dart` |
| 2026-12-04 | added | `tripHistory_tripDetails_refundRow` | Trip History | Trip Details | Refund (cancelled trips) | `AppDetailRow` | read | `TripHistoryWidgetKeys.detailsRefundRow` | `lib/features/trip_history/presentation/screens/trip_details_screen.dart` |
| 2026-12-04 | added | `tripHistory_tripDetails_cancellationChargesRow` | Trip History | Trip Details | Cancellation fee amount (Cancellation Charges section) | `AppDetailRow` | read | `TripHistoryWidgetKeys.detailsCancellationChargesRow` | `lib/features/trip_history/presentation/screens/trip_details_screen.dart` |
| 2026-12-04 | added | `tripHistory_tripDetails_noCancellationChargeText` | Trip History | Trip Details | "No cancellation charge" (cancelled, no fee) | `Text` | read | `TripHistoryWidgetKeys.detailsNoCancellationChargeText` | `lib/features/trip_history/presentation/screens/trip_details_screen.dart` |
| 2026-12-04 | added | `tripHistory_tripDetails_cancelledAtRow` | Trip History | Trip Details | When the trip was cancelled | `AppDetailRow` | read | `TripHistoryWidgetKeys.detailsCancelledAtRow` | `lib/features/trip_history/presentation/screens/trip_details_screen.dart` |
| 2026-12-04 | added | `tripHistory_tripDetails_cancellationReasonRow` | Trip History | Trip Details | Cancellation reason | `AppDetailRow` | read | `TripHistoryWidgetKeys.detailsCancellationReasonRow` | `lib/features/trip_history/presentation/screens/trip_details_screen.dart` |
| 2026-12-04 | added | `tripHistory_tripDetails_refundAmountRow` | Trip History | Trip Details | Amount refunded (cancelled trips) | `AppDetailRow` | read | `TripHistoryWidgetKeys.detailsRefundAmountRow` | `lib/features/trip_history/presentation/screens/trip_details_screen.dart` |
| 2026-12-04 | added | `tripHistory_tripDetails_holdReleasedBanner` | Trip History | Trip Details | "Card hold released" notice (cancelled, no fee) | `AppInfoBanner` | read | `TripHistoryWidgetKeys.detailsHoldReleasedBanner` | `lib/features/trip_history/presentation/screens/trip_details_screen.dart` |
| 2026-12-04 | added | `tripHistory_tripDetails_feeUnpaidBanner` | Trip History | Trip Details | "Cancellation fee unpaid" notice (fee charge failed) | `AppInfoBanner` | read | `TripHistoryWidgetKeys.detailsFeeUnpaidBanner` | `lib/features/trip_history/presentation/screens/trip_details_screen.dart` |
| 2026-12-04 | added | `tripHistory_cancelRide_viewDetailsButton` | Trip History | Cancel Ride / Cancelled Ride | "View trip details" (cancelled view; payment / refund) | `AppButton` | tap | `TripHistoryWidgetKeys.cancelViewDetailsButton` | `lib/features/trip_history/presentation/screens/cancel_trip_screen.dart` |
| 2026-12-03 | added | `common_map_focusButton` | Common | Map focus button | Centre the map on my location (default) | `MapFocusButton` | tap | `CommonWidgetKeys.mapFocusButton` | `lib/core/widgets/maps/map_focus_button.dart` |
| 2026-12-03 | added | `common_optionSheet_page` | Common | Option sheet | Sheet root (title + options; a screen passes each option's key) | `AppOptionSheet` | wait | `CommonWidgetKeys.optionSheet` | `lib/core/widgets/bottom_sheets/app_option_sheet.dart` |
| 2026-12-03 | added | `common_optionSheet_titleText` | Common | Option sheet | Sheet title | `Text` | read | `CommonWidgetKeys.optionSheetTitle` | `lib/core/widgets/bottom_sheets/app_option_sheet.dart` |
| 2026-12-03 | added | `common_draggableSheet_page` | Common | Draggable sheet | Sheet over a map (large handle; drag to resize) | `AppDraggableSheet` | swipe | `CommonWidgetKeys.draggableSheet` | `lib/core/widgets/bottom_sheets/app_draggable_sheet.dart` |
| 2026-12-03 | added | `common_updateAvailable_page` | Common | Update available | Update available dialog root | `AppDialog` | wait | `CommonWidgetKeys.updateAvailableDialog` | `lib/core/widgets/dialogs/update_available_dialog.dart` |
| 2026-12-03 | added | `common_updateAvailable_updateNowButton` | Common | Update available | "Update Now" button | `AppButton` | tap | `CommonWidgetKeys.updateAvailableUpdateNowButton` | `lib/core/widgets/dialogs/update_available_dialog.dart` |
| 2026-12-03 | added | `common_updateAvailable_updateLaterButton` | Common | Update available | "Update Later" link | `PressableContainer` | tap | `CommonWidgetKeys.updateAvailableUpdateLaterButton` | `lib/core/widgets/dialogs/update_available_dialog.dart` |
| 2026-12-03 | added | `booking_whereTo_backButton` | Booking | Where to | Floating back button above the sheet | `AppCircleButton.back` | tap | `BookingWidgetKeys.backButton` | `lib/features/booking/presentation/screens/booking_request_screen.dart` |
| 2026-12-03 | added | `booking_whereTo_hoursOption_<hours>` | Booking | Where to | Hours option in the "Select Hours" sheet (admin's min → max by gap, e.g. 2 or 2.5) | `AppOptionSheet row` | tap | `BookingWidgetKeys.hoursOption(num hours)` | `lib/features/booking/presentation/screens/booking_request_screen.dart` |
| 2026-12-03 | added | `booking_whereTo_hourlyChargeBanner` | Booking | Where to | "Charged for all booked hours" warning (Hourly) | `AppInfoBanner` | read | `BookingWidgetKeys.hourlyChargeBanner` | `lib/features/booking/presentation/screens/booking_request_screen.dart` |
| 2026-12-03 | added | `booking_whereTo_airportTerminalField` | Booking | Where to | Terminal number (airport pickup only) | `CustomFormField` | type | `BookingWidgetKeys.airportTerminalField` | `lib/features/booking/presentation/screens/booking_request_screen.dart` |
| 2026-12-03 | added | `booking_whereTo_flightNumberField` | Booking | Where to | Flight number (airport pickup only) | `CustomFormField` | type | `BookingWidgetKeys.flightNumberField` | `lib/features/booking/presentation/screens/booking_request_screen.dart` |
| 2026-12-03 | added | `booking_whereTo_meetAndGreetCheckbox` | Booking | Where to | "Meet & Greet Service" (airport pickup only) | `AppCheckbox` | tap | `BookingWidgetKeys.meetAndGreetCheckbox` | `lib/features/booking/presentation/screens/booking_request_screen.dart` |
| 2026-12-03 | added | `booking_chooseVehicle_emptyState` | Booking | Choose vehicle | "No rides available" (no vehicle for the trip, or loading failed) | `AppEmptyState` | read | `BookingWidgetKeys.chooseVehicleEmptyState` | `lib/features/booking/presentation/screens/choose_vehicle_screen.dart` |
| 2026-12-03 | added | `booking_chooseVehicle_retryButton` | Booking | Choose vehicle | Retry under the empty state | `AppButton` | tap | `BookingWidgetKeys.chooseVehicleRetryButton` | `lib/features/booking/presentation/screens/choose_vehicle_screen.dart` |
| 2026-12-03 | added | `booking_rideSummary_page` | Booking | Ride Summary | Page root | `Scaffold` | wait | `BookingWidgetKeys.rideSummaryPage` | `lib/features/booking/presentation/screens/ride_summary_screen.dart` |
| 2026-12-03 | added | `booking_rideSummary_vehicleRow` | Booking | Ride Summary | Car, vehicle name and fare below it | `TripVehicleRow` | read | `BookingWidgetKeys.rideSummaryVehicleRow` | `lib/features/booking/presentation/screens/ride_summary_screen.dart` |
| 2026-12-03 | added | `booking_rideSummary_dateTimeText` | Booking | Ride Summary | Pickup date and time | `Text` | read | `BookingWidgetKeys.rideSummaryDateTimeText` | `lib/features/booking/presentation/screens/ride_summary_screen.dart` |
| 2026-12-03 | added | `booking_rideSummary_routeBox` | Booking | Ride Summary | Pickup / drop-off with the time above | `RouteCard` | read | `BookingWidgetKeys.rideSummaryRouteBox` | `lib/features/booking/presentation/screens/ride_summary_screen.dart` |
| 2026-12-03 | added | `booking_rideSummary_nameField` | Booking | Ride Summary | Customer name (prefilled with the rider's name) | `CustomFormField` | type | `BookingWidgetKeys.rideSummaryNameField` | `lib/features/booking/presentation/screens/ride_summary_screen.dart` |
| 2026-12-03 | added | `booking_rideSummary_nameEditLink` | Booking | Ride Summary | Edit icon on the customer name (unlocks and focuses the field) | `FieldIcon` | tap | `BookingWidgetKeys.rideSummaryNameEditLink` | `lib/features/booking/presentation/screens/ride_summary_screen.dart` |
| 2026-12-03 | added | `booking_rideSummary_notesField` | Booking | Ride Summary | Notes for the driver | `CustomFormField` | type | `BookingWidgetKeys.rideSummaryNotesField` | `lib/features/booking/presentation/screens/ride_summary_screen.dart` |
| 2026-12-03 | added | `booking_rideSummary_terminalRow` | Booking | Ride Summary | Airport terminal line (airport pickup) | `AppDetailRow` | read | `BookingWidgetKeys.rideSummaryTerminalRow` | `lib/features/booking/presentation/screens/ride_summary_screen.dart` |
| 2026-12-03 | added | `booking_rideSummary_flightNumberRow` | Booking | Ride Summary | Flight number line (airport pickup) | `AppDetailRow` | read | `BookingWidgetKeys.rideSummaryFlightNumberRow` | `lib/features/booking/presentation/screens/ride_summary_screen.dart` |
| 2026-12-03 | added | `booking_rideSummary_meetAndGreetRow` | Booking | Ride Summary | "Meet & Greet Service" tick (airport pickup; changes re-estimate the fare) | `AppCheckbox` | tap | `BookingWidgetKeys.rideSummaryMeetAndGreetRow` | `lib/features/booking/presentation/screens/ride_summary_screen.dart` |
| 2026-12-03 | added | `booking_rideSummary_boosterSeatRow` | Booking | Ride Summary | "Kids Booster Seat" tick (changes re-estimate the fare) | `AppCheckbox` | tap | `BookingWidgetKeys.rideSummaryBoosterSeatRow` | `lib/features/booking/presentation/screens/ride_summary_screen.dart` |
| 2026-12-03 | added | `booking_rideSummary_addCardLink` | Booking | Ride Summary | "Add card" (opens Add Card) | `AppTextLink` | tap | `BookingWidgetKeys.rideSummaryAddCardLink` | `lib/features/booking/presentation/screens/ride_summary_screen.dart` |
| 2026-12-03 | added | `booking_rideSummary_cardTile_<cardId>` | Booking | Ride Summary | Saved card row (tap selects it; radio on the end) | `AppTile` | tap | `BookingWidgetKeys.rideSummaryCardTile(String cardId)` | `lib/features/booking/presentation/screens/ride_summary_screen.dart` |
| 2026-12-03 | added | `booking_rideSummary_continueButton` | Booking | Ride Summary | Continue (creates the booking) | `AppButton` | tap | `BookingWidgetKeys.rideSummaryContinueButton` | `lib/features/booking/presentation/screens/ride_summary_screen.dart` |
| 2026-12-03 | added | `booking_confirmation_homeButton` | Booking | Booking confirmation | "Back to Home" | `AppButton` | tap | `BookingWidgetKeys.confirmationHomeButton` | `lib/features/booking/presentation/screens/booking_confirmation_screen.dart` |
| 2026-12-03 | added | `home_home_recentDestinationsText` | Home | Home | "Recent Destinations" title | `Text` | read | `HomeWidgetKeys.recentDestinationsText` | `lib/features/home/presentation/screens/home_screen.dart` |
| 2026-12-03 | added | `home_home_recentDestinationTile_<id>` | Home | Home | Recent destination by place id (long-press: remove) | `AppTile` | tap | `HomeWidgetKeys.recentDestinationTile(String id)` | `lib/features/home/presentation/screens/home_screen.dart` |
| 2026-12-03 | added | `profile_payment_cardMoreButton_<id>` | Profile | Payment | ⋮ on a saved card row (opens the card's actions dialog) by card id | `PressableContainer` | tap | `ProfileWidgetKeys.paymentCardMoreButton(String id)` | `lib/features/profile/presentation/screens/payment_screen.dart` |
| 2026-12-03 | added | `profile_payment_cardSetDefaultItem_<id>` | Profile | Payment | "Set as default" in a card's actions dialog by card id | `AppButton` | tap | `ProfileWidgetKeys.paymentCardSetDefaultItem(String id)` | `lib/features/profile/presentation/screens/payment_screen.dart` |
| 2026-12-03 | added | `profile_payment_cardDefaultChip_<id>` | Profile | Payment | "Default" badge on the default card row by card id | `AppToneBadge` | read | `ProfileWidgetKeys.paymentCardDefaultChip(String id)` | `lib/features/profile/presentation/screens/payment_screen.dart` |
| 2026-12-03 | added | `tripHistory_tripLoading_page` | Trip History | Trip Loading | Page root (trip opened from a notification, loading) | `Scaffold` | wait | `TripHistoryWidgetKeys.tripLoadingPage` | `lib/features/trip_history/presentation/widgets/trip_scope.dart` |
| 2026-12-03 | removed (replaced by the Back to Home button) | `booking_confirmation_backButton` | Booking | Booking confirmation |  |  |  |  | `lib/features/booking/presentation/screens/booking_confirmation_screen.dart` |
| 2026-12-03 | removed (Share Ride hidden for now) | `booking_confirmation_shareButton` | Booking | Booking confirmation |  |  |  |  | `lib/features/booking/presentation/screens/booking_confirmation_screen.dart` |
| 2026-12-03 | removed (card options moved to a dialog) | `common_actionSheet_page` | Profile | Payment |  |  |  |  | `lib/features/profile/presentation/screens/payment_screen.dart` |
| 2026-12-02 | added | `common_moreMenu_moreButton` | Common | More menu | ⋮ button (default; a screen passes its own) | `AppMoreMenu` | tap | `CommonWidgetKeys.moreButton` | `lib/core/widgets/dropdowns/app_more_menu.dart` |
| 2026-12-02 | added | `common_dialog_secondaryButton` | Common | Confirmation dialog | Second button ("Choose from Gallery") | `AppButton` | tap | `CommonWidgetKeys.dialogSecondaryButton` | `lib/core/widgets/dialogs/app_dialog.dart` |
| 2026-12-02 | added | `common_loadingOverlay_page` | Common | Loading overlay | Blocking loading overlay | `AppLoadingOverlay` | wait | `CommonWidgetKeys.loadingOverlay` | `lib/core/widgets/dialogs/app_loading_overlay.dart` |
| 2026-12-02 | added | `common_calendar_monthText` | Common | Calendar | "July 2025" month title | `Text` | read | `CommonWidgetKeys.calendarMonthText` | `lib/core/widgets/calendar/app_calendar.dart` |
| 2026-12-02 | added | `common_calendar_previousMonthButton` | Common | Calendar | ‹ previous month | `PressableContainer` | tap | `CommonWidgetKeys.calendarPreviousMonthButton` | `lib/core/widgets/calendar/app_calendar.dart` |
| 2026-12-02 | added | `common_calendar_nextMonthButton` | Common | Calendar | › next month | `PressableContainer` | tap | `CommonWidgetKeys.calendarNextMonthButton` | `lib/core/widgets/calendar/app_calendar.dart` |
| 2026-12-02 | added | `common_calendar_day_<yyyy-MM-dd>` | Common | Calendar | Day of the shown month by date (yyyy-MM-dd) | `PressableContainer` | tap | `CommonWidgetKeys.calendarDay(String id)` | `lib/core/widgets/calendar/app_calendar.dart` |
| 2026-12-02 | added | `common_phoneField_countryCodeButton` | Common | Phone field | Country code "🇺🇸 +1 ⌄" prefix (opens the picker; locked in production) | `PressableContainer` | tap | `CommonWidgetKeys.phoneFieldCountryCodeButton` | `lib/core/widgets/text_fields/phone_field.dart` |
| 2026-12-02 | added | `common_countryPicker_page` | Common | Country picker | Country picker sheet root | `Column` | wait | `CommonWidgetKeys.countryPickerSheet` | `lib/core/widgets/bottom_sheets/country_picker_sheet.dart` |
| 2026-12-02 | added | `common_countryPicker_searchField` | Common | Country picker | Search by name or dial code | `CustomFormField` | type | `CommonWidgetKeys.countryPickerSearchField` | `lib/core/widgets/bottom_sheets/country_picker_sheet.dart` |
| 2026-12-02 | added | `common_countryPicker_item_<isoCode>` | Common | Country picker | Country row by ISO code (e.g. US) | `PressableContainer` | tap | `CommonWidgetKeys.countryPickerItem(String isoCode)` | `lib/core/widgets/bottom_sheets/country_picker_sheet.dart` |
| 2026-12-02 | added | `common_imageSource_page` | Common | Image source picker | Image source dialog root | `AppDialog` | wait | `CommonWidgetKeys.imageSourceDialog` | `lib/core/widgets/dialogs/image_source_dialog.dart` |
| 2026-12-02 | added | `common_imageSource_cameraTile` | Common | Image source picker | "Take Photo" option | `AppButton` | tap | `CommonWidgetKeys.imageSourceCameraButton` | `lib/core/widgets/dialogs/image_source_dialog.dart` |
| 2026-12-02 | added | `common_imageSource_galleryTile` | Common | Image source picker | "Choose from Gallery" option | `AppButton` | tap | `CommonWidgetKeys.imageSourceGalleryButton` | `lib/core/widgets/dialogs/image_source_dialog.dart` |
| 2026-12-02 | renamed from auth_forgotPassword_emailField | `auth_forgotPassword_phoneField` | Auth | Forgot password | Phone number | `PhoneField` | type | `AuthWidgetKeys.forgotPasswordPhoneField` | `lib/features/auth/presentation/screens/forgot_password_screen.dart` |
| 2026-12-02 | added | `auth_resetPassword_passwordToggle` | Auth | Reset password | New password show / hide toggle | `PressableContainer` | tap | `AuthWidgetKeys.resetPasswordToggle` | `lib/features/auth/presentation/screens/reset_password_screen.dart` |
| 2026-12-02 | added | `auth_resetPassword_confirmToggle` | Auth | Reset password | Confirm password show / hide toggle | `PressableContainer` | tap | `AuthWidgetKeys.resetPasswordConfirmToggle` | `lib/features/auth/presentation/screens/reset_password_screen.dart` |
| 2026-12-02 | added | `booking_whereTo_page` | Booking | Where to | Page root | `Scaffold` | wait | `BookingWidgetKeys.page` | `lib/features/booking/presentation/screens/booking_request_screen.dart` |
| 2026-12-02 | added | `booking_whereTo_map` | Booking | Where to | Map with the route and pins | `AppMap` | read | `BookingWidgetKeys.map` | `lib/features/booking/presentation/screens/booking_request_screen.dart` |
| 2026-12-02 | added | `booking_whereTo_typeControl` | Booking | Where to | "Pickup / Drop Off" ↔ "Option for Hourly" switch (options: `common_segmentedControl_option_<type>`) | `AppSegmentedControl` | tap | `BookingWidgetKeys.typeControl` | `lib/features/booking/presentation/screens/booking_request_screen.dart` |
| 2026-12-02 | added | `booking_whereTo_whereToText` | Booking | Where to | "Where to?" title | `Text` | read | `BookingWidgetKeys.whereToText` | `lib/features/booking/presentation/screens/booking_request_screen.dart` |
| 2026-12-02 | added | `booking_whereTo_pickupField` | Booking | Where to | "Enter Pickup Location" field | `CustomFormField` | type | `BookingWidgetKeys.pickupField` | `lib/features/booking/presentation/screens/booking_request_screen.dart` |
| 2026-12-02 | added | `booking_whereTo_dropOffField` | Booking | Where to | "Enter Dropoff Location" field (Pickup / Drop Off) | `CustomFormField` | type | `BookingWidgetKeys.dropOffField` | `lib/features/booking/presentation/screens/booking_request_screen.dart` |
| 2026-12-02 | added | `booking_whereTo_hoursField` | Booking | Where to | "Select Hours" field (Hourly) | `AppSelectField` | tap | `BookingWidgetKeys.hoursField` | `lib/features/booking/presentation/screens/booking_request_screen.dart` |
| 2026-12-02 | added | `booking_whereTo_dateTimeField` | Booking | Where to | Pickup date and time field | `AppSelectField` | tap | `BookingWidgetKeys.dateTimeField` | `lib/features/booking/presentation/screens/booking_request_screen.dart` |
| 2026-12-02 | added | `booking_whereTo_boosterSeatCheckbox` | Booking | Where to | "Including Kids booster seat" | `AppCheckbox` | tap | `BookingWidgetKeys.boosterSeatCheckbox` | `lib/features/booking/presentation/screens/booking_request_screen.dart` |
| 2026-12-02 | added | `booking_whereTo_airportPickupCheckbox` | Booking | Where to | "Is it Airport Pickup Location" | `AppCheckbox` | tap | `BookingWidgetKeys.airportPickupCheckbox` | `lib/features/booking/presentation/screens/booking_request_screen.dart` |
| 2026-12-02 | added | `booking_whereTo_continueButton` | Booking | Where to | Continue (enabled once the form is complete) | `AppButton` | tap | `BookingWidgetKeys.continueButton` | `lib/features/booking/presentation/screens/booking_request_screen.dart` |
| 2026-12-02 | added | `booking_chooseLocation_page` | Booking | Choose Locations | Page root | `Scaffold` | wait | `BookingWidgetKeys.chooseLocationPage` | `lib/features/booking/presentation/screens/choose_location_screen.dart` |
| 2026-12-02 | added | `booking_chooseLocation_pickupField` | Booking | Choose Locations | "Current Location" pickup field | `CustomFormField` | type | `BookingWidgetKeys.chooseLocationPickupField` | `lib/features/booking/presentation/screens/choose_location_screen.dart` |
| 2026-12-02 | added | `booking_chooseLocation_dropOffField` | Booking | Choose Locations | "Where are you going?" drop-off field | `CustomFormField` | type | `BookingWidgetKeys.chooseLocationDropOffField` | `lib/features/booking/presentation/screens/choose_location_screen.dart` |
| 2026-12-02 | added | `booking_chooseLocation_placeSuggestionTile_<placeId>` | Booking | Choose Locations | Search suggestion by place id | `AppTile` | tap | `BookingWidgetKeys.placeSuggestionTile(String placeId)` | `lib/features/booking/presentation/screens/choose_location_screen.dart` |
| 2026-12-02 | added | `booking_chooseLocation_recentDestinationsText` | Booking | Choose Locations | "Recent Destinations" title | `Text` | read | `BookingWidgetKeys.recentDestinationsText` | `lib/features/booking/presentation/screens/choose_location_screen.dart` |
| 2026-12-02 | added | `booking_chooseLocation_recentDestinationTile_<id>` | Booking | Choose Locations | Recent destination by place id (long-press: remove) | `AppTile` | tap | `BookingWidgetKeys.recentDestinationTile(String id)` | `lib/features/booking/presentation/screens/choose_location_screen.dart` |
| 2026-12-02 | added | `booking_chooseOnMap_page` | Booking | Choose on map | Page root | `Scaffold` | wait | `BookingWidgetKeys.chooseOnMapPage` | `lib/features/booking/presentation/screens/choose_on_map_screen.dart` |
| 2026-12-02 | added | `booking_chooseOnMap_map` | Booking | Choose on map | Map | `AppMap` | drag | `BookingWidgetKeys.chooseOnMapMap` | `lib/features/booking/presentation/screens/choose_on_map_screen.dart` |
| 2026-12-02 | added | `booking_chooseOnMap_pin` | Booking | Choose on map | Centre pin | `SizedBox` | read | `BookingWidgetKeys.chooseOnMapPin` | `lib/features/booking/presentation/screens/choose_on_map_screen.dart` |
| 2026-12-02 | added | `booking_chooseOnMap_backButton` | Booking | Choose on map | Back | `AppCircleButton` | tap | `BookingWidgetKeys.chooseOnMapBackButton` | `lib/features/booking/presentation/screens/choose_on_map_screen.dart` |
| 2026-12-02 | added | `booking_chooseOnMap_titleText` | Booking | Choose on map | "Select your location" title | `Text` | read | `BookingWidgetKeys.chooseOnMapTitleText` | `lib/features/booking/presentation/screens/choose_on_map_screen.dart` |
| 2026-12-02 | added | `booking_chooseOnMap_changeButton` | Booking | Choose on map | "Change" (back to search) | `AppButton` | tap | `BookingWidgetKeys.chooseOnMapChangeButton` | `lib/features/booking/presentation/screens/choose_on_map_screen.dart` |
| 2026-12-02 | added | `booking_chooseOnMap_placeNameText` | Booking | Choose on map | Place name under the pin ("203") | `Text` | read | `BookingWidgetKeys.chooseOnMapPlaceNameText` | `lib/features/booking/presentation/screens/choose_on_map_screen.dart` |
| 2026-12-02 | added | `booking_chooseOnMap_addressText` | Booking | Choose on map | Address under the pin | `Text` | read | `BookingWidgetKeys.chooseOnMapAddressText` | `lib/features/booking/presentation/screens/choose_on_map_screen.dart` |
| 2026-12-02 | added | `booking_chooseOnMap_confirmButton` | Booking | Choose on map | "Select Pickup" / "Select Drop" | `AppButton` | tap | `BookingWidgetKeys.chooseOnMapConfirmButton` | `lib/features/booking/presentation/screens/choose_on_map_screen.dart` |
| 2026-12-02 | added | `booking_chooseVehicle_page` | Booking | Choose vehicle | Page root | `Scaffold` | wait | `BookingWidgetKeys.chooseVehiclePage` | `lib/features/booking/presentation/screens/choose_vehicle_screen.dart` |
| 2026-12-02 | added | `booking_chooseVehicle_vehicleCard_<id>` | Booking | Choose vehicle | Vehicle card by vehicle id (tap selects) | `PressableContainer` | tap | `BookingWidgetKeys.vehicleCard(String id)` | `lib/features/booking/presentation/screens/choose_vehicle_screen.dart` |
| 2026-12-02 | added | `booking_chooseVehicle_bookNowButton` | Booking | Choose vehicle | "Continue" (opens Ride Summary; was "Book Now", same key) | `AppButton` | tap | `BookingWidgetKeys.chooseVehicleBookNowButton` | `lib/features/booking/presentation/screens/choose_vehicle_screen.dart` |
| 2026-12-02 | added | `booking_pickupDateTime_page` | Booking | Pickup date | Page root | `Scaffold` | wait | `BookingWidgetKeys.pickupDateTimePage` | `lib/features/booking/presentation/screens/pickup_date_time_screen.dart` |
| 2026-12-02 | added | `booking_pickupDateTime_calendar` | Booking | Pickup date | Calendar | `AppCalendar` | tap | `BookingWidgetKeys.pickupDateTimeCalendar` | `lib/features/booking/presentation/screens/pickup_date_time_screen.dart` |
| 2026-12-02 | added | `booking_pickupDateTime_eventText` | Booking | Pickup date | "Pickup: July 20 at 11:00 AM" | `Text` | read | `BookingWidgetKeys.pickupDateTimeEventText` | `lib/features/booking/presentation/screens/pickup_date_time_screen.dart` |
| 2026-12-02 | added | `booking_pickupDateTime_scheduleButton` | Booking | Pickup date | "Schedule" | `AppButton` | tap | `BookingWidgetKeys.pickupDateTimeScheduleButton` | `lib/features/booking/presentation/screens/pickup_date_time_screen.dart` |
| 2026-12-02 | added | `booking_confirmation_page` | Booking | Booking confirmation | Page root | `Scaffold` | wait | `BookingWidgetKeys.confirmationPage` | `lib/features/booking/presentation/screens/booking_confirmation_screen.dart` |
| 2026-12-02 | added | `booking_confirmation_titleText` | Booking | Booking confirmation | "Your SUV Ride is booked." | `Text` | read | `BookingWidgetKeys.confirmationTitleText` | `lib/features/booking/presentation/screens/booking_confirmation_screen.dart` |
| 2026-12-02 | added | `booking_confirmation_route` | Booking | Booking confirmation | Pickup → drop-off | `RouteCard` | read | `BookingWidgetKeys.confirmationRoute` | `lib/features/booking/presentation/screens/booking_confirmation_screen.dart` |
| 2026-12-02 | added | `booking_confirmation_dateTimeText` | Booking | Booking confirmation | "Tue, 13 Oct · 9:00 AM" pickup time | `Text` | read | `BookingWidgetKeys.confirmationDateTimeText` | `lib/features/booking/presentation/screens/booking_confirmation_screen.dart` |
| 2026-12-02 | added | `booking_confirmation_status` | Booking | Booking confirmation | "Driver pending" status | `AppStatusLabel` | read | `BookingWidgetKeys.confirmationStatus` | `lib/features/booking/presentation/screens/booking_confirmation_screen.dart` |
| 2026-12-02 | added | `booking_confirmation_cancelButton` | Booking | Booking confirmation | "Cancel" | `AppTextLink` | tap | `BookingWidgetKeys.confirmationCancelButton` | `lib/features/booking/presentation/screens/booking_confirmation_screen.dart` |
| 2026-12-02 | added | `home_home_greetingText` | Home | Home | "Good Morning, Alex" greeting | `TypewriterText` | read | `HomeWidgetKeys.greetingText` | `lib/features/home/presentation/screens/home_screen.dart` |
| 2026-12-02 | added | `home_home_map` | Home | Home | Map | `HomeMap` | read | `HomeWidgetKeys.map` | `lib/features/home/presentation/screens/home_screen.dart` |
| 2026-12-02 | added | `home_home_whereToText` | Home | Home | "Where to?" title | `Text` | read | `HomeWidgetKeys.whereToText` | `lib/features/home/presentation/screens/home_screen.dart` |
| 2026-12-02 | added | `home_home_dropOffField` | Home | Home | "Enter DropOff Location" field (read-only, rotating hints) | `AnimatedHintField` | tap | `HomeWidgetKeys.dropOffField` | `lib/features/home/presentation/screens/home_screen.dart` |
| 2026-12-02 | added | `home_home_savedPlaceTile_<id>` | Home | Home | Saved place by place id | `AppTile` | tap | `HomeWidgetKeys.savedPlaceTile(String id)` | `lib/features/home/presentation/screens/home_screen.dart` |
| 2026-12-02 | added | `profile_profile_scrollView` | Profile | Profile | Scrollable content, pull down to refresh the profile | `SingleChildScrollView` | swipe | `ProfileWidgetKeys.scrollView` | `lib/features/profile/presentation/screens/profile_screen.dart` |
| 2026-12-02 | added | `profile_personalDetails_page` | Profile | Personal Details | Page root (view mode) | `Scaffold` | wait | `ProfileWidgetKeys.personalDetailsPage` | `lib/features/profile/presentation/screens/personal_details_screen.dart` |
| 2026-12-02 | added | `profile_personalDetails_editButton` | Profile | Personal Details | "Edit" action (view mode) | `AppTextLink` | tap | `ProfileWidgetKeys.personalDetailsEditButton` | `lib/features/profile/presentation/screens/personal_details_screen.dart` |
| 2026-12-02 | added | `profile_personalDetails_avatarImage` | Profile | Personal Details | Profile photo with the edit-photo badge (both modes) | `AppAvatar` | read | `ProfileWidgetKeys.personalDetailsAvatarImage` | `lib/features/profile/presentation/screens/personal_details_screen.dart` |
| 2026-12-02 | added | `profile_personalDetails_nameField` | Profile | Personal Details | Full name (both modes; editable in Edit Profile) | `CustomFormField` | type | `ProfileWidgetKeys.personalDetailsNameField` | `lib/features/profile/presentation/screens/personal_details_screen.dart` |
| 2026-12-02 | added | `profile_personalDetails_emailField` | Profile | Personal Details | Email (both modes; editable in Edit Profile) | `EmailField` | type | `ProfileWidgetKeys.personalDetailsEmailField` | `lib/features/profile/presentation/screens/personal_details_screen.dart` |
| 2026-12-02 | added | `profile_personalDetails_phoneField` | Profile | Personal Details | Phone number (both modes; editable in Edit Profile) | `PhoneField` | type | `ProfileWidgetKeys.personalDetailsPhoneField` | `lib/features/profile/presentation/screens/personal_details_screen.dart` |
| 2026-12-02 | added | `profile_editProfile_page` | Profile | Personal Details | Page root (Edit Profile mode) | `Scaffold` | wait | `ProfileWidgetKeys.editProfilePage` | `lib/features/profile/presentation/screens/personal_details_screen.dart` |
| 2026-12-02 | added | `profile_editProfile_saveButton` | Profile | Personal Details | "Save Changes" (Edit Profile mode) | `AppButton` | tap | `ProfileWidgetKeys.editProfileSaveButton` | `lib/features/profile/presentation/screens/personal_details_screen.dart` |
| 2026-12-02 | added | `profile_editProfile_emailChangeButton` | Profile | Personal Details | "Change" link in the email field (Edit Profile mode) | `AppTextLink` | tap | `ProfileWidgetKeys.editProfileEmailChangeButton` | `lib/features/profile/presentation/screens/personal_details_screen.dart` |
| 2026-12-02 | added | `profile_editProfile_phoneChangeButton` | Profile | Personal Details | "Change" link in the phone field (Edit Profile mode) | `AppTextLink` | tap | `ProfileWidgetKeys.editProfilePhoneChangeButton` | `lib/features/profile/presentation/screens/personal_details_screen.dart` |
| 2026-12-02 | renamed from profile_changeContact_sheet | `profile_changeContact_dialog` | Profile | Change Contact Dialog | Dialog root (change email / phone) | `AppDialogFrame` | wait | `ProfileWidgetKeys.changeContactDialog` | `lib/features/profile/presentation/widgets/change_contact_dialog.dart` |
| 2026-12-02 | added | `profile_changeContact_closeButton` | Profile | Change Contact Dialog | Close (✕) button | `AppCircleButton.close` | tap | `ProfileWidgetKeys.changeContactCloseButton` | `lib/features/profile/presentation/widgets/change_contact_dialog.dart` |
| 2026-12-02 | added | `profile_changeContact_emailField` | Profile | Change Contact Dialog | New email | `EmailField` | type | `ProfileWidgetKeys.changeContactEmailField` | `lib/features/profile/presentation/widgets/change_contact_dialog.dart` |
| 2026-12-02 | added | `profile_changeContact_phoneField` | Profile | Change Contact Dialog | New phone number | `PhoneField` | type | `ProfileWidgetKeys.changeContactPhoneField` | `lib/features/profile/presentation/widgets/change_contact_dialog.dart` |
| 2026-12-02 | added | `profile_changeContact_sendCodeButton` | Profile | Change Contact Dialog | "Send Code" (email / phone) | `AppButton` | tap | `ProfileWidgetKeys.changeContactSendCodeButton` | `lib/features/profile/presentation/widgets/change_contact_dialog.dart` |
| 2026-12-02 | added | `profile_changeContact_otpField` | Profile | Change Contact Dialog | Code sent to the new email / number | `OtpField` | type | `ProfileWidgetKeys.changeContactOtpField` | `lib/features/profile/presentation/widgets/change_contact_dialog.dart` |
| 2026-12-02 | added | `profile_changeContact_verifyButton` | Profile | Change Contact Dialog | "Verify" (saves the new email / number) | `AppButton` | tap | `ProfileWidgetKeys.changeContactVerifyButton` | `lib/features/profile/presentation/widgets/change_contact_dialog.dart` |
| 2026-12-02 | added | `profile_changeContact_editNumberLink` | Profile | Change Contact Dialog | "Edit email" / "Edit number" (back to the value step) | `AppTextLink` | tap | `ProfileWidgetKeys.changeContactEditNumberLink` | `lib/features/profile/presentation/widgets/change_contact_dialog.dart` |
| 2026-12-02 | added | `profile_changePassword_page` | Profile | Change Password | Page root | `Scaffold` | wait | `ProfileWidgetKeys.changePasswordPage` | `lib/features/profile/presentation/screens/change_password_screen.dart` |
| 2026-12-02 | added | `profile_changePassword_currentField` | Profile | Change Password | Current password | `PasswordField` | type | `ProfileWidgetKeys.changePasswordCurrentField` | `lib/features/profile/presentation/screens/change_password_screen.dart` |
| 2026-12-02 | added | `profile_changePassword_currentToggle` | Profile | Change Password | Current password show / hide toggle | `PressableContainer` | tap | `ProfileWidgetKeys.changePasswordCurrentToggle` | `lib/features/profile/presentation/screens/change_password_screen.dart` |
| 2026-12-02 | added | `profile_changePassword_newField` | Profile | Change Password | New password | `PasswordField` | type | `ProfileWidgetKeys.changePasswordNewField` | `lib/features/profile/presentation/screens/change_password_screen.dart` |
| 2026-12-02 | added | `profile_changePassword_newToggle` | Profile | Change Password | New password show / hide toggle | `PressableContainer` | tap | `ProfileWidgetKeys.changePasswordNewToggle` | `lib/features/profile/presentation/screens/change_password_screen.dart` |
| 2026-12-02 | added | `profile_changePassword_confirmField` | Profile | Change Password | Confirm new password | `PasswordField` | type | `ProfileWidgetKeys.changePasswordConfirmField` | `lib/features/profile/presentation/screens/change_password_screen.dart` |
| 2026-12-02 | added | `profile_changePassword_confirmToggle` | Profile | Change Password | Confirm new password show / hide toggle | `PressableContainer` | tap | `ProfileWidgetKeys.changePasswordConfirmToggle` | `lib/features/profile/presentation/screens/change_password_screen.dart` |
| 2026-12-02 | added | `profile_changePassword_saveButton` | Profile | Change Password | "Save Changes" | `AppButton` | tap | `ProfileWidgetKeys.changePasswordSaveButton` | `lib/features/profile/presentation/screens/change_password_screen.dart` |
| 2026-12-02 | added | `profile_payment_page` | Profile | Payment | Page root | `Scaffold` | wait | `ProfileWidgetKeys.paymentPage` | `lib/features/profile/presentation/screens/payment_screen.dart` |
| 2026-12-02 | added | `profile_payment_addButton` | Profile | Payment | "+" add card | `AppCircleButton` | tap | `ProfileWidgetKeys.paymentAddButton` | `lib/features/profile/presentation/screens/payment_screen.dart` |
| 2026-12-02 | added | `profile_payment_emptyState` | Profile | Payment | "No saved cards" | `AppEmptyState` | read | `ProfileWidgetKeys.paymentEmptyState` | `lib/features/profile/presentation/screens/payment_screen.dart` |
| 2026-12-02 | added | `profile_payment_emptyAddButton` | Profile | Payment | "Add your card" (empty state) | `AppButton` | tap | `ProfileWidgetKeys.paymentEmptyAddButton` | `lib/features/profile/presentation/screens/payment_screen.dart` |
| 2026-12-02 | added | `profile_payment_cardTile_<id>` | Profile | Payment | Saved card row by card id | `AppTile` | read | `ProfileWidgetKeys.paymentCardTile(String id)` | `lib/features/profile/presentation/screens/payment_screen.dart` |
| 2026-12-02 | added | `profile_payment_cardDeleteButton_<id>` | Profile | Payment | "Remove card" in a card's actions dialog by card id | `AppButton` | tap | `ProfileWidgetKeys.paymentCardDeleteButton(String id)` | `lib/features/profile/presentation/screens/payment_screen.dart` |
| 2026-12-02 | added | `profile_addCard_page` | Profile | Card Details (add / view / edit) | Page root, add mode | `Scaffold` | wait | `ProfileWidgetKeys.addCardPage` | `lib/features/profile/presentation/screens/card_details_screen.dart` |
| 2026-12-02 | added | `profile_cardDetails_page` | Profile | Card Details (add / view / edit) | Page root, read-only mode | `Scaffold` | wait | `ProfileWidgetKeys.cardDetailsPage` | `lib/features/profile/presentation/screens/card_details_screen.dart` |
| 2026-12-02 | added | `profile_editCard_page` | Profile | Card Details (add / view / edit) | Page root, edit mode | `Scaffold` | wait | `ProfileWidgetKeys.editCardPage` | `lib/features/profile/presentation/screens/card_details_screen.dart` |
| 2026-12-02 | added | `profile_cardDetails_editButton` | Profile | Card Details (add / view / edit) | "Edit" action (read-only mode) | `AppTextLink` | tap | `ProfileWidgetKeys.cardDetailsEditButton` | `lib/features/profile/presentation/screens/card_details_screen.dart` |
| 2026-12-02 | added | `profile_cardDetails_numberField` | Profile | Card Details (add / view / edit) | Card number | `CustomFormField` | type | `ProfileWidgetKeys.cardDetailsNumberField` | `lib/features/profile/presentation/screens/card_details_screen.dart` |
| 2026-12-02 | added | `profile_cardDetails_holderNameField` | Profile | Card Details (add / view / edit) | Card holder name | `CustomFormField` | type | `ProfileWidgetKeys.cardDetailsHolderNameField` | `lib/features/profile/presentation/screens/card_details_screen.dart` |
| 2026-12-02 | added | `profile_cardDetails_expiryField` | Profile | Card Details (add / view / edit) | Expiry date (MM-YYYY) | `CustomFormField` | type | `ProfileWidgetKeys.cardDetailsExpiryField` | `lib/features/profile/presentation/screens/card_details_screen.dart` |
| 2026-12-02 | added | `profile_cardDetails_cvvField` | Profile | Card Details (add / view / edit) | CVV | `CustomFormField` | type | `ProfileWidgetKeys.cardDetailsCvvField` | `lib/features/profile/presentation/screens/card_details_screen.dart` |
| 2026-12-02 | added | `profile_addCard_submitButton` | Profile | Card Details (add / view / edit) | "Add Account" (add mode) | `AppButton` | tap | `ProfileWidgetKeys.addCardSubmitButton` | `lib/features/profile/presentation/screens/card_details_screen.dart` |
| 2026-12-02 | added | `profile_editCard_saveButton` | Profile | Card Details (add / view / edit) | "Save Changes" (edit mode) | `AppButton` | tap | `ProfileWidgetKeys.editCardSaveButton` | `lib/features/profile/presentation/screens/card_details_screen.dart` |
| 2026-12-02 | added | `tripHistory_tripHistory_tabsSegmented` | Trip History | Trip History | Upcoming / Past switch | `AppSegmentedControl` | tap | `TripHistoryWidgetKeys.tabsSegmented` | `lib/features/trip_history/presentation/screens/trip_history_screen.dart` |
| 2026-12-02 | added | `tripHistory_tripHistory_upcomingEmptyState` | Trip History | Trip History | "No upcoming rides" | `AppEmptyState` | read | `TripHistoryWidgetKeys.upcomingEmptyState` | `lib/features/trip_history/presentation/screens/trip_history_screen.dart` |
| 2026-12-02 | added | `tripHistory_tripHistory_pastEmptyState` | Trip History | Trip History | "No past rides" | `AppEmptyState` | read | `TripHistoryWidgetKeys.pastEmptyState` | `lib/features/trip_history/presentation/screens/trip_history_screen.dart` |
| 2026-12-02 | added | `tripHistory_tripHistory_upcomingList` | Trip History | Trip History | Upcoming trips list | `ListView` | scroll | `TripHistoryWidgetKeys.upcomingList` | `lib/features/trip_history/presentation/screens/trip_history_screen.dart` |
| 2026-12-02 | added | `tripHistory_tripHistory_pastList` | Trip History | Trip History | Past trips list | `ListView` | scroll | `TripHistoryWidgetKeys.pastList` | `lib/features/trip_history/presentation/screens/trip_history_screen.dart` |
| 2026-12-02 | added | `tripHistory_tripHistory_tripCard_<id>` | Trip History | Trip History | Trip card by trip id | `TripCard` | tap | `TripHistoryWidgetKeys.tripCard(String id)` | `lib/features/trip_history/presentation/screens/trip_history_screen.dart` |
| 2026-12-02 | added | `tripHistory_tripHistory_viewDetailsLink_<id>` | Trip History | Trip History | "View trip details ›" on a card by trip id | `AppTextLink` | tap | `TripHistoryWidgetKeys.viewDetailsLink(String id)` | `lib/features/trip_history/presentation/screens/trip_history_screen.dart` |
| 2026-12-02 | added | `tripHistory_tripDetails_page` | Trip History | Trip Details | Page root | `Scaffold` | wait | `TripHistoryWidgetKeys.detailsPage` | `lib/features/trip_history/presentation/screens/trip_details_screen.dart` |
| 2026-12-02 | added | `tripHistory_tripDetails_moreButton` | Trip History | Trip Details | ⋮ menu button | `AppMoreMenu` | tap | `TripHistoryWidgetKeys.detailsMoreButton` | `lib/features/trip_history/presentation/screens/trip_details_screen.dart` |
| 2026-12-02 | added | `tripHistory_tripDetails_viewReceiptMenuItem` | Trip History | Trip Details | "View Receipt" menu row (completed trips) | `MenuItemButton` | tap | `TripHistoryWidgetKeys.detailsViewReceiptMenuItem` | `lib/features/trip_history/presentation/screens/trip_details_screen.dart` |
| 2026-12-02 | added | `tripHistory_tripDetails_getHelpMenuItem` | Trip History | Trip Details | "Get help with this ride" menu row | `MenuItemButton` | tap | `TripHistoryWidgetKeys.detailsGetHelpMenuItem` | `lib/features/trip_history/presentation/screens/trip_details_screen.dart` |
| 2026-12-02 | added | `tripHistory_tripDetails_map` | Trip History | Trip Details | Route map | `TripRouteMap` | read | `TripHistoryWidgetKeys.detailsMap` | `lib/features/trip_history/presentation/screens/trip_details_screen.dart` |
| 2026-12-02 | added | `tripHistory_tripDetails_dateTimeText` | Trip History | Trip Details | "Tue, 13 Oct · 9:00 AM" | `Text` | read | `TripHistoryWidgetKeys.detailsDateTimeText` | `lib/features/trip_history/presentation/screens/trip_details_screen.dart` |
| 2026-12-02 | added | `tripHistory_tripDetails_statusLabel` | Trip History | Trip Details | Trip status ("Driver assigned") | `TripStatusLabel` | read | `TripHistoryWidgetKeys.detailsStatusLabel` | `lib/features/trip_history/presentation/screens/trip_details_screen.dart` |
| 2026-12-02 | added | `tripHistory_tripDetails_vehicleRow` | Trip History | Trip Details | Vehicle type, time, distance and fare | `TripVehicleRow` | read | `TripHistoryWidgetKeys.detailsVehicleRow` | `lib/features/trip_history/presentation/screens/trip_details_screen.dart` |
| 2026-12-02 | added | `tripHistory_tripDetails_routeBox` | Trip History | Trip Details | Pickup / drop-off | `TripRouteBox` | read | `TripHistoryWidgetKeys.detailsRouteBox` | `lib/features/trip_history/presentation/screens/trip_details_screen.dart` |
| 2026-12-02 | added | `tripHistory_tripDetails_pendingBanner` | Trip History | Trip Details | "Driver assignment pending" notice (pending trips) | `AppInfoBanner` | read | `TripHistoryWidgetKeys.detailsPendingBanner` | `lib/features/trip_history/presentation/screens/trip_details_screen.dart` |
| 2026-12-02 | added | `tripHistory_tripDetails_cancelRideButton` | Trip History | Trip Details | "Cancel Ride" | `AppTextLink` | tap | `TripHistoryWidgetKeys.detailsCancelRideButton` | `lib/features/trip_history/presentation/screens/trip_details_screen.dart` |
| 2026-12-02 | added | `tripHistory_tripReceipt_page` | Trip History | Trip Receipt | Page root | `Scaffold` | wait | `TripHistoryWidgetKeys.receiptPage` | `lib/features/trip_history/presentation/screens/trip_receipt_screen.dart` |
| 2026-12-02 | added | `tripHistory_tripReceipt_dateTimeText` | Trip History | Trip Receipt | Trip date and time | `Text` | read | `TripHistoryWidgetKeys.receiptDateTimeText` | `lib/features/trip_history/presentation/screens/trip_receipt_screen.dart` |
| 2026-12-02 | added | `tripHistory_tripReceipt_pickupText` | Trip History | Trip Receipt | Pickup address | `Text` | read | `TripHistoryWidgetKeys.receiptPickupText` | `lib/features/trip_history/presentation/screens/trip_receipt_screen.dart` |
| 2026-12-02 | added | `tripHistory_tripReceipt_dropOffText` | Trip History | Trip Receipt | Drop-off address | `Text` | read | `TripHistoryWidgetKeys.receiptDropOffText` | `lib/features/trip_history/presentation/screens/trip_receipt_screen.dart` |
| 2026-12-02 | added | `tripHistory_tripReceipt_rideFareText` | Trip History | Trip Receipt | Ride fare amount | `Text` | read | `TripHistoryWidgetKeys.receiptRideFareText` | `lib/features/trip_history/presentation/screens/trip_receipt_screen.dart` |
| 2026-12-02 | added | `tripHistory_tripReceipt_totalPaidText` | Trip History | Trip Receipt | Total paid amount | `Text` | read | `TripHistoryWidgetKeys.receiptTotalPaidText` | `lib/features/trip_history/presentation/screens/trip_receipt_screen.dart` |
| 2026-12-02 | added | `tripHistory_cancelRide_page` | Trip History | Cancel Ride / Cancelled Ride | Page root | `Scaffold` | wait | `TripHistoryWidgetKeys.cancelPage` | `lib/features/trip_history/presentation/screens/cancel_trip_screen.dart` |
| 2026-12-02 | added | `tripHistory_cancelRide_map` | Trip History | Cancel Ride / Cancelled Ride | Route map | `TripRouteMap` | read | `TripHistoryWidgetKeys.cancelMap` | `lib/features/trip_history/presentation/screens/cancel_trip_screen.dart` |
| 2026-12-02 | added | `tripHistory_cancelRide_titleText` | Trip History | Cancel Ride / Cancelled Ride | "Cancel this scheduled ride?" / "This ride was cancelled" | `Text` | read | `TripHistoryWidgetKeys.cancelTitleText` | `lib/features/trip_history/presentation/screens/cancel_trip_screen.dart` |
| 2026-12-02 | added | `tripHistory_cancelRide_subtitleText` | Trip History | Cancel Ride / Cancelled Ride | "Review any cancellation fee…" / "No cancellation charge" | `Text` | read | `TripHistoryWidgetKeys.cancelSubtitleText` | `lib/features/trip_history/presentation/screens/cancel_trip_screen.dart` |
| 2026-12-02 | added | `tripHistory_cancelRide_vehicleRow` | Trip History | Cancel Ride / Cancelled Ride | Vehicle type, time, distance and fare | `TripVehicleRow` | read | `TripHistoryWidgetKeys.cancelVehicleRow` | `lib/features/trip_history/presentation/screens/cancel_trip_screen.dart` |
| 2026-12-02 | added | `tripHistory_cancelRide_routeBox` | Trip History | Cancel Ride / Cancelled Ride | Pickup / drop-off | `TripRouteBox` | read | `TripHistoryWidgetKeys.cancelRouteBox` | `lib/features/trip_history/presentation/screens/cancel_trip_screen.dart` |
| 2026-12-02 | added | `tripHistory_cancelRide_keepRideButton` | Trip History | Cancel Ride / Cancelled Ride | "Keep my ride" (back to details) | `AppButton` | tap | `TripHistoryWidgetKeys.cancelKeepRideButton` | `lib/features/trip_history/presentation/screens/cancel_trip_screen.dart` |
| 2026-12-02 | added | `tripHistory_cancelRide_confirmButton` | Trip History | Cancel Ride / Cancelled Ride | "Confirm Cancellation" (opens the confirm dialog) | `AppButton` | tap | `TripHistoryWidgetKeys.cancelConfirmButton` | `lib/features/trip_history/presentation/screens/cancel_trip_screen.dart` |
| 2026-12-02 | added | `tripHistory_cancelRide_backToPastButton` | Trip History | Cancel Ride / Cancelled Ride | "Back to past rides" (cancelled view; Trip History, Past tab) | `AppButton` | tap | `TripHistoryWidgetKeys.cancelBackToPastButton` | `lib/features/trip_history/presentation/screens/cancel_trip_screen.dart` |
| 2026-12-02 | added | `tripHistory_rideSupport_page` | Trip History | Ride Support | Page root | `Scaffold` | wait | `TripHistoryWidgetKeys.supportPage` | `lib/features/trip_history/presentation/screens/ride_support_screen.dart` |
| 2026-12-02 | added | `tripHistory_rideSupport_titleText` | Trip History | Ride Support | "How can we help?" | `Text` | read | `TripHistoryWidgetKeys.supportTitleText` | `lib/features/trip_history/presentation/screens/ride_support_screen.dart` |
| 2026-12-02 | added | `tripHistory_rideSupport_topicTile_<topic>` | Trip History | Ride Support | Help option by topic name | `AppTile` | tap | `TripHistoryWidgetKeys.supportTopicTile(String topic)` | `lib/features/trip_history/presentation/screens/ride_support_screen.dart` |
| 2026-12-02 | added | `tripHistory_rideSupport_backButton` | Trip History | Ride Support | "Back to trip details" | `AppButton` | tap | `TripHistoryWidgetKeys.supportBackButton` | `lib/features/trip_history/presentation/screens/ride_support_screen.dart` |
| 2026-12-02 | removed (sheet became a dialog) | `profile_changeContact_sheet` | Profile | Change Contact Dialog |  |  |  |  | `lib/features/profile/presentation/widgets/change_contact_dialog.dart` |
| 2026-12-02 | removed (email now sends a code too; the Send Code button covers both) | `profile_changeContact_saveButton` | Profile | Change Contact Dialog |  |  |  |  | `lib/features/profile/presentation/widgets/change_contact_dialog.dart` |
| 2026-12-01 | added | `common_toast_page` | Common | Toast | Toast card root (swipe to dismiss, hold to pause) | `AppToast` | wait | `CommonWidgetKeys.toast` | `lib/core/widgets/status/app_toast.dart` |
| 2026-12-01 | added | `common_toast_titleText` | Common | Toast | Title (or the message when there is no title) | `Text` | read | `CommonWidgetKeys.toastTitle` | `lib/core/widgets/status/app_toast.dart` |
| 2026-12-01 | added | `common_toast_messageText` | Common | Toast | Message under the title | `Text` | read | `CommonWidgetKeys.toastMessage` | `lib/core/widgets/status/app_toast.dart` |
| 2026-12-01 | added | `common_toast_closeButton` | Common | Toast | Close (✕) | `IconButton` | tap | `CommonWidgetKeys.toastCloseButton` | `lib/core/widgets/status/app_toast.dart` |
| 2026-12-01 | added | `dashboard_shell_page` | Dashboard | Dashboard shell | Page root | `Scaffold` | wait | `DashboardWidgetKeys.page` | `lib/features/dashboard/presentation/screens/dashboard_shell.dart` |
| 2026-12-01 | added | `profile_profile_page` | Profile | Profile | Page root | `Scaffold` | wait | `ProfileWidgetKeys.page` | `lib/features/profile/presentation/screens/profile_screen.dart` |
| 2026-12-01 | added | `profile_profile_avatarImage` | Profile | Profile | Profile photo | `AppAvatar` | read | `ProfileWidgetKeys.avatarImage` | `lib/features/profile/presentation/screens/profile_screen.dart` |
| 2026-12-01 | added | `profile_profile_nameText` | Profile | Profile | User's full name | `Text` | read | `ProfileWidgetKeys.nameText` | `lib/features/profile/presentation/screens/profile_screen.dart` |
| 2026-12-01 | added | `profile_profile_emailText` | Profile | Profile | User's email | `Text` | read | `ProfileWidgetKeys.emailText` | `lib/features/profile/presentation/screens/profile_screen.dart` |
| 2026-12-01 | added | `profile_profile_personalDetailsTile` | Profile | Profile | "Personal Details" row | `ProfileMenuTile` | tap | `ProfileWidgetKeys.personalDetailsTile` | `lib/features/profile/presentation/screens/profile_screen.dart` |
| 2026-12-01 | added | `profile_profile_changePasswordTile` | Profile | Profile | "Change Password" row | `ProfileMenuTile` | tap | `ProfileWidgetKeys.changePasswordTile` | `lib/features/profile/presentation/screens/profile_screen.dart` |
| 2026-12-01 | added | `profile_profile_paymentTile` | Profile | Profile | "Payment" row | `ProfileMenuTile` | tap | `ProfileWidgetKeys.paymentTile` | `lib/features/profile/presentation/screens/profile_screen.dart` |
| 2026-12-01 | added | `profile_profile_deleteAccountTile` | Profile | Profile | "Delete Account" row | `ProfileMenuTile` | tap | `ProfileWidgetKeys.deleteAccountTile` | `lib/features/profile/presentation/screens/profile_screen.dart` |
| 2026-12-01 | renamed from home_home_logoutButton | `profile_profile_logoutButton` | Profile | Profile | "Logout" row | `ProfileMenuTile` | tap | `ProfileWidgetKeys.logoutButton` | `lib/features/profile/presentation/screens/profile_screen.dart` |
| 2026-12-01 | added | `tripHistory_tripHistory_page` | Trip History | Trip History | Page root | `Scaffold` | wait | `TripHistoryWidgetKeys.page` | `lib/features/trip_history/presentation/screens/trip_history_screen.dart` |
| 2026-12-01 | removed (Logout moved to Profile → profile_profile_logoutButton) | `home_home_logoutButton` | Home | Home |  |  |  |  | `lib/features/home/presentation/screens/home_screen.dart` |

## Common

### Avatar

`lib/core/widgets/avatar/app_avatar.dart`

| Widget (element) | Type | Action | Key | Dart |
|---|---|---|---|---|
| Edit-photo badge | `PressableContainer` | tap | `common_avatar_editButton` | `CommonWidgetKeys.avatarEditButton` |

### Shared buttons

`lib/core/widgets/buttons/app_circle_button.dart`

| Widget (element) | Type | Action | Key | Dart |
|---|---|---|---|---|
| Back button (default; a screen with two passes its own) | `AppCircleButton.back` | tap | `common_shared_backButton` | `CommonWidgetKeys.backButton` |
| Close (✕) button of dialogs and sheets | `AppCircleButton.close` | tap | `common_shared_closeButton` | `CommonWidgetKeys.closeButton` |

### Map focus button

`lib/core/widgets/maps/map_focus_button.dart`

| Widget (element) | Type | Action | Key | Dart |
|---|---|---|---|---|
| Centre the map on my location (default) | `MapFocusButton` | tap | `common_map_focusButton` | `CommonWidgetKeys.mapFocusButton` |
| Re-centre the map on its route / pins (default) | `MapFocusButton.recenter` | tap | `common_map_recenterButton` | `CommonWidgetKeys.mapRecenterButton` |

### More menu

`lib/core/widgets/dropdowns/app_more_menu.dart`

| Widget (element) | Type | Action | Key | Dart |
|---|---|---|---|---|
| ⋮ button (default; a screen passes its own) | `AppMoreMenu` | tap | `common_moreMenu_moreButton` | `CommonWidgetKeys.moreButton` |

### Option sheet

`lib/core/widgets/bottom_sheets/app_option_sheet.dart`

| Widget (element) | Type | Action | Key | Dart |
|---|---|---|---|---|
| Sheet root (title + options; a screen passes each option's key) | `AppOptionSheet` | wait | `common_optionSheet_page` | `CommonWidgetKeys.optionSheet` |
| Sheet title | `Text` | read | `common_optionSheet_titleText` | `CommonWidgetKeys.optionSheetTitle` |

### Draggable sheet

`lib/core/widgets/bottom_sheets/app_draggable_sheet.dart`

| Widget (element) | Type | Action | Key | Dart |
|---|---|---|---|---|
| Sheet over a map (large handle; drag to resize) | `AppDraggableSheet` | swipe | `common_draggableSheet_page` | `CommonWidgetKeys.draggableSheet` |

### Toast

`lib/core/widgets/status/app_toast.dart`

| Widget (element) | Type | Action | Key | Dart |
|---|---|---|---|---|
| Toast card root (swipe to dismiss, hold to pause) | `AppToast` | wait | `common_toast_page` | `CommonWidgetKeys.toast` |
| Title (or the message when there is no title) | `Text` | read | `common_toast_titleText` | `CommonWidgetKeys.toastTitle` |
| Message under the title | `Text` | read | `common_toast_messageText` | `CommonWidgetKeys.toastMessage` |
| Close (✕) | `IconButton` | tap | `common_toast_closeButton` | `CommonWidgetKeys.toastCloseButton` |

### Confirmation dialog

`lib/core/widgets/dialogs/app_dialog.dart`

| Widget (element) | Type | Action | Key | Dart |
|---|---|---|---|---|
| Dialog card root | `AppDialog` | wait | `common_dialog_page` | `CommonWidgetKeys.dialog` |
| Title | `Text` | read | `common_dialog_titleText` | `CommonWidgetKeys.dialogTitle` |
| Tappable part of the message (e.g. a phone number) | `AppTextLink` | tap | `common_dialog_messageLink` | `CommonWidgetKeys.dialogMessageLink` |
| Main action ("Yes, Cancel", "Logout") | `AppButton` | tap | `common_dialog_confirmButton` | `CommonWidgetKeys.dialogConfirmButton` |
| Secondary text action ("Cancel") | `PressableContainer` | tap | `common_dialog_cancelButton` | `CommonWidgetKeys.dialogCancelButton` |
| Second button ("Choose from Gallery") | `AppButton` | tap | `common_dialog_secondaryButton` | `CommonWidgetKeys.dialogSecondaryButton` |

### Bottom navigation

`lib/core/widgets/bottom_nav_bar/app_bottom_nav_bar.dart`

| Widget (element) | Type | Action | Key | Dart |
|---|---|---|---|---|
| Tab by id ("home", "tripHistory", "profile") | `AppBottomNavBar` | tap | `common_bottomNav_tab_<id>` | `CommonWidgetKeys.bottomNavTab(String id)` |

### Segmented control

`lib/core/widgets/segmented/app_segmented_control.dart`

| Widget (element) | Type | Action | Key | Dart |
|---|---|---|---|---|
| One option ("Upcoming", "Past", "Pickup / Drop Off") by its id | `AppSegmentedControl` | tap | `common_segmentedControl_option_<id>` | `CommonWidgetKeys.segment(String id)` |

### Resend code timer

`lib/core/widgets/otp_fields/resend_code_timer.dart`

| Widget (element) | Type | Action | Key | Dart |
|---|---|---|---|---|
| Countdown text ("Resend code in 00:30") | `Text` | read | `common_resendTimer_countdownText` | `CommonWidgetKeys.resendCountdown` |
| "Resend code" link after the countdown | `AppTextLink` | tap | `common_resendTimer_resendButton` | `CommonWidgetKeys.resendCodeButton` |

### Password field

`lib/core/widgets/text_fields/password_field.dart`

| Widget (element) | Type | Action | Key | Dart |
|---|---|---|---|---|
| Show / hide password toggle | `PressableContainer` | tap | `common_passwordField_visibilityToggle` | `CommonWidgetKeys.passwordVisibilityToggle` |

### OTP field

`lib/core/widgets/otp_fields/otp_field.dart`

| Widget (element) | Type | Action | Key | Dart |
|---|---|---|---|---|
| Whole OTP input (type the full code) | `TextField` | type | `common_otpField_input` | `CommonWidgetKeys.otpInput` |

### Flavor banner (DEV / STAGING, every screen)

`lib/app/flavor_banner.dart`

| Widget (element) | Type | Action | Key | Dart |
|---|---|---|---|---|
| Flavor ribbon, top-right | `Banner` | read | `common_shared_flavorBanner` | `CommonWidgetKeys.flavorBanner` |

### Loading overlay

`lib/core/widgets/dialogs/app_loading_overlay.dart`

| Widget (element) | Type | Action | Key | Dart |
|---|---|---|---|---|
| Blocking loading overlay | `AppLoadingOverlay` | wait | `common_loadingOverlay_page` | `CommonWidgetKeys.loadingOverlay` |

### Calendar

`lib/core/widgets/calendar/app_calendar.dart`

| Widget (element) | Type | Action | Key | Dart |
|---|---|---|---|---|
| "July 2025" month title | `Text` | read | `common_calendar_monthText` | `CommonWidgetKeys.calendarMonthText` |
| ‹ previous month | `PressableContainer` | tap | `common_calendar_previousMonthButton` | `CommonWidgetKeys.calendarPreviousMonthButton` |
| › next month | `PressableContainer` | tap | `common_calendar_nextMonthButton` | `CommonWidgetKeys.calendarNextMonthButton` |
| Day of the shown month by date (yyyy-MM-dd) | `PressableContainer` | tap | `common_calendar_day_<yyyy-MM-dd>` | `CommonWidgetKeys.calendarDay(String id)` |

### Phone field

`lib/core/widgets/text_fields/phone_field.dart`

| Widget (element) | Type | Action | Key | Dart |
|---|---|---|---|---|
| Country code "🇺🇸 +1 ⌄" prefix (opens the picker; locked in production) | `PressableContainer` | tap | `common_phoneField_countryCodeButton` | `CommonWidgetKeys.phoneFieldCountryCodeButton` |

### Country picker

`lib/core/widgets/bottom_sheets/country_picker_sheet.dart`

| Widget (element) | Type | Action | Key | Dart |
|---|---|---|---|---|
| Country picker sheet root | `Column` | wait | `common_countryPicker_page` | `CommonWidgetKeys.countryPickerSheet` |
| Search by name or dial code | `CustomFormField` | type | `common_countryPicker_searchField` | `CommonWidgetKeys.countryPickerSearchField` |
| Country row by ISO code (e.g. US) | `PressableContainer` | tap | `common_countryPicker_item_<isoCode>` | `CommonWidgetKeys.countryPickerItem(String isoCode)` |

### Image source picker

`lib/core/widgets/dialogs/image_source_dialog.dart`

| Widget (element) | Type | Action | Key | Dart |
|---|---|---|---|---|
| Image source dialog root | `AppDialog` | wait | `common_imageSource_page` | `CommonWidgetKeys.imageSourceDialog` |
| "Take Photo" option | `AppButton` | tap | `common_imageSource_cameraTile` | `CommonWidgetKeys.imageSourceCameraButton` |
| "Choose from Gallery" option | `AppButton` | tap | `common_imageSource_galleryTile` | `CommonWidgetKeys.imageSourceGalleryButton` |

### Update available

`lib/core/widgets/dialogs/update_available_dialog.dart`

| Widget (element) | Type | Action | Key | Dart |
|---|---|---|---|---|
| Update available dialog root | `AppDialog` | wait | `common_updateAvailable_page` | `CommonWidgetKeys.updateAvailableDialog` |
| "Update Now" button | `AppButton` | tap | `common_updateAvailable_updateNowButton` | `CommonWidgetKeys.updateAvailableUpdateNowButton` |
| "Update Later" link | `PressableContainer` | tap | `common_updateAvailable_updateLaterButton` | `CommonWidgetKeys.updateAvailableUpdateLaterButton` |

### Rating bar

`lib/core/widgets/rating/app_rating_bar.dart`

| Widget (element) | Type | Action | Key | Dart |
|---|---|---|---|---|
| Star by its number (1–5) | `PressableContainer` | tap | `common_ratingBar_starButton_<star>` | `CommonWidgetKeys.ratingStar(int star)` |

### Web page

`lib/core/widgets/web_view/app_web_view_screen.dart`

| Widget (element) | Type | Action | Key | Dart |
|---|---|---|---|---|
| Web page root | `AppScaffold` | wait | `common_webPage_page` | `CommonWidgetKeys.webPagePage` |
| The page content | `WebViewWidget` | read | `common_webPage_webView` | `CommonWidgetKeys.webPageView` |
| Load error | `AppEmptyState` | read | `common_webPage_errorState` | `CommonWidgetKeys.webPageErrorState` |
| Retry after a load error | `AppButton` | tap | `common_webPage_retryButton` | `CommonWidgetKeys.webPageRetryButton` |

### Page not found

`lib/core/widgets/page_not_found_screen.dart`

| Widget (element) | Type | Action | Key | Dart |
|---|---|---|---|---|
| Page not found root (unknown route) | `AppScaffold` | wait | `common_pageNotFound_page` | `CommonWidgetKeys.pageNotFoundPage` |
| "Go Back" / "Back to Home" | `AppButton` | tap | `common_pageNotFound_backButton` | `CommonWidgetKeys.pageNotFoundBackButton` |

### Image viewer

`lib/core/widgets/image_viewer/image_viewer_screen.dart`

| Widget (element) | Type | Action | Key | Dart |
|---|---|---|---|---|
| Image viewer root | `Scaffold` | wait | `common_imageViewer_page` | `CommonWidgetKeys.imageViewerPage` |
| The zoomable image | `InteractiveViewer` | pinch | `common_imageViewer_image` | `CommonWidgetKeys.imageViewerImage` |
| Close (✕) button | `AppCircleButton.close` | tap | `common_imageViewer_closeButton` | `CommonWidgetKeys.imageViewerCloseButton` |

## Auth

### Welcome

`lib/features/auth/presentation/screens/welcome_screen.dart`

| Widget (element) | Type | Action | Key | Dart |
|---|---|---|---|---|
| Page root | `Scaffold` | wait | `auth_welcome_page` | `AuthWidgetKeys.welcomePage` |
| "Continue with email" | `AppButton` | tap | `auth_welcome_emailButton` | `AuthWidgetKeys.welcomeEmailButton` |
| "Continue with Apple" | `AppButton` | tap | `auth_welcome_appleButton` | `AuthWidgetKeys.welcomeAppleButton` |
| "Continue with Google" | `AppButton` | tap | `auth_welcome_googleButton` | `AuthWidgetKeys.welcomeGoogleButton` |
| "Sign Up" link | `AppTextLink` | tap | `auth_welcome_signUpLink` | `AuthWidgetKeys.welcomeSignUpLink` |

### Login

`lib/features/auth/presentation/screens/login_screen.dart`

| Widget (element) | Type | Action | Key | Dart |
|---|---|---|---|---|
| Page root | `Scaffold` | wait | `auth_login_page` | `AuthWidgetKeys.loginPage` |
| Email | `EmailField` | type | `auth_login_emailField` | `AuthWidgetKeys.loginEmailField` |
| Password | `PasswordField` | type | `auth_login_passwordField` | `AuthWidgetKeys.loginPasswordField` |
| "Forgot password?" | `AppTextLink` | tap | `auth_login_forgotPasswordLink` | `AuthWidgetKeys.loginForgotPasswordLink` |
| "Login" | `AppButton` | tap | `auth_login_loginButton` | `AuthWidgetKeys.loginButton` |
| "Apple" | `AppButton` | tap | `auth_login_appleButton` | `AuthWidgetKeys.loginAppleButton` |
| "Google" | `AppButton` | tap | `auth_login_googleButton` | `AuthWidgetKeys.loginGoogleButton` |
| "Sign Up" link | `AppTextLink` | tap | `auth_login_signUpLink` | `AuthWidgetKeys.loginSignUpLink` |
| "Terms of Service" | `AppTextLink` | tap | `auth_legal_termsLink` | `AuthWidgetKeys.termsLink` |
| "Privacy Policy" | `AppTextLink` | tap | `auth_legal_privacyLink` | `AuthWidgetKeys.privacyLink` |

### Sign up

`lib/features/auth/presentation/screens/sign_up_screen.dart`

| Widget (element) | Type | Action | Key | Dart |
|---|---|---|---|---|
| Page root | `Scaffold` | wait | `auth_signUp_page` | `AuthWidgetKeys.signUpPage` |
| Full name | `CustomFormField` | type | `auth_signUp_fullNameField` | `AuthWidgetKeys.signUpFullNameField` |
| Email | `EmailField` | type | `auth_signUp_emailField` | `AuthWidgetKeys.signUpEmailField` |
| Phone number | `PhoneField` | type | `auth_signUp_phoneField` | `AuthWidgetKeys.signUpPhoneField` |
| Password | `PasswordField` | type | `auth_signUp_passwordField` | `AuthWidgetKeys.signUpPasswordField` |
| Accept terms | `AppCheckbox` | tap | `auth_signUp_termsCheckbox` | `AuthWidgetKeys.signUpTermsCheckbox` |
| "Terms and Conditions" link in the checkbox label | `Text` | tap | `auth_signUp_termsLink` | `AuthWidgetKeys.signUpTermsLink` |
| "Privacy Policy" link in the checkbox label | `Text` | tap | `auth_signUp_privacyLink` | `AuthWidgetKeys.signUpPrivacyLink` |
| "Create Account" | `AppButton` | tap | `auth_signUp_createAccountButton` | `AuthWidgetKeys.signUpCreateAccountButton` |
| "Log in" link | `AppTextLink` | tap | `auth_signUp_loginLink` | `AuthWidgetKeys.signUpLoginLink` |

### Verify code (sign-up + reset)

`lib/features/auth/presentation/screens/verify_otp_screen.dart`

| Widget (element) | Type | Action | Key | Dart |
|---|---|---|---|---|
| Page root | `Scaffold` | wait | `auth_verifyOtp_page` | `AuthWidgetKeys.verifyOtpPage` |
| "Verify" | `AppButton` | tap | `auth_verifyOtp_verifyButton` | `AuthWidgetKeys.verifyOtpVerifyButton` |
| "Change email" / "Change phone number" | `AppTextLink` | tap | `auth_verifyOtp_changeLink` | `AuthWidgetKeys.verifyOtpChangeLink` |

### Forgot password

`lib/features/auth/presentation/screens/forgot_password_screen.dart`

| Widget (element) | Type | Action | Key | Dart |
|---|---|---|---|---|
| Page root | `Scaffold` | wait | `auth_forgotPassword_page` | `AuthWidgetKeys.forgotPasswordPage` |
| Phone number | `PhoneField` | type | `auth_forgotPassword_phoneField` | `AuthWidgetKeys.forgotPasswordPhoneField` |
| "Send Verification Code" | `AppButton` | tap | `auth_forgotPassword_sendButton` | `AuthWidgetKeys.forgotPasswordSendButton` |

### Reset password

`lib/features/auth/presentation/screens/reset_password_screen.dart`

| Widget (element) | Type | Action | Key | Dart |
|---|---|---|---|---|
| Page root | `Scaffold` | wait | `auth_resetPassword_page` | `AuthWidgetKeys.resetPasswordPage` |
| New password | `PasswordField` | type | `auth_resetPassword_passwordField` | `AuthWidgetKeys.resetPasswordField` |
| New password show / hide toggle | `PressableContainer` | tap | `auth_resetPassword_passwordToggle` | `AuthWidgetKeys.resetPasswordToggle` |
| Confirm password | `PasswordField.confirm` | type | `auth_resetPassword_confirmField` | `AuthWidgetKeys.resetPasswordConfirmField` |
| Confirm password show / hide toggle | `PressableContainer` | tap | `auth_resetPassword_confirmToggle` | `AuthWidgetKeys.resetPasswordConfirmToggle` |
| "Reset Password" | `AppButton` | tap | `auth_resetPassword_resetButton` | `AuthWidgetKeys.resetPasswordButton` |

### Social phone

`lib/features/auth/presentation/screens/social_phone_screen.dart`

| Widget (element) | Type | Action | Key | Dart |
|---|---|---|---|---|
| Page root | `Scaffold` | wait | `auth_socialPhone_page` | `AuthWidgetKeys.socialPhonePage` |
| Phone number | `PhoneField` | type | `auth_socialPhone_phoneField` | `AuthWidgetKeys.socialPhonePhoneField` |
| "Send Verification Code" | `AppButton` | tap | `auth_socialPhone_sendButton` | `AuthWidgetKeys.socialPhoneSendButton` |

## Booking

### Where to

`lib/features/booking/presentation/screens/booking_request_screen.dart`

| Widget (element) | Type | Action | Key | Dart |
|---|---|---|---|---|
| Page root | `Scaffold` | wait | `booking_whereTo_page` | `BookingWidgetKeys.page` |
| Map with the route and pins | `AppMap` | read | `booking_whereTo_map` | `BookingWidgetKeys.map` |
| "Pickup / Drop Off" ↔ "Option for Hourly" switch (options: `common_segmentedControl_option_<type>`) | `AppSegmentedControl` | tap | `booking_whereTo_typeControl` | `BookingWidgetKeys.typeControl` |
| Floating back button above the sheet | `AppCircleButton.back` | tap | `booking_whereTo_backButton` | `BookingWidgetKeys.backButton` |
| "Where to?" title | `Text` | read | `booking_whereTo_whereToText` | `BookingWidgetKeys.whereToText` |
| "Enter Pickup Location" field | `CustomFormField` | type | `booking_whereTo_pickupField` | `BookingWidgetKeys.pickupField` |
| "Enter Dropoff Location" field (Pickup / Drop Off) | `CustomFormField` | type | `booking_whereTo_dropOffField` | `BookingWidgetKeys.dropOffField` |
| "Select Hours" field (Hourly) | `AppSelectField` | tap | `booking_whereTo_hoursField` | `BookingWidgetKeys.hoursField` |
| Hours option in the "Select Hours" sheet (admin's min → max by gap, e.g. 2 or 2.5) | `AppOptionSheet row` | tap | `booking_whereTo_hoursOption_<hours>` | `BookingWidgetKeys.hoursOption(num hours)` |
| "Charged for all booked hours" warning (Hourly) | `AppInfoBanner` | read | `booking_whereTo_hourlyChargeBanner` | `BookingWidgetKeys.hourlyChargeBanner` |
| Pickup date and time field | `AppSelectField` | tap | `booking_whereTo_dateTimeField` | `BookingWidgetKeys.dateTimeField` |
| "Including Kids booster seat" | `AppCheckbox` | tap | `booking_whereTo_boosterSeatCheckbox` | `BookingWidgetKeys.boosterSeatCheckbox` |
| "Is it Airport Pickup Location" | `AppCheckbox` | tap | `booking_whereTo_airportPickupCheckbox` | `BookingWidgetKeys.airportPickupCheckbox` |
| Terminal number (airport pickup only) | `CustomFormField` | type | `booking_whereTo_airportTerminalField` | `BookingWidgetKeys.airportTerminalField` |
| Flight number (airport pickup only) | `CustomFormField` | type | `booking_whereTo_flightNumberField` | `BookingWidgetKeys.flightNumberField` |
| "Meet & Greet Service" (airport pickup only) | `AppCheckbox` | tap | `booking_whereTo_meetAndGreetCheckbox` | `BookingWidgetKeys.meetAndGreetCheckbox` |
| Continue (enabled once the form is complete) | `AppButton` | tap | `booking_whereTo_continueButton` | `BookingWidgetKeys.continueButton` |

### Choose Locations

`lib/features/booking/presentation/screens/choose_location_screen.dart`

| Widget (element) | Type | Action | Key | Dart |
|---|---|---|---|---|
| Page root | `Scaffold` | wait | `booking_chooseLocation_page` | `BookingWidgetKeys.chooseLocationPage` |
| "Current Location" pickup field | `CustomFormField` | type | `booking_chooseLocation_pickupField` | `BookingWidgetKeys.chooseLocationPickupField` |
| "Where are you going?" drop-off field | `CustomFormField` | type | `booking_chooseLocation_dropOffField` | `BookingWidgetKeys.chooseLocationDropOffField` |
| Pickup field map icon (open the pin picker) | `FieldIcon` | tap | `booking_chooseLocation_pickupMapIcon` | `BookingWidgetKeys.chooseLocationPickupMapIcon` |
| Drop-off field map icon (open the pin picker) | `FieldIcon` | tap | `booking_chooseLocation_dropOffMapIcon` | `BookingWidgetKeys.chooseLocationDropOffMapIcon` |
| Pickup field clear icon (empty the field) | `FieldIcon` | tap | `booking_chooseLocation_pickupClearIcon` | `BookingWidgetKeys.chooseLocationPickupClearIcon` |
| Drop-off field clear icon (empty the field) | `FieldIcon` | tap | `booking_chooseLocation_dropOffClearIcon` | `BookingWidgetKeys.chooseLocationDropOffClearIcon` |
| Search suggestion by place id | `AppTile` | tap | `booking_chooseLocation_placeSuggestionTile_<placeId>` | `BookingWidgetKeys.placeSuggestionTile(String placeId)` |
| "Recent Destinations" title | `Text` | read | `booking_chooseLocation_recentDestinationsText` | `BookingWidgetKeys.recentDestinationsText` |
| Recent destination by place id (long-press: remove) | `AppTile` | tap | `booking_chooseLocation_recentDestinationTile_<id>` | `BookingWidgetKeys.recentDestinationTile(String id)` |

### Choose on map

`lib/features/booking/presentation/screens/choose_on_map_screen.dart`

| Widget (element) | Type | Action | Key | Dart |
|---|---|---|---|---|
| Page root | `Scaffold` | wait | `booking_chooseOnMap_page` | `BookingWidgetKeys.chooseOnMapPage` |
| Map | `AppMap` | drag | `booking_chooseOnMap_map` | `BookingWidgetKeys.chooseOnMapMap` |
| Centre pin | `SizedBox` | read | `booking_chooseOnMap_pin` | `BookingWidgetKeys.chooseOnMapPin` |
| Back | `AppCircleButton` | tap | `booking_chooseOnMap_backButton` | `BookingWidgetKeys.chooseOnMapBackButton` |
| "Select your location" title | `Text` | read | `booking_chooseOnMap_titleText` | `BookingWidgetKeys.chooseOnMapTitleText` |
| "Change" (back to search) | `AppButton` | tap | `booking_chooseOnMap_changeButton` | `BookingWidgetKeys.chooseOnMapChangeButton` |
| Place name under the pin ("203") | `Text` | read | `booking_chooseOnMap_placeNameText` | `BookingWidgetKeys.chooseOnMapPlaceNameText` |
| Address under the pin | `Text` | read | `booking_chooseOnMap_addressText` | `BookingWidgetKeys.chooseOnMapAddressText` |
| "Select Pickup" / "Select Drop" | `AppButton` | tap | `booking_chooseOnMap_confirmButton` | `BookingWidgetKeys.chooseOnMapConfirmButton` |

### Choose vehicle

`lib/features/booking/presentation/screens/choose_vehicle_screen.dart`

| Widget (element) | Type | Action | Key | Dart |
|---|---|---|---|---|
| Page root | `Scaffold` | wait | `booking_chooseVehicle_page` | `BookingWidgetKeys.chooseVehiclePage` |
| "Home → TechHub | `3.4km" route summary` | Container | read | added 2026-12-02 | `booking_chooseVehicle_routeSummary` | `BookingWidgetKeys.chooseVehicleRouteSummary` |
| Vehicle card by vehicle id (tap selects) | `PressableContainer` | tap | `booking_chooseVehicle_vehicleCard_<id>` | `BookingWidgetKeys.vehicleCard(String id)` |
| ⓘ on a vehicle card by vehicle id (opens the info dialog) | `PressableContainer` | tap | `booking_chooseVehicle_vehicleInfoButton_<id>` | `BookingWidgetKeys.vehicleInfoButton(String id)` |
| "No rides available" (no vehicle for the trip, or loading failed) | `AppEmptyState` | read | `booking_chooseVehicle_emptyState` | `BookingWidgetKeys.chooseVehicleEmptyState` |
| Retry under the empty state | `AppButton` | tap | `booking_chooseVehicle_retryButton` | `BookingWidgetKeys.chooseVehicleRetryButton` |
| "Continue" (opens Ride Summary; was "Book Now", same key) | `AppButton` | tap | `booking_chooseVehicle_bookNowButton` | `BookingWidgetKeys.chooseVehicleBookNowButton` |

### Vehicle info dialog

`lib/features/booking/presentation/widgets/vehicle_info_dialog.dart`

| Widget (element) | Type | Action | Key | Dart |
|---|---|---|---|---|
| Dialog root | `VehicleInfoDialog` | wait | `booking_vehicleInfo_dialog` | `BookingWidgetKeys.vehicleInfoDialog` |
| Close ✕ | `AppCircleButton` | tap | `booking_vehicleInfo_closeButton` | `BookingWidgetKeys.vehicleInfoCloseButton` |
| Vehicle name ("Sedan") | `WordFitText` | read | `booking_vehicleInfo_nameText` | `BookingWidgetKeys.vehicleInfoNameText` |
| Tagline ("(Most Popular)") | `Text` | read | `booking_vehicleInfo_taglineText` | `BookingWidgetKeys.vehicleInfoTaglineText` |
| Subtitle ("(Mercedes S class or similar)") | `Text` | read | `booking_vehicleInfo_subtitleText` | `BookingWidgetKeys.vehicleInfoSubtitleText` |
| "Max 3" passengers | `Text` | read | `booking_vehicleInfo_passengersText` | `BookingWidgetKeys.vehicleInfoPassengersText` |
| "Max 2" luggage | `Text` | read | `booking_vehicleInfo_luggageText` | `BookingWidgetKeys.vehicleInfoLuggageText` |
| Perks list (tick bullets) | `Column` | read | `booking_vehicleInfo_perksList` | `BookingWidgetKeys.vehicleInfoPerksList` |

### Pickup date

`lib/features/booking/presentation/screens/pickup_date_time_screen.dart`

| Widget (element) | Type | Action | Key | Dart |
|---|---|---|---|---|
| Page root | `Scaffold` | wait | `booking_pickupDateTime_page` | `BookingWidgetKeys.pickupDateTimePage` |
| Calendar | `AppCalendar` | tap | `booking_pickupDateTime_calendar` | `BookingWidgetKeys.pickupDateTimeCalendar` |
| Pickup time field (opens the clock dial) | `AppSelectField` | tap | `booking_pickupDateTime_timeField` | `BookingWidgetKeys.pickupDateTimeTimeField` |
| "Pickup: July 20 at 11:00 AM" | `Text` | read | `booking_pickupDateTime_eventText` | `BookingWidgetKeys.pickupDateTimeEventText` |
| "Schedule" | `AppButton` | tap | `booking_pickupDateTime_scheduleButton` | `BookingWidgetKeys.pickupDateTimeScheduleButton` |
| Too-soon "Alert" dialog | `AppDialog` | wait | `booking_pickupDateTime_tooSoonDialog` | `BookingWidgetKeys.pickupDateTimeTooSoonDialog` |

### Ride Summary

`lib/features/booking/presentation/screens/ride_summary_screen.dart`

| Widget (element) | Type | Action | Key | Dart |
|---|---|---|---|---|
| Page root | `Scaffold` | wait | `booking_rideSummary_page` | `BookingWidgetKeys.rideSummaryPage` |
| Car, vehicle name and fare below it | `TripVehicleRow` | read | `booking_rideSummary_vehicleRow` | `BookingWidgetKeys.rideSummaryVehicleRow` |
| Pickup date and time | `Text` | read | `booking_rideSummary_dateTimeText` | `BookingWidgetKeys.rideSummaryDateTimeText` |
| Pickup / drop-off with the time above | `RouteCard` | read | `booking_rideSummary_routeBox` | `BookingWidgetKeys.rideSummaryRouteBox` |
| Customer name (prefilled with the rider's name) | `CustomFormField` | type | `booking_rideSummary_nameField` | `BookingWidgetKeys.rideSummaryNameField` |
| Edit icon on the customer name (unlocks and focuses the field) | `FieldIcon` | tap | `booking_rideSummary_nameEditLink` | `BookingWidgetKeys.rideSummaryNameEditLink` |
| Edit icon on the pickup time (opens Pickup date) | `PressableContainer` | tap | `booking_rideSummary_dateTimeEditIcon` | `BookingWidgetKeys.rideSummaryDateTimeEditIcon` |
| Booked hours, with included miles (Hourly) | `Text` | read | `booking_rideSummary_hoursText` | `BookingWidgetKeys.rideSummaryHoursText` |
| Edit icon on the booked hours (opens Select Hours; Hourly) | `PressableContainer` | tap | `booking_rideSummary_hoursEditIcon` | `BookingWidgetKeys.rideSummaryHoursEditIcon` |
| Edit icon on Airport Details (opens the airport details sheet) | `PressableContainer` | tap | `booking_rideSummary_airportEditIcon` | `BookingWidgetKeys.rideSummaryAirportEditIcon` |
| Edit icon on the pickup stop (opens Choose Location) | `PressableContainer` | tap | `booking_rideSummary_pickupEditIcon` | `BookingWidgetKeys.rideSummaryPickupEditIcon` |
| Edit icon on the drop-off stop (opens Choose Location) | `PressableContainer` | tap | `booking_rideSummary_dropOffEditIcon` | `BookingWidgetKeys.rideSummaryDropOffEditIcon` |
| Notes for the driver | `CustomFormField` | type | `booking_rideSummary_notesField` | `BookingWidgetKeys.rideSummaryNotesField` |
| Airport terminal line (airport pickup) | `AppDetailRow` | read | `booking_rideSummary_terminalRow` | `BookingWidgetKeys.rideSummaryTerminalRow` |
| Flight number line (airport pickup) | `AppDetailRow` | read | `booking_rideSummary_flightNumberRow` | `BookingWidgetKeys.rideSummaryFlightNumberRow` |
| "Meet & Greet Service" tick (airport pickup; changes re-estimate the fare) | `AppCheckbox` | tap | `booking_rideSummary_meetAndGreetRow` | `BookingWidgetKeys.rideSummaryMeetAndGreetRow` |
| "Kids Booster Seat" tick (changes re-estimate the fare) | `AppCheckbox` | tap | `booking_rideSummary_boosterSeatRow` | `BookingWidgetKeys.rideSummaryBoosterSeatRow` |
| Airport details card (terminal, flight) | `AppSectionCard` | read | `booking_rideSummary_airportCard` | `BookingWidgetKeys.rideSummaryAirportCard` |
| Fare breakdown line, by its charge key | `AppDetailRow` | read | `booking_rideSummary_fareRow_<fareType>` | `BookingWidgetKeys.rideSummaryFareRow(String fareType)` |
| Subtotal (only when there are discounts) | `AppDetailRow` | read | `booking_rideSummary_fareSubtotalRow` | `BookingWidgetKeys.rideSummaryFareSubtotalRow` |
| Fare total | `AppDetailRow` | read | `booking_rideSummary_fareTotalRow` | `BookingWidgetKeys.rideSummaryFareTotalRow` |
| "Add card" (opens Add Card) | `AppTextLink` | tap | `booking_rideSummary_addCardLink` | `BookingWidgetKeys.rideSummaryAddCardLink` |
| Saved card row (tap selects it; radio on the end) | `AppTile` | tap | `booking_rideSummary_cardTile_<cardId>` | `BookingWidgetKeys.rideSummaryCardTile(String cardId)` |
| No Saved Cards empty state (payment slot) | `AppEmptyState` | read | `booking_rideSummary_noCardsState` | `BookingWidgetKeys.rideSummaryNoCardsState` |
| "Add your card" (opens Add Card) / "Retry" (failed load) | `AppButton` | tap | `booking_rideSummary_noCardsButton` | `BookingWidgetKeys.rideSummaryNoCardsButton` |
| Continue (creates the booking) | `AppButton` | tap | `booking_rideSummary_continueButton` | `BookingWidgetKeys.rideSummaryContinueButton` |

### Airport details sheet

`lib/features/booking/presentation/widgets/airport_details_sheet.dart`

| Widget (element) | Type | Action | Key | Dart |
|---|---|---|---|---|
| Sheet root | `AirportDetailsSheet` | read | `booking_airportSheet_sheet` | `BookingWidgetKeys.airportSheet` |
| Terminal number field | `CustomFormField` | type | `booking_airportSheet_terminalField` | `BookingWidgetKeys.airportSheetTerminalField` |
| Flight number field | `CustomFormField` | type | `booking_airportSheet_flightNumberField` | `BookingWidgetKeys.airportSheetFlightNumberField` |
| "Save Changes" | `AppButton` | tap | `booking_airportSheet_saveButton` | `BookingWidgetKeys.airportSheetSaveButton` |

### Booking confirmation

`lib/features/booking/presentation/screens/booking_confirmation_screen.dart`

| Widget (element) | Type | Action | Key | Dart |
|---|---|---|---|---|
| Page root | `Scaffold` | wait | `booking_confirmation_page` | `BookingWidgetKeys.confirmationPage` |
| "Your SUV Ride is booked." | `Text` | read | `booking_confirmation_titleText` | `BookingWidgetKeys.confirmationTitleText` |
| Pickup → drop-off | `RouteCard` | read | `booking_confirmation_route` | `BookingWidgetKeys.confirmationRoute` |
| "Tue, 13 Oct · 9:00 AM" pickup time | `Text` | read | `booking_confirmation_dateTimeText` | `BookingWidgetKeys.confirmationDateTimeText` |
| "Driver pending" status | `AppStatusLabel` | read | `booking_confirmation_status` | `BookingWidgetKeys.confirmationStatus` |
| "$120.00" booked fare | `Text` | read | `booking_confirmation_amountText` | `BookingWidgetKeys.confirmationAmountText` |
| "Back to Home" | `AppButton` | tap | `booking_confirmation_homeButton` | `BookingWidgetKeys.confirmationHomeButton` |
| "Cancel" | `AppTextLink` | tap | `booking_confirmation_cancelButton` | `BookingWidgetKeys.confirmationCancelButton` |

## Chat

### Chat

`lib/features/chat/presentation/screens/chat_screen.dart`

| Widget (element) | Type | Action | Key | Dart |
|---|---|---|---|---|
| Page root | `Scaffold` | wait | `chat_chat_page` | `ChatWidgetKeys.page` |
| App bar: other person's name and subtitle | `AppAppBar` | read | `chat_chat_appBar` | `ChatWidgetKeys.appBar` |
| Message list | `ListView` | scroll | `chat_chat_messageList` | `ChatWidgetKeys.messageList` |
| No conversations yet | `AppEmptyState` | read | `chat_chat_emptyState` | `ChatWidgetKeys.emptyState` |
| Message bubble by message id | `ChatBubble` | read | `chat_chat_messageBubble_<id>` | `ChatWidgetKeys.messageBubble(String id)` |
| Photo in an image message by message id; opens the viewer | `UniversalImage` | tap | `chat_chat_imageMessage_<id>` | `ChatWidgetKeys.imageMessage(String id)` |
| Retry a failed message by message id | `PressableContainer` | tap | `chat_chat_retryLink_<id>` | `ChatWidgetKeys.retryLink(String id)` |
| Message input | `CustomFormField` | type | `chat_chat_messageField` | `ChatWidgetKeys.messageField` |
| Send a photo (camera or gallery) | `PressableContainer` | tap | `chat_chat_attachButton` | `ChatWidgetKeys.attachButton` |
| Send message | `PressableContainer` | tap | `chat_chat_sendButton` | `ChatWidgetKeys.sendButton` |

### Messages

`lib/features/chat/presentation/screens/conversations_screen.dart`

| Widget (element) | Type | Action | Key | Dart |
|---|---|---|---|---|
| Page root | `Scaffold` | wait | `chat_conversations_page` | `ChatWidgetKeys.conversationsPage` |
| Search by name | `CustomFormField` | type | `chat_conversations_searchField` | `ChatWidgetKeys.conversationsSearchField` |
| Conversation list | `CustomScrollView` | scroll | `chat_conversations_list` | `ChatWidgetKeys.conversationsList` |
| No conversations | `AppEmptyState` | read | `chat_conversations_emptyState` | `ChatWidgetKeys.conversationsEmptyState` |
| Conversation row by conversation id | `ConversationTile` | tap, long-press | `chat_conversations_tile_<id>` | `ChatWidgetKeys.conversationTile(String id)` |
| Other person's name by conversation id | `Text` | read | `chat_conversations_nameText_<id>` | `ChatWidgetKeys.conversationNameText(String id)` |
| Unread count by conversation id | `ChatUnreadBadge` | read | `chat_conversations_unreadBadge_<id>` | `ChatWidgetKeys.conversationUnreadBadge(String id)` |
| Delete chat confirmation | `AppDialog` | wait | `chat_conversations_deleteDialog` | `ChatWidgetKeys.deleteDialog` |
| Confirm delete | `AppButton` | tap | `chat_conversations_deleteConfirmButton` | `ChatWidgetKeys.deleteConfirmButton` |

## Dashboard

### Dashboard shell

`lib/features/dashboard/presentation/screens/dashboard_shell.dart`

| Widget (element) | Type | Action | Key | Dart |
|---|---|---|---|---|
| Page root | `Scaffold` | wait | `dashboard_shell_page` | `DashboardWidgetKeys.page` |

### On-trip card

`lib/features/dashboard/presentation/widgets/on_trip_cards.dart`

| Widget (element) | Type | Action | Key | Dart |
|---|---|---|---|---|
| Floating ride card by trip id, opens Active Ride | `PressableContainer` | tap | `dashboard_onTrip_tripCard_<id>` | `DashboardWidgetKeys.onTripCard(String id)` |
| Booking type by trip id ("Pickup / Drop Off", "Hourly · 3 hours") | `AppToneBadge` | read | `dashboard_onTrip_bookingType_<id>` | `DashboardWidgetKeys.onTripBookingType(String id)` |
| Addresses by trip id (pickup only on hourly rides) | `RouteStops` | read | `dashboard_onTrip_route_<id>` | `DashboardWidgetKeys.onTripRoute(String id)` |
| Swipeable cards when several rides are under way | `PageView` | scroll | `dashboard_onTrip_carousel` | `DashboardWidgetKeys.onTripCarousel` |

## Home

### Home

`lib/features/home/presentation/screens/home_screen.dart`

| Widget (element) | Type | Action | Key | Dart |
|---|---|---|---|---|
| Page root | `Scaffold` | wait | `home_home_page` | `HomeWidgetKeys.page` |
| "Good Morning, Alex" greeting | `TypewriterText` | read | `home_home_greetingText` | `HomeWidgetKeys.greetingText` |
| Map | `HomeMap` | read | `home_home_map` | `HomeWidgetKeys.map` |
| "Where to?" title | `Text` | read | `home_home_whereToText` | `HomeWidgetKeys.whereToText` |
| "Enter DropOff Location" field (read-only, rotating hints) | `AnimatedHintField` | tap | `home_home_dropOffField` | `HomeWidgetKeys.dropOffField` |
| Saved place by place id | `AppTile` | tap | `home_home_savedPlaceTile_<id>` | `HomeWidgetKeys.savedPlaceTile(String id)` |
| "Recent Destinations" title | `Text` | read | `home_home_recentDestinationsText` | `HomeWidgetKeys.recentDestinationsText` |
| Recent destination by place id (long-press: remove) | `AppTile` | tap | `home_home_recentDestinationTile_<id>` | `HomeWidgetKeys.recentDestinationTile(String id)` |

## Profile

### Profile

`lib/features/profile/presentation/screens/profile_screen.dart`

| Widget (element) | Type | Action | Key | Dart |
|---|---|---|---|---|
| Page root | `Scaffold` | wait | `profile_profile_page` | `ProfileWidgetKeys.page` |
| Scrollable content, pull down to refresh the profile | `SingleChildScrollView` | swipe | `profile_profile_scrollView` | `ProfileWidgetKeys.scrollView` |
| Profile photo | `AppAvatar` | read | `profile_profile_avatarImage` | `ProfileWidgetKeys.avatarImage` |
| User's full name | `Text` | read | `profile_profile_nameText` | `ProfileWidgetKeys.nameText` |
| User's email | `Text` | read | `profile_profile_emailText` | `ProfileWidgetKeys.emailText` |
| "Messages" row | `ProfileMenuTile` | tap | `profile_profile_messagesTile` | `ProfileWidgetKeys.messagesTile` |
| Unread chats count on "Messages" | `ChatUnreadBadge` | read | `profile_profile_messagesUnreadBadge` | `ProfileWidgetKeys.messagesUnreadBadge` |
| "Personal Details" row | `ProfileMenuTile` | tap | `profile_profile_personalDetailsTile` | `ProfileWidgetKeys.personalDetailsTile` |
| "Change Password" row | `ProfileMenuTile` | tap | `profile_profile_changePasswordTile` | `ProfileWidgetKeys.changePasswordTile` |
| "Payment" row | `ProfileMenuTile` | tap | `profile_profile_paymentTile` | `ProfileWidgetKeys.paymentTile` |
| "Disclaimer" row | `ProfileMenuTile` | tap | `profile_profile_disclaimerTile` | `ProfileWidgetKeys.disclaimerTile` |
| "Terms and Conditions" row | `ProfileMenuTile` | tap | `profile_profile_termsTile` | `ProfileWidgetKeys.termsTile` |
| "Privacy Policy" row | `ProfileMenuTile` | tap | `profile_profile_privacyPolicyTile` | `ProfileWidgetKeys.privacyPolicyTile` |
| "Refund Policy" row | `ProfileMenuTile` | tap | `profile_profile_refundPolicyTile` | `ProfileWidgetKeys.refundPolicyTile` |
| "Copyright" row | `ProfileMenuTile` | tap | `profile_profile_copyrightTile` | `ProfileWidgetKeys.copyrightTile` |
| "Help" row | `ProfileMenuTile` | tap | `profile_profile_helpTile` | `ProfileWidgetKeys.helpTile` |
| "Delete Account" row | `ProfileMenuTile` | tap | `profile_profile_deleteAccountTile` | `ProfileWidgetKeys.deleteAccountTile` |
| "Logout" row | `ProfileMenuTile` | tap | `profile_profile_logoutButton` | `ProfileWidgetKeys.logoutButton` |

### Personal Details

`lib/features/profile/presentation/screens/personal_details_screen.dart`

| Widget (element) | Type | Action | Key | Dart |
|---|---|---|---|---|
| Page root (view mode) | `Scaffold` | wait | `profile_personalDetails_page` | `ProfileWidgetKeys.personalDetailsPage` |
| "Edit" action (view mode) | `AppTextLink` | tap | `profile_personalDetails_editButton` | `ProfileWidgetKeys.personalDetailsEditButton` |
| Profile photo with the edit-photo badge (both modes) | `AppAvatar` | read | `profile_personalDetails_avatarImage` | `ProfileWidgetKeys.personalDetailsAvatarImage` |
| Full name (both modes; editable in Edit Profile) | `CustomFormField` | type | `profile_personalDetails_nameField` | `ProfileWidgetKeys.personalDetailsNameField` |
| Email (both modes; editable in Edit Profile) | `EmailField` | type | `profile_personalDetails_emailField` | `ProfileWidgetKeys.personalDetailsEmailField` |
| Phone number (both modes; editable in Edit Profile) | `PhoneField` | type | `profile_personalDetails_phoneField` | `ProfileWidgetKeys.personalDetailsPhoneField` |
| Page root (Edit Profile mode) | `Scaffold` | wait | `profile_editProfile_page` | `ProfileWidgetKeys.editProfilePage` |
| "Save Changes" (Edit Profile mode) | `AppButton` | tap | `profile_editProfile_saveButton` | `ProfileWidgetKeys.editProfileSaveButton` |
| "Change" link in the email field (Edit Profile mode) | `AppTextLink` | tap | `profile_editProfile_emailChangeButton` | `ProfileWidgetKeys.editProfileEmailChangeButton` |
| "Change" link in the phone field (Edit Profile mode) | `AppTextLink` | tap | `profile_editProfile_phoneChangeButton` | `ProfileWidgetKeys.editProfilePhoneChangeButton` |

### Change Contact Dialog

`lib/features/profile/presentation/widgets/change_contact_dialog.dart`

| Widget (element) | Type | Action | Key | Dart |
|---|---|---|---|---|
| Dialog root (change email / phone) | `AppDialogFrame` | wait | `profile_changeContact_dialog` | `ProfileWidgetKeys.changeContactDialog` |
| Close (✕) button | `AppCircleButton.close` | tap | `profile_changeContact_closeButton` | `ProfileWidgetKeys.changeContactCloseButton` |
| New email | `EmailField` | type | `profile_changeContact_emailField` | `ProfileWidgetKeys.changeContactEmailField` |
| New phone number | `PhoneField` | type | `profile_changeContact_phoneField` | `ProfileWidgetKeys.changeContactPhoneField` |
| "Send Code" (email / phone) | `AppButton` | tap | `profile_changeContact_sendCodeButton` | `ProfileWidgetKeys.changeContactSendCodeButton` |
| Code sent to the new email / number | `OtpField` | type | `profile_changeContact_otpField` | `ProfileWidgetKeys.changeContactOtpField` |
| "Verify" (saves the new email / number) | `AppButton` | tap | `profile_changeContact_verifyButton` | `ProfileWidgetKeys.changeContactVerifyButton` |
| "Edit email" / "Edit number" (back to the value step) | `AppTextLink` | tap | `profile_changeContact_editNumberLink` | `ProfileWidgetKeys.changeContactEditNumberLink` |

### Change Password

`lib/features/profile/presentation/screens/change_password_screen.dart`

| Widget (element) | Type | Action | Key | Dart |
|---|---|---|---|---|
| Page root | `Scaffold` | wait | `profile_changePassword_page` | `ProfileWidgetKeys.changePasswordPage` |
| Current password | `PasswordField` | type | `profile_changePassword_currentField` | `ProfileWidgetKeys.changePasswordCurrentField` |
| Current password show / hide toggle | `PressableContainer` | tap | `profile_changePassword_currentToggle` | `ProfileWidgetKeys.changePasswordCurrentToggle` |
| New password | `PasswordField` | type | `profile_changePassword_newField` | `ProfileWidgetKeys.changePasswordNewField` |
| New password show / hide toggle | `PressableContainer` | tap | `profile_changePassword_newToggle` | `ProfileWidgetKeys.changePasswordNewToggle` |
| Confirm new password | `PasswordField` | type | `profile_changePassword_confirmField` | `ProfileWidgetKeys.changePasswordConfirmField` |
| Confirm new password show / hide toggle | `PressableContainer` | tap | `profile_changePassword_confirmToggle` | `ProfileWidgetKeys.changePasswordConfirmToggle` |
| "Save Changes" | `AppButton` | tap | `profile_changePassword_saveButton` | `ProfileWidgetKeys.changePasswordSaveButton` |

### Payment

`lib/features/profile/presentation/screens/payment_screen.dart`

| Widget (element) | Type | Action | Key | Dart |
|---|---|---|---|---|
| Page root | `Scaffold` | wait | `profile_payment_page` | `ProfileWidgetKeys.paymentPage` |
| "+" add card | `AppCircleButton` | tap | `profile_payment_addButton` | `ProfileWidgetKeys.paymentAddButton` |
| "No saved cards" | `AppEmptyState` | read | `profile_payment_emptyState` | `ProfileWidgetKeys.paymentEmptyState` |
| "Add your card" (empty state) | `AppButton` | tap | `profile_payment_emptyAddButton` | `ProfileWidgetKeys.paymentEmptyAddButton` |
| Saved card row by card id | `AppTile` | read | `profile_payment_cardTile_<id>` | `ProfileWidgetKeys.paymentCardTile(String id)` |
| "Remove card" in a card's actions dialog by card id | `AppButton` | tap | `profile_payment_cardDeleteButton_<id>` | `ProfileWidgetKeys.paymentCardDeleteButton(String id)` |
| ⋮ on a saved card row (opens the card's actions dialog) by card id | `PressableContainer` | tap | `profile_payment_cardMoreButton_<id>` | `ProfileWidgetKeys.paymentCardMoreButton(String id)` |
| "Set as default" in a card's actions dialog by card id | `AppButton` | tap | `profile_payment_cardSetDefaultItem_<id>` | `ProfileWidgetKeys.paymentCardSetDefaultItem(String id)` |
| "Default" badge on the default card row by card id | `AppToneBadge` | read | `profile_payment_cardDefaultChip_<id>` | `ProfileWidgetKeys.paymentCardDefaultChip(String id)` |

### Card Details (add / view / edit)

`lib/features/profile/presentation/screens/card_details_screen.dart`

| Widget (element) | Type | Action | Key | Dart |
|---|---|---|---|---|
| Page root, add mode | `Scaffold` | wait | `profile_addCard_page` | `ProfileWidgetKeys.addCardPage` |
| Page root, read-only mode | `Scaffold` | wait | `profile_cardDetails_page` | `ProfileWidgetKeys.cardDetailsPage` |
| Page root, edit mode | `Scaffold` | wait | `profile_editCard_page` | `ProfileWidgetKeys.editCardPage` |
| "Edit" action (read-only mode) | `AppTextLink` | tap | `profile_cardDetails_editButton` | `ProfileWidgetKeys.cardDetailsEditButton` |
| Card number | `CustomFormField` | type | `profile_cardDetails_numberField` | `ProfileWidgetKeys.cardDetailsNumberField` |
| Card holder name | `CustomFormField` | type | `profile_cardDetails_holderNameField` | `ProfileWidgetKeys.cardDetailsHolderNameField` |
| Expiry date (MM-YYYY) | `CustomFormField` | type | `profile_cardDetails_expiryField` | `ProfileWidgetKeys.cardDetailsExpiryField` |
| CVV | `CustomFormField` | type | `profile_cardDetails_cvvField` | `ProfileWidgetKeys.cardDetailsCvvField` |
| "Add Account" (add mode) | `AppButton` | tap | `profile_addCard_submitButton` | `ProfileWidgetKeys.addCardSubmitButton` |
| "Save Changes" (edit mode) | `AppButton` | tap | `profile_editCard_saveButton` | `ProfileWidgetKeys.editCardSaveButton` |

## Rating

### Rate Driver

`lib/features/rating/presentation/screens/rate_driver_screen.dart`

| Widget (element) | Type | Action | Key | Dart |
|---|---|---|---|---|
| Page root | `Scaffold` | wait | `rating_rateDriver_page` | `RatingWidgetKeys.page` |
| App bar: "Rate your driver" | `AppAppBar` | read | `rating_rateDriver_appBar` | `RatingWidgetKeys.appBar` |
| "Skip" | `AppTextLink` | tap | `rating_rateDriver_skipLink` | `RatingWidgetKeys.skipLink` |
| "Your ride is complete!" | `Text` | read | `rating_rateDriver_titleText` | `RatingWidgetKeys.titleText` |
| "Booked on: …" | `Text` | read | `rating_rateDriver_bookedOnText` | `RatingWidgetKeys.bookedOnText` |
| Stars | `AppRatingBar` | tap | `rating_rateDriver_ratingBar` | `RatingWidgetKeys.ratingBar` |
| Driver photo, name and rating | `AppPersonHeader` | read | `rating_rateDriver_driverHeader` | `RatingWidgetKeys.driverHeader` |
| Feedback question by question id | `AppChip` | tap | `rating_rateDriver_questionChip_<questionId>` | `RatingWidgetKeys.questionChip(String questionId)` |
| Tip chip by option name (five, ten, fifteen, other) | `AppChip` | tap | `rating_rateDriver_tipChip_<option>` | `RatingWidgetKeys.tipChip(String option)` |
| Custom tip amount (after "Other") | `CustomFormField` | type | `rating_rateDriver_tipAmountField` | `RatingWidgetKeys.tipAmountField` |
| Feedback and suggestion | `CustomFormField` | type | `rating_rateDriver_remarksField` | `RatingWidgetKeys.remarksField` |
| "Submit" | `AppButton` | tap | `rating_rateDriver_submitButton` | `RatingWidgetKeys.submitButton` |

### Retry Tip

`lib/features/rating/presentation/widgets/retry_tip_sheet.dart`

| Widget (element) | Type | Action | Key | Dart |
|---|---|---|---|---|
| Sheet root | `RetryTipSheet` | wait | `rating_retryTip_sheet` | `RatingWidgetKeys.retryTipSheet` |
| Tip amount (starts on the failed tip) | `CustomFormField` | type | `rating_retryTip_amountField` | `RatingWidgetKeys.retryTipAmountField` |
| "Add card" | `AppTextLink` | tap | `rating_retryTip_addCardLink` | `RatingWidgetKeys.retryTipAddCardLink` |
| Saved card by card id | `AppTile` | tap | `rating_retryTip_cardTile_<cardId>` | `RatingWidgetKeys.retryTipCardTile(String cardId)` |
| "The card used for this ride will be charged" (no saved cards) | `Text` | read | `rating_retryTip_rideCardText` | `RatingWidgetKeys.retryTipRideCardText` |
| "Pay Tip" | `AppButton` | tap | `rating_retryTip_payButton` | `RatingWidgetKeys.retryTipPayButton` |

## Splash

### Splash

`lib/features/splash/presentation/screens/splash_screen.dart`

| Widget (element) | Type | Action | Key | Dart |
|---|---|---|---|---|
| Page root | `Scaffold` | wait | `splash_splash_page` | `SplashWidgetKeys.page` |
| Logo, read by screen readers as the app name | `Semantics` | read | `splash_splash_appNameText` | `SplashWidgetKeys.appNameText` |

## Trip History

### Trip History

`lib/features/trip_history/presentation/screens/trip_history_screen.dart`

| Widget (element) | Type | Action | Key | Dart |
|---|---|---|---|---|
| Page root | `Scaffold` | wait | `tripHistory_tripHistory_page` | `TripHistoryWidgetKeys.page` |
| Upcoming / Past switch | `AppSegmentedControl` | tap | `tripHistory_tripHistory_tabsSegmented` | `TripHistoryWidgetKeys.tabsSegmented` |
| "No upcoming rides" | `AppEmptyState` | read | `tripHistory_tripHistory_upcomingEmptyState` | `TripHistoryWidgetKeys.upcomingEmptyState` |
| "No past rides" | `AppEmptyState` | read | `tripHistory_tripHistory_pastEmptyState` | `TripHistoryWidgetKeys.pastEmptyState` |
| Upcoming trips list | `ListView` | scroll | `tripHistory_tripHistory_upcomingList` | `TripHistoryWidgetKeys.upcomingList` |
| Past trips list | `ListView` | scroll | `tripHistory_tripHistory_pastList` | `TripHistoryWidgetKeys.pastList` |
| Trip card by trip id | `TripCard` | tap | `tripHistory_tripHistory_tripCard_<id>` | `TripHistoryWidgetKeys.tripCard(String id)` |
| "View trip details ›" on a card by trip id | `AppTextLink` | tap | `tripHistory_tripHistory_viewDetailsLink_<id>` | `TripHistoryWidgetKeys.viewDetailsLink(String id)` |
| "Overdue" chip on a card by trip id | `AppToneBadge` | read | `tripHistory_tripHistory_overdueBadge_<id>` | `TripHistoryWidgetKeys.overdueBadge(String id)` |

### Trip Details

`lib/features/trip_history/presentation/screens/trip_details_screen.dart`

| Widget (element) | Type | Action | Key | Dart |
|---|---|---|---|---|
| Page root | `Scaffold` | wait | `tripHistory_tripDetails_page` | `TripHistoryWidgetKeys.detailsPage` |
| ⋮ menu button | `AppMoreMenu` | tap | `tripHistory_tripDetails_moreButton` | `TripHistoryWidgetKeys.detailsMoreButton` |
| "View Receipt" menu row (completed trips) | `MenuItemButton` | tap | `tripHistory_tripDetails_viewReceiptMenuItem` | `TripHistoryWidgetKeys.detailsViewReceiptMenuItem` |
| "Get help with this ride" menu row | `MenuItemButton` | tap | `tripHistory_tripDetails_getHelpMenuItem` | `TripHistoryWidgetKeys.detailsGetHelpMenuItem` |
| Route map | `TripRouteMap` | read | `tripHistory_tripDetails_map` | `TripHistoryWidgetKeys.detailsMap` |
| "Tue, 13 Oct · 9:00 AM" | `Text` | read | `tripHistory_tripDetails_dateTimeText` | `TripHistoryWidgetKeys.detailsDateTimeText` |
| Trip status ("Driver assigned") | `TripStatusLabel` | read | `tripHistory_tripDetails_statusLabel` | `TripHistoryWidgetKeys.detailsStatusLabel` |
| "Overdue" chip | `AppToneBadge` | read | `tripHistory_tripDetails_overdueBadge` | `TripHistoryWidgetKeys.detailsOverdueBadge` |
| Vehicle type, time, distance and fare | `TripVehicleRow` | read | `tripHistory_tripDetails_vehicleRow` | `TripHistoryWidgetKeys.detailsVehicleRow` |
| Pickup / drop-off | `TripRouteBox` | read | `tripHistory_tripDetails_routeBox` | `TripHistoryWidgetKeys.detailsRouteBox` |
| Booking code line | `Text.rich` | read | `tripHistory_tripDetails_bookingIdRow` | `TripHistoryWidgetKeys.detailsBookingIdRow` |
| Airport terminal line (airport pickup) | `AppDetailRow` | read | `tripHistory_tripDetails_terminalRow` | `TripHistoryWidgetKeys.detailsTerminalRow` |
| Flight number line (airport pickup) | `AppDetailRow` | read | `tripHistory_tripDetails_flightNumberRow` | `TripHistoryWidgetKeys.detailsFlightNumberRow` |
| Meet & greet line (when chosen) | `AppCheckbox` | read | `tripHistory_tripDetails_meetAndGreetRow` | `TripHistoryWidgetKeys.detailsMeetAndGreetRow` |
| Meet & greet sign name line | `AppDetailRow` | read | `tripHistory_tripDetails_meetAndGreetNameRow` | `TripHistoryWidgetKeys.detailsMeetAndGreetNameRow` |
| Kids booster seat line (when chosen) | `AppCheckbox` | read | `tripHistory_tripDetails_boosterSeatRow` | `TripHistoryWidgetKeys.detailsBoosterSeatRow` |
| Rider notes (when sent) | `Text` | read | `tripHistory_tripDetails_notesText` | `TripHistoryWidgetKeys.detailsNotesText` |
| Airport details card (customer name, terminal, flight) | `AppSectionCard` | read | `tripHistory_tripDetails_airportCard` | `TripHistoryWidgetKeys.detailsAirportCard` |
| Fare line by fare type | `AppDetailRow` | read | `tripHistory_tripDetails_fareRow_<fareType>` | `TripHistoryWidgetKeys.detailsFareRow(String fareType)` |
| Fare subtotal (only with discounts) | `AppDetailRow` | read | `tripHistory_tripDetails_fareSubtotalRow` | `TripHistoryWidgetKeys.detailsFareSubtotalRow` |
| Fare total | `AppDetailRow` | read | `tripHistory_tripDetails_fareTotalRow` | `TripHistoryWidgetKeys.detailsFareTotalRow` |
| Card the ride is paid with | `AppTile` | read | `tripHistory_tripDetails_paymentCardTile` | `TripHistoryWidgetKeys.detailsPaymentCardTile` |
| Who cancelled (cancelled trips) | `AppDetailRow` | read | `tripHistory_tripDetails_cancelledByRow` | `TripHistoryWidgetKeys.detailsCancelledByRow` |
| Payment status (card hold, fare or fee) | `AppDetailRow` | read | `tripHistory_tripDetails_paymentStatusRow` | `TripHistoryWidgetKeys.detailsPaymentStatusRow` |
| Driver tip status (completed trips) | `AppDetailRow` | read | `tripHistory_tripDetails_tipRow` | `TripHistoryWidgetKeys.detailsTipRow` |
| Refund (cancelled trips) | `AppDetailRow` | read | `tripHistory_tripDetails_refundRow` | `TripHistoryWidgetKeys.detailsRefundRow` |
| Cancellation fee amount (Cancellation Charges section) | `AppDetailRow` | read | `tripHistory_tripDetails_cancellationChargesRow` | `TripHistoryWidgetKeys.detailsCancellationChargesRow` |
| "No cancellation charge" (cancelled, no fee) | `Text` | read | `tripHistory_tripDetails_noCancellationChargeText` | `TripHistoryWidgetKeys.detailsNoCancellationChargeText` |
| When the trip was cancelled | `AppDetailRow` | read | `tripHistory_tripDetails_cancelledAtRow` | `TripHistoryWidgetKeys.detailsCancelledAtRow` |
| Cancellation reason | `AppDetailRow` | read | `tripHistory_tripDetails_cancellationReasonRow` | `TripHistoryWidgetKeys.detailsCancellationReasonRow` |
| Amount refunded (cancelled trips) | `AppDetailRow` | read | `tripHistory_tripDetails_refundAmountRow` | `TripHistoryWidgetKeys.detailsRefundAmountRow` |
| "Card hold released" notice (cancelled, no fee) | `AppInfoBanner` | read | `tripHistory_tripDetails_holdReleasedBanner` | `TripHistoryWidgetKeys.detailsHoldReleasedBanner` |
| "Cancellation fee unpaid" notice (fee charge failed) | `AppInfoBanner` | read | `tripHistory_tripDetails_feeUnpaidBanner` | `TripHistoryWidgetKeys.detailsFeeUnpaidBanner` |
| "Driver assignment pending" notice (pending trips) | `AppInfoBanner` | read | `tripHistory_tripDetails_pendingBanner` | `TripHistoryWidgetKeys.detailsPendingBanner` |
| "Cancel Ride" | `AppTextLink` | tap | `tripHistory_tripDetails_cancelRideButton` | `TripHistoryWidgetKeys.detailsCancelRideButton` |
| "Rate your driver" (completed, not rated or skipped) | `AppButton` | tap | `tripHistory_tripDetails_rateButton` | `TripHistoryWidgetKeys.detailsRateButton` |
| "Go to Ride" (driver assigned → on trip) | `AppButton` | tap | `tripHistory_tripDetails_goToRideButton` | `TripHistoryWidgetKeys.detailsGoToRideButton` |
| Assigned driver (name, vehicle, plate, rating) | `AppPersonHeader` | read | `tripHistory_tripDetails_driverHeader` | `TripHistoryWidgetKeys.detailsDriverHeader` |
| Chat with the assigned driver | `AppCircleButton` | tap | `tripHistory_tripDetails_chatButton` | `TripHistoryWidgetKeys.detailsChatButton` |
| Unread messages from the driver on the chat button | `ChatUnreadBadge` | read | `tripHistory_tripDetails_chatUnreadBadge` | `TripHistoryWidgetKeys.detailsChatUnreadBadge` |
| Call the assigned driver | `AppCircleButton` | tap | `tripHistory_tripDetails_callButton` | `TripHistoryWidgetKeys.detailsCallButton` |
| "Booked On: …" below the booking ID | `Text.rich` | read | `tripHistory_tripDetails_bookedOnRow` | `TripHistoryWidgetKeys.detailsBookedOnRow` |
| Miles included on an hourly ride | `AppDetailRow` | read | `tripHistory_tripDetails_includedMilesRow` | `TripHistoryWidgetKeys.detailsIncludedMilesRow` |
| When the driver reached the pickup | `AppDetailRow` | read | `tripHistory_tripDetails_driverArrivedRow` | `TripHistoryWidgetKeys.detailsDriverArrivedRow` |
| When the ride started | `AppDetailRow` | read | `tripHistory_tripDetails_rideStartedRow` | `TripHistoryWidgetKeys.detailsRideStartedRow` |
| When the ride ended | `AppDetailRow` | read | `tripHistory_tripDetails_rideEndedRow` | `TripHistoryWidgetKeys.detailsRideEndedRow` |
| Rider's rating of the driver (rated trips) | `AppDetailRow` | read | `tripHistory_tripDetails_ratingRow` | `TripHistoryWidgetKeys.detailsRatingRow` |
| Feedback the rider picked (rated trips) | `AppDetailRow` | read | `tripHistory_tripDetails_ratingHighlightsRow` | `TripHistoryWidgetKeys.detailsRatingHighlightsRow` |
| Rider's comments (rated trips) | `AppDetailRow` | read | `tripHistory_tripDetails_ratingCommentsRow` | `TripHistoryWidgetKeys.detailsRatingCommentsRow` |
| "Tip not paid" notice with the reason | `AppInfoBanner` | read | `tripHistory_tripDetails_tipFailedBanner` | `TripHistoryWidgetKeys.detailsTipFailedBanner` |
| "Retry Tip" (failed tip the server lets retry) | `AppButton` | tap | `tripHistory_tripDetails_retryTipButton` | `TripHistoryWidgetKeys.detailsRetryTipButton` |

### Trip Receipt

`lib/features/trip_history/presentation/screens/trip_receipt_screen.dart`

| Widget (element) | Type | Action | Key | Dart |
|---|---|---|---|---|
| Page root | `Scaffold` | wait | `tripHistory_tripReceipt_page` | `TripHistoryWidgetKeys.receiptPage` |
| Trip date and time | `Text` | read | `tripHistory_tripReceipt_dateTimeText` | `TripHistoryWidgetKeys.receiptDateTimeText` |
| Pickup address | `Text` | read | `tripHistory_tripReceipt_pickupText` | `TripHistoryWidgetKeys.receiptPickupText` |
| Drop-off address | `Text` | read | `tripHistory_tripReceipt_dropOffText` | `TripHistoryWidgetKeys.receiptDropOffText` |
| Ride fare amount | `Text` | read | `tripHistory_tripReceipt_rideFareText` | `TripHistoryWidgetKeys.receiptRideFareText` |
| Driver tip amount (once paid) | `Text` | read | `tripHistory_tripReceipt_tipText` | `TripHistoryWidgetKeys.receiptTipText` |
| Total paid amount | `Text` | read | `tripHistory_tripReceipt_totalPaidText` | `TripHistoryWidgetKeys.receiptTotalPaidText` |

### Cancel Ride / Cancelled Ride

`lib/features/trip_history/presentation/screens/cancel_trip_screen.dart`

| Widget (element) | Type | Action | Key | Dart |
|---|---|---|---|---|
| Page root | `Scaffold` | wait | `tripHistory_cancelRide_page` | `TripHistoryWidgetKeys.cancelPage` |
| Route map | `TripRouteMap` | read | `tripHistory_cancelRide_map` | `TripHistoryWidgetKeys.cancelMap` |
| "Cancel this scheduled ride?" / "This ride was cancelled" | `Text` | read | `tripHistory_cancelRide_titleText` | `TripHistoryWidgetKeys.cancelTitleText` |
| "Review any cancellation fee…" / "No cancellation charge" | `Text` | read | `tripHistory_cancelRide_subtitleText` | `TripHistoryWidgetKeys.cancelSubtitleText` |
| Vehicle type, time, distance and fare | `TripVehicleRow` | read | `tripHistory_cancelRide_vehicleRow` | `TripHistoryWidgetKeys.cancelVehicleRow` |
| Pickup / drop-off | `TripRouteBox` | read | `tripHistory_cancelRide_routeBox` | `TripHistoryWidgetKeys.cancelRouteBox` |
| "Keep my ride" (back to details) | `AppButton` | tap | `tripHistory_cancelRide_keepRideButton` | `TripHistoryWidgetKeys.cancelKeepRideButton` |
| "Confirm Cancellation" (opens the confirm dialog) | `AppButton` | tap | `tripHistory_cancelRide_confirmButton` | `TripHistoryWidgetKeys.cancelConfirmButton` |
| "View trip details" (cancelled view; payment / refund) | `AppButton` | tap | `tripHistory_cancelRide_viewDetailsButton` | `TripHistoryWidgetKeys.cancelViewDetailsButton` |
| "Back to past rides" (cancelled view; Trip History, Past tab) | `AppButton` | tap | `tripHistory_cancelRide_backToPastButton` | `TripHistoryWidgetKeys.cancelBackToPastButton` |

### Active Ride

`lib/features/trip_history/presentation/screens/active_ride_screen.dart`

| Widget (element) | Type | Action | Key | Dart |
|---|---|---|---|---|
| Page root | `Scaffold` | wait | `tripHistory_activeRide_page` | `TripHistoryWidgetKeys.activePage` |
| Route map with the driver's position | `AppMap` | read | `tripHistory_activeRide_map` | `TripHistoryWidgetKeys.activeMap` |
| Back over the map | `AppCircleButton` | tap | `tripHistory_activeRide_backButton` | `TripHistoryWidgetKeys.activeBackButton` |
| Re-center on the route, pins and driver | `MapFocusButton` | tap | `tripHistory_activeRide_recenterButton` | `TripHistoryWidgetKeys.activeRecenterButton` |
| Open directions in Google Maps | `AppCircleButton` | tap | `tripHistory_activeRide_openInMapsButton` | `TripHistoryWidgetKeys.activeOpenInMapsButton` |
| Trip status title ("Driver on the way") | `Text` | read | `tripHistory_activeRide_titleText` | `TripHistoryWidgetKeys.activeTitleText` |
| "Rate your driver" (completed, not rated yet) | `AppButton` | tap | `tripHistory_activeRide_rateButton` | `TripHistoryWidgetKeys.activeRateButton` |
| Driver photo, name, vehicle and rating | `AppPersonHeader` | read | `tripHistory_activeRide_driverHeader` | `TripHistoryWidgetKeys.activeDriverHeader` |
| Chat with the driver | `AppCircleButton` | tap | `tripHistory_activeRide_chatButton` | `TripHistoryWidgetKeys.activeChatButton` |
| Unread messages from the driver on the chat button | `ChatUnreadBadge` | read | `tripHistory_activeRide_chatUnreadBadge` | `TripHistoryWidgetKeys.activeChatUnreadBadge` |
| Call the driver | `AppCircleButton` | tap | `tripHistory_activeRide_callButton` | `TripHistoryWidgetKeys.activeCallButton` |
| Booking code | `Text` | read | `tripHistory_activeRide_bookingIdText` | `TripHistoryWidgetKeys.activeBookingIdText` |
| Booked-on date | `Text` | read | `tripHistory_activeRide_bookedOnText` | `TripHistoryWidgetKeys.activeBookedOnText` |
| Pickup time line | `AppDetailRow` | read | `tripHistory_activeRide_pickupTimeRow` | `TripHistoryWidgetKeys.activePickupTimeRow` |
| Pickup / drop-off | `RouteCard` | read | `tripHistory_activeRide_routeBox` | `TripHistoryWidgetKeys.activeRouteBox` |
| "Cancel" (until the trip starts) | `AppTextLink` | tap | `tripHistory_activeRide_cancelLink` | `TripHistoryWidgetKeys.activeCancelLink` |

### Trip Loading

`lib/features/trip_history/presentation/widgets/trip_scope.dart`

| Widget (element) | Type | Action | Key | Dart |
|---|---|---|---|---|
| Page root (trip opened from a notification, loading) | `Scaffold` | wait | `tripHistory_tripLoading_page` | `TripHistoryWidgetKeys.tripLoadingPage` |

### Ride Support

`lib/features/trip_history/presentation/screens/ride_support_screen.dart`

| Widget (element) | Type | Action | Key | Dart |
|---|---|---|---|---|
| Page root | `Scaffold` | wait | `tripHistory_rideSupport_page` | `TripHistoryWidgetKeys.supportPage` |
| "How can we help?" | `Text` | read | `tripHistory_rideSupport_titleText` | `TripHistoryWidgetKeys.supportTitleText` |
| Help option by topic name | `AppTile` | tap | `tripHistory_rideSupport_topicTile_<topic>` | `TripHistoryWidgetKeys.supportTopicTile(String topic)` |
| "Back to trip details" | `AppButton` | tap | `tripHistory_rideSupport_backButton` | `TripHistoryWidgetKeys.supportBackButton` |
