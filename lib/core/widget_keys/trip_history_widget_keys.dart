import 'package:flutter/foundation.dart';

/// Appium / `find.byKey` keys for the trip history feature (`lib/features/trip_history`).
/// Every value starts with `tripHistory_`.
///
/// Format (read by `tool/generate_key_mapping.py`): `// ══ Feature:` and
/// `// ── Screen: <name> | <path>` headers, and a `/// Element | Widget | Action`
/// line above each key (`| added YYYY-MM-DD` for keys after the 2026-12-01
/// rollout). Rules: docs/project/rules.md → "Appium widget keys"; guide: docs/project/widget-keys.md.
@immutable
abstract final class TripHistoryWidgetKeys {
  const TripHistoryWidgetKeys._();

  // ══ Feature: Trip History

  // ── Screen: Trip History | lib/features/trip_history/presentation/screens/trip_history_screen.dart
  /// Page root | Scaffold | wait | added 2026-12-01
  static const page = ValueKey<String>('tripHistory_tripHistory_page');

  /// Upcoming / Past switch | AppSegmentedControl | tap | added 2026-12-02
  static const tabsSegmented = ValueKey<String>(
    'tripHistory_tripHistory_tabsSegmented',
  );

  /// "No upcoming rides" | AppEmptyState | read | added 2026-12-02
  static const upcomingEmptyState = ValueKey<String>(
    'tripHistory_tripHistory_upcomingEmptyState',
  );

  /// "No past rides" | AppEmptyState | read | added 2026-12-02
  static const pastEmptyState = ValueKey<String>(
    'tripHistory_tripHistory_pastEmptyState',
  );

  /// Upcoming trips list | ListView | scroll | added 2026-12-02
  static const upcomingList = ValueKey<String>(
    'tripHistory_tripHistory_upcomingList',
  );

  /// Past trips list | ListView | scroll | added 2026-12-02
  static const pastList = ValueKey<String>('tripHistory_tripHistory_pastList');

  /// Trip card by trip id | TripCard | tap | added 2026-12-02
  static ValueKey<String> tripCard(String id) =>
      ValueKey<String>('tripHistory_tripHistory_tripCard_$id');

  /// "View trip details ›" on a card by trip id | AppTextLink | tap | added 2026-12-02
  static ValueKey<String> viewDetailsLink(String id) =>
      ValueKey<String>('tripHistory_tripHistory_viewDetailsLink_$id');

  /// "Overdue" chip on a card by trip id | AppToneBadge | read | added 2026-12-14
  static ValueKey<String> overdueBadge(String id) =>
      ValueKey<String>('tripHistory_tripHistory_overdueBadge_$id');

  // ── Screen: Trip Details | lib/features/trip_history/presentation/screens/trip_details_screen.dart
  /// Page root | Scaffold | wait | added 2026-12-02
  static const detailsPage = ValueKey<String>('tripHistory_tripDetails_page');

  /// ⋮ menu button | AppMoreMenu | tap | added 2026-12-02
  static const detailsMoreButton = ValueKey<String>(
    'tripHistory_tripDetails_moreButton',
  );

  /// "View Receipt" menu row (completed trips) | MenuItemButton | tap | added 2026-12-02
  static const detailsViewReceiptMenuItem = ValueKey<String>(
    'tripHistory_tripDetails_viewReceiptMenuItem',
  );

  /// "Get help with this ride" menu row | MenuItemButton | tap | added 2026-12-02
  static const detailsGetHelpMenuItem = ValueKey<String>(
    'tripHistory_tripDetails_getHelpMenuItem',
  );

  /// Route map | TripRouteMap | read | added 2026-12-02
  static const detailsMap = ValueKey<String>('tripHistory_tripDetails_map');

  /// "Tue, 13 Oct · 9:00 AM" | Text | read | added 2026-12-02
  static const detailsDateTimeText = ValueKey<String>(
    'tripHistory_tripDetails_dateTimeText',
  );

  /// Trip status ("Driver assigned") | TripStatusLabel | read | added 2026-12-02
  static const detailsStatusLabel = ValueKey<String>(
    'tripHistory_tripDetails_statusLabel',
  );

  /// "Overdue" chip | AppToneBadge | read | added 2026-12-14
  static const detailsOverdueBadge = ValueKey<String>(
    'tripHistory_tripDetails_overdueBadge',
  );

  /// Vehicle type, time, distance and fare | TripVehicleRow | read | added 2026-12-02
  static const detailsVehicleRow = ValueKey<String>(
    'tripHistory_tripDetails_vehicleRow',
  );

  /// Pickup / drop-off | TripRouteBox | read | added 2026-12-02
  static const detailsRouteBox = ValueKey<String>(
    'tripHistory_tripDetails_routeBox',
  );

  /// Booking code line | Text.rich | read | added 2026-12-04
  static const detailsBookingIdRow = ValueKey<String>(
    'tripHistory_tripDetails_bookingIdRow',
  );

  // removed 2026-12-14: tripHistory_tripDetails_hoursRow (booked hours moved into the date line)

  /// Airport terminal line (airport pickup) | AppDetailRow | read | added 2026-12-04
  static const detailsTerminalRow = ValueKey<String>(
    'tripHistory_tripDetails_terminalRow',
  );

  /// Flight number line (airport pickup) | AppDetailRow | read | added 2026-12-04
  static const detailsFlightNumberRow = ValueKey<String>(
    'tripHistory_tripDetails_flightNumberRow',
  );

  /// Meet & greet line (when chosen) | AppCheckbox | read | added 2026-12-04
  static const detailsMeetAndGreetRow = ValueKey<String>(
    'tripHistory_tripDetails_meetAndGreetRow',
  );

  /// Meet & greet sign name line | AppDetailRow | read | added 2026-12-04
  static const detailsMeetAndGreetNameRow = ValueKey<String>(
    'tripHistory_tripDetails_meetAndGreetNameRow',
  );

  /// Kids booster seat line (when chosen) | AppCheckbox | read | added 2026-12-04
  static const detailsBoosterSeatRow = ValueKey<String>(
    'tripHistory_tripDetails_boosterSeatRow',
  );

  /// Rider notes (when sent) | Text | read | added 2026-12-04
  static const detailsNotesText = ValueKey<String>(
    'tripHistory_tripDetails_notesText',
  );

  /// Airport details card (customer name, terminal, flight) | AppSectionCard | read | added 2026-12-14
  static const detailsAirportCard = ValueKey<String>(
    'tripHistory_tripDetails_airportCard',
  );

  /// Fare line by fare type | AppDetailRow | read | added 2026-12-04
  static ValueKey<String> detailsFareRow(String fareType) =>
      ValueKey<String>('tripHistory_tripDetails_fareRow_$fareType');

  /// Fare subtotal (only with discounts) | AppDetailRow | read | added 2026-12-04
  static const detailsFareSubtotalRow = ValueKey<String>(
    'tripHistory_tripDetails_fareSubtotalRow',
  );

  /// Fare total | AppDetailRow | read | added 2026-12-04
  static const detailsFareTotalRow = ValueKey<String>(
    'tripHistory_tripDetails_fareTotalRow',
  );

  /// Card the ride is paid with | AppTile | read | added 2026-12-04
  static const detailsPaymentCardTile = ValueKey<String>(
    'tripHistory_tripDetails_paymentCardTile',
  );

  /// Who cancelled (cancelled trips) | AppDetailRow | read | added 2026-12-04
  static const detailsCancelledByRow = ValueKey<String>(
    'tripHistory_tripDetails_cancelledByRow',
  );

  /// Payment status (card hold, fare or fee) | AppDetailRow | read | added 2026-12-04
  static const detailsPaymentStatusRow = ValueKey<String>(
    'tripHistory_tripDetails_paymentStatusRow',
  );

  /// Driver tip status (completed trips) | AppDetailRow | read | added 2026-12-04
  static const detailsTipRow = ValueKey<String>(
    'tripHistory_tripDetails_tipRow',
  );

  /// Refund (cancelled trips) | AppDetailRow | read | added 2026-12-04
  static const detailsRefundRow = ValueKey<String>(
    'tripHistory_tripDetails_refundRow',
  );

  /// Cancellation fee amount (Cancellation Charges section) | AppDetailRow | read | added 2026-12-04
  static const detailsCancellationChargesRow = ValueKey<String>(
    'tripHistory_tripDetails_cancellationChargesRow',
  );

  /// "No cancellation charge" (cancelled, no fee) | Text | read | added 2026-12-04
  static const detailsNoCancellationChargeText = ValueKey<String>(
    'tripHistory_tripDetails_noCancellationChargeText',
  );

  /// When the trip was cancelled | AppDetailRow | read | added 2026-12-04
  static const detailsCancelledAtRow = ValueKey<String>(
    'tripHistory_tripDetails_cancelledAtRow',
  );

  /// Cancellation reason | AppDetailRow | read | added 2026-12-04
  static const detailsCancellationReasonRow = ValueKey<String>(
    'tripHistory_tripDetails_cancellationReasonRow',
  );

  /// Amount refunded (cancelled trips) | AppDetailRow | read | added 2026-12-04
  static const detailsRefundAmountRow = ValueKey<String>(
    'tripHistory_tripDetails_refundAmountRow',
  );

  /// "Card hold released" notice (cancelled, no fee) | AppInfoBanner | read | added 2026-12-04
  static const detailsHoldReleasedBanner = ValueKey<String>(
    'tripHistory_tripDetails_holdReleasedBanner',
  );

  /// "Cancellation fee unpaid" notice (fee charge failed) | AppInfoBanner | read | added 2026-12-04
  static const detailsFeeUnpaidBanner = ValueKey<String>(
    'tripHistory_tripDetails_feeUnpaidBanner',
  );

  /// "Driver assignment pending" notice (pending trips) | AppInfoBanner | read | added 2026-12-02
  static const detailsPendingBanner = ValueKey<String>(
    'tripHistory_tripDetails_pendingBanner',
  );

  // removed 2026-12-16: tripHistory_tripDetails_amountPaidText (never wired; line is hidden)

  // removed 2026-12-16: tripHistory_tripDetails_bookAgainButton (never wired; button is hidden)

  /// "Cancel Ride" | AppTextLink | tap | added 2026-12-02
  static const detailsCancelRideButton = ValueKey<String>(
    'tripHistory_tripDetails_cancelRideButton',
  );

  /// "Rate your driver" (completed, not rated or skipped) | AppButton | tap | added 2026-12-10
  static const detailsRateButton = ValueKey<String>(
    'tripHistory_tripDetails_rateButton',
  );

  /// "Go to Ride" (driver assigned → on trip) | AppButton | tap | added 2026-12-09
  static const detailsGoToRideButton = ValueKey<String>(
    'tripHistory_tripDetails_goToRideButton',
  );

  /// Assigned driver (name, vehicle, plate, rating) | AppPersonHeader | read | added 2026-12-11
  static const detailsDriverHeader = ValueKey<String>(
    'tripHistory_tripDetails_driverHeader',
  );

  /// Chat with the assigned driver | AppCircleButton | tap | added 2026-12-14
  static const detailsChatButton = ValueKey<String>(
    'tripHistory_tripDetails_chatButton',
  );

  /// Unread messages from the driver on the chat button | ChatUnreadBadge | read | added 2026-12-21
  static const detailsChatUnreadBadge = ValueKey<String>(
    'tripHistory_tripDetails_chatUnreadBadge',
  );

  /// Call the assigned driver | AppCircleButton | tap | added 2026-12-14
  static const detailsCallButton = ValueKey<String>(
    'tripHistory_tripDetails_callButton',
  );

  /// "Booked On: …" below the booking ID | Text.rich | read | added 2026-12-11
  static const detailsBookedOnRow = ValueKey<String>(
    'tripHistory_tripDetails_bookedOnRow',
  );

  /// Miles included on an hourly ride | AppDetailRow | read | added 2026-12-18
  static const detailsIncludedMilesRow = ValueKey<String>(
    'tripHistory_tripDetails_includedMilesRow',
  );

  /// When the driver reached the pickup | AppDetailRow | read | added 2026-12-11
  static const detailsDriverArrivedRow = ValueKey<String>(
    'tripHistory_tripDetails_driverArrivedRow',
  );

  /// When the ride started | AppDetailRow | read | added 2026-12-11
  static const detailsRideStartedRow = ValueKey<String>(
    'tripHistory_tripDetails_rideStartedRow',
  );

  /// When the ride ended | AppDetailRow | read | added 2026-12-11
  static const detailsRideEndedRow = ValueKey<String>(
    'tripHistory_tripDetails_rideEndedRow',
  );

  /// Rider's rating of the driver (rated trips) | AppDetailRow | read | added 2026-12-11
  static const detailsRatingRow = ValueKey<String>(
    'tripHistory_tripDetails_ratingRow',
  );

  /// Feedback the rider picked (rated trips) | AppDetailRow | read | added 2026-12-11
  static const detailsRatingHighlightsRow = ValueKey<String>(
    'tripHistory_tripDetails_ratingHighlightsRow',
  );

  /// Rider's comments (rated trips) | AppDetailRow | read | added 2026-12-11
  static const detailsRatingCommentsRow = ValueKey<String>(
    'tripHistory_tripDetails_ratingCommentsRow',
  );

  /// "Tip not paid" notice with the reason | AppInfoBanner | read | added 2026-12-11
  static const detailsTipFailedBanner = ValueKey<String>(
    'tripHistory_tripDetails_tipFailedBanner',
  );

  /// "Retry Tip" (failed tip the server lets retry) | AppButton | tap | added 2026-12-11
  static const detailsRetryTipButton = ValueKey<String>(
    'tripHistory_tripDetails_retryTipButton',
  );

  // ── Screen: Trip Receipt | lib/features/trip_history/presentation/screens/trip_receipt_screen.dart
  /// Page root | Scaffold | wait | added 2026-12-02
  static const receiptPage = ValueKey<String>('tripHistory_tripReceipt_page');

  /// Trip date and time | Text | read | added 2026-12-02
  static const receiptDateTimeText = ValueKey<String>(
    'tripHistory_tripReceipt_dateTimeText',
  );

  /// Pickup address | Text | read | added 2026-12-02
  static const receiptPickupText = ValueKey<String>(
    'tripHistory_tripReceipt_pickupText',
  );

  /// Drop-off address | Text | read | added 2026-12-02
  static const receiptDropOffText = ValueKey<String>(
    'tripHistory_tripReceipt_dropOffText',
  );

  /// Ride fare amount | Text | read | added 2026-12-02
  static const receiptRideFareText = ValueKey<String>(
    'tripHistory_tripReceipt_rideFareText',
  );

  /// Driver tip amount (once paid) | Text | read | added 2026-12-11
  static const receiptTipText = ValueKey<String>(
    'tripHistory_tripReceipt_tipText',
  );

  /// Total paid amount | Text | read | added 2026-12-02
  static const receiptTotalPaidText = ValueKey<String>(
    'tripHistory_tripReceipt_totalPaidText',
  );

  // ── Screen: Cancel Ride / Cancelled Ride | lib/features/trip_history/presentation/screens/cancel_trip_screen.dart
  /// Page root | Scaffold | wait | added 2026-12-02
  static const cancelPage = ValueKey<String>('tripHistory_cancelRide_page');

  /// Route map | TripRouteMap | read | added 2026-12-02
  static const cancelMap = ValueKey<String>('tripHistory_cancelRide_map');

  /// "Cancel this scheduled ride?" / "This ride was cancelled" | Text | read | added 2026-12-02
  static const cancelTitleText = ValueKey<String>(
    'tripHistory_cancelRide_titleText',
  );

  /// "Review any cancellation fee…" / "No cancellation charge" | Text | read | added 2026-12-02
  static const cancelSubtitleText = ValueKey<String>(
    'tripHistory_cancelRide_subtitleText',
  );

  /// Vehicle type, time, distance and fare | TripVehicleRow | read | added 2026-12-02
  static const cancelVehicleRow = ValueKey<String>(
    'tripHistory_cancelRide_vehicleRow',
  );

  /// Pickup / drop-off | TripRouteBox | read | added 2026-12-02
  static const cancelRouteBox = ValueKey<String>(
    'tripHistory_cancelRide_routeBox',
  );

  /// "Keep my ride" (back to details) | AppButton | tap | added 2026-12-02
  static const cancelKeepRideButton = ValueKey<String>(
    'tripHistory_cancelRide_keepRideButton',
  );

  /// "Confirm Cancellation" (opens the confirm dialog) | AppButton | tap | added 2026-12-02
  static const cancelConfirmButton = ValueKey<String>(
    'tripHistory_cancelRide_confirmButton',
  );

  /// "View trip details" (cancelled view; payment / refund) | AppButton | tap | added 2026-12-04
  static const cancelViewDetailsButton = ValueKey<String>(
    'tripHistory_cancelRide_viewDetailsButton',
  );

  /// "Back to past rides" (cancelled view; Trip History, Past tab) | AppButton | tap | added 2026-12-02
  static const cancelBackToPastButton = ValueKey<String>(
    'tripHistory_cancelRide_backToPastButton',
  );

  // ── Screen: Active Ride | lib/features/trip_history/presentation/screens/active_ride_screen.dart
  /// Page root | Scaffold | wait | added 2026-12-09
  static const activePage = ValueKey<String>('tripHistory_activeRide_page');

  /// Route map with the driver's position | AppMap | read | added 2026-12-09
  static const activeMap = ValueKey<String>('tripHistory_activeRide_map');

  /// Back over the map | AppCircleButton | tap | added 2026-12-09
  static const activeBackButton = ValueKey<String>(
    'tripHistory_activeRide_backButton',
  );

  /// Re-center on the route, pins and driver | MapFocusButton | tap | added 2026-12-09
  static const activeRecenterButton = ValueKey<String>(
    'tripHistory_activeRide_recenterButton',
  );

  /// Open directions in Google Maps | AppCircleButton | tap | added 2026-12-12
  static const activeOpenInMapsButton = ValueKey<String>(
    'tripHistory_activeRide_openInMapsButton',
  );

  /// Trip status title ("Driver on the way") | Text | read | added 2026-12-09
  static const activeTitleText = ValueKey<String>(
    'tripHistory_activeRide_titleText',
  );

  /// "Rate your driver" (completed, not rated yet) | AppButton | tap | added 2026-12-10
  static const activeRateButton = ValueKey<String>(
    'tripHistory_activeRide_rateButton',
  );

  /// Driver photo, name, vehicle and rating | AppPersonHeader | read | added 2026-12-09
  static const activeDriverHeader = ValueKey<String>(
    'tripHistory_activeRide_driverHeader',
  );

  /// Chat with the driver | AppCircleButton | tap | added 2026-12-10
  static const activeChatButton = ValueKey<String>(
    'tripHistory_activeRide_chatButton',
  );

  /// Unread messages from the driver on the chat button | ChatUnreadBadge | read | added 2026-12-21
  static const activeChatUnreadBadge = ValueKey<String>(
    'tripHistory_activeRide_chatUnreadBadge',
  );

  /// Call the driver | AppCircleButton | tap | added 2026-12-09
  static const activeCallButton = ValueKey<String>(
    'tripHistory_activeRide_callButton',
  );

  /// Booking code | Text | read | added 2026-12-09
  static const activeBookingIdText = ValueKey<String>(
    'tripHistory_activeRide_bookingIdText',
  );

  /// Booked-on date | Text | read | added 2026-12-09
  static const activeBookedOnText = ValueKey<String>(
    'tripHistory_activeRide_bookedOnText',
  );

  /// Pickup time line | AppDetailRow | read | added 2026-12-09
  static const activePickupTimeRow = ValueKey<String>(
    'tripHistory_activeRide_pickupTimeRow',
  );

  /// Pickup / drop-off | RouteCard | read | added 2026-12-09
  static const activeRouteBox = ValueKey<String>(
    'tripHistory_activeRide_routeBox',
  );

  /// "Cancel" (until the trip starts) | AppTextLink | tap | added 2026-12-09
  static const activeCancelLink = ValueKey<String>(
    'tripHistory_activeRide_cancelLink',
  );

  // ── Screen: Trip Loading | lib/features/trip_history/presentation/widgets/trip_scope.dart
  /// Page root (trip opened from a notification, loading) | Scaffold | wait | added 2026-12-03
  static const tripLoadingPage = ValueKey<String>(
    'tripHistory_tripLoading_page',
  );

  // ── Screen: Ride Support | lib/features/trip_history/presentation/screens/ride_support_screen.dart
  /// Page root | Scaffold | wait | added 2026-12-02
  static const supportPage = ValueKey<String>('tripHistory_rideSupport_page');

  /// "How can we help?" | Text | read | added 2026-12-02
  static const supportTitleText = ValueKey<String>(
    'tripHistory_rideSupport_titleText',
  );

  /// Help option by topic name | AppTile | tap | added 2026-12-02
  static ValueKey<String> supportTopicTile(String topic) =>
      ValueKey<String>('tripHistory_rideSupport_topicTile_$topic');

  /// "Back to trip details" | AppButton | tap | added 2026-12-02
  static const supportBackButton = ValueKey<String>(
    'tripHistory_rideSupport_backButton',
  );
}
