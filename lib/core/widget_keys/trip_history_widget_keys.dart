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

  /// Trip card by trip id | TripCard | read | added 2026-12-02
  static ValueKey<String> tripCard(String id) =>
      ValueKey<String>('tripHistory_tripHistory_tripCard_$id');

  /// "View trip details ›" on a card by trip id | AppTextLink | tap | added 2026-12-02
  static ValueKey<String> viewDetailsLink(String id) =>
      ValueKey<String>('tripHistory_tripHistory_viewDetailsLink_$id');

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

  /// Vehicle type, time, distance and fare | TripVehicleRow | read | added 2026-12-02
  static const detailsVehicleRow = ValueKey<String>(
    'tripHistory_tripDetails_vehicleRow',
  );

  /// Pickup / drop-off | TripRouteBox | read | added 2026-12-02
  static const detailsRouteBox = ValueKey<String>(
    'tripHistory_tripDetails_routeBox',
  );

  /// "Driver assignment pending" notice (pending trips) | AppInfoBanner | read | added 2026-12-02
  static const detailsPendingBanner = ValueKey<String>(
    'tripHistory_tripDetails_pendingBanner',
  );

  /// "$70.99" amount paid (completed trips) | Text | read | added 2026-12-02
  static const detailsAmountPaidText = ValueKey<String>(
    'tripHistory_tripDetails_amountPaidText',
  );

  /// "Book this route again" (completed trips) | AppButton | tap | added 2026-12-02
  static const detailsBookAgainButton = ValueKey<String>(
    'tripHistory_tripDetails_bookAgainButton',
  );

  /// "Cancel Ride" | AppButton | tap | added 2026-12-02
  static const detailsCancelRideButton = ValueKey<String>(
    'tripHistory_tripDetails_cancelRideButton',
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

  /// "Back to past rides" (cancelled view; Trip History, Past tab) | AppButton | tap | added 2026-12-02
  static const cancelBackToPastButton = ValueKey<String>(
    'tripHistory_cancelRide_backToPastButton',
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
