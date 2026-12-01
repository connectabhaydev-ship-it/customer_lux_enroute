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

  // ── Screen: Trip History (empty) | lib/features/trip_history/presentation/screens/trip_history_screen.dart
  /// Page root | Scaffold | wait | added 2026-12-01
  static const page = ValueKey<String>('tripHistory_tripHistory_page');
}
