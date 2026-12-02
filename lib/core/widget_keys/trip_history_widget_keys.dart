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
}
