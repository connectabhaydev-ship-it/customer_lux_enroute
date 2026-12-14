import '../localization/l10n/app_localizations.dart';
import 'booking_sort_by.dart';
import 'booking_time_filter.dart';
import 'sort_order.dart';

/// The Upcoming / Past switch of Trip History. UI text: [TripHistoryTabX].
enum TripHistoryTab {
  upcoming,
  past;

  /// The tab named [name] (e.g. the `tab` query parameter), or null.
  static TripHistoryTab? tryParse(String? name) => values.asNameMap()[name];

  /// The bookings this tab lists (`GET /api/booking` `time`).
  BookingTimeFilter get timeFilter => switch (this) {
    TripHistoryTab.upcoming => BookingTimeFilter.presentAndFuture,
    TripHistoryTab.past => BookingTimeFilter.past,
  };

  /// `sortBy`: Upcoming shows new and just updated bookings on top. Past
  /// sends none: the server lists the most recently finished ride first
  /// (completion or cancellation time), which a `sortBy` would override.
  BookingSortBy? get sortBy => switch (this) {
    TripHistoryTab.upcoming => BookingSortBy.updatedDate,
    TripHistoryTab.past => null,
  };

  /// `sortOrder`: Upcoming latest updated first; Past the server's order.
  SortOrder? get sortOrder => switch (this) {
    TripHistoryTab.upcoming => SortOrder.desc,
    TripHistoryTab.past => null,
  };
}

/// UI text for [TripHistoryTab].
extension TripHistoryTabX on TripHistoryTab {
  /// "Upcoming", "Past".
  String label(AppLocalizations l10n) => switch (this) {
    TripHistoryTab.upcoming => l10n.kUpcoming,
    TripHistoryTab.past => l10n.kPast,
  };
}
