import '../localization/l10n/app_localizations.dart';
import 'booking_sort_by.dart';
import 'booking_time_filter.dart';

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

  /// How this tab's list is sorted (`sortBy`, newest first): both tabs show
  /// the latest updated bookings on top.
  BookingSortBy get sortBy => BookingSortBy.updatedDate;
}

/// UI text for [TripHistoryTab].
extension TripHistoryTabX on TripHistoryTab {
  /// "Upcoming", "Past".
  String label(AppLocalizations l10n) => switch (this) {
    TripHistoryTab.upcoming => l10n.kUpcoming,
    TripHistoryTab.past => l10n.kPast,
  };
}
