import 'package:flutter/foundation.dart';

/// Appium / `find.byKey` keys for the home feature (`lib/features/home`).
/// Every value starts with `home_`.
///
/// Format (read by `tool/generate_key_mapping.py`): `// ══ Feature:` and
/// `// ── Screen: <name> | <path>` headers, and a `/// Element | Widget | Action`
/// line above each key (`| added YYYY-MM-DD` for keys after the 2026-12-01
/// rollout). Rules: docs/project/rules.md → "Appium widget keys"; guide: docs/project/widget-keys.md.
@immutable
abstract final class HomeWidgetKeys {
  const HomeWidgetKeys._();

  // ══ Feature: Home

  // ── Screen: Home | lib/features/home/presentation/screens/home_screen.dart
  /// Page root | Scaffold | wait
  static const page = ValueKey<String>('home_home_page');

  /// "Good Morning, Alex" greeting | TypewriterText | read | added 2026-12-02
  static const greetingText = ValueKey<String>('home_home_greetingText');

  /// Notifications bell | AppCircleButton | tap | added 2026-12-02
  static const notificationsButton = ValueKey<String>(
    'home_home_notificationsButton',
  );

  /// Map | HomeMap | read | added 2026-12-02
  static const map = ValueKey<String>('home_home_map');

  /// "Where to?" title | Text | read | added 2026-12-02
  static const whereToText = ValueKey<String>('home_home_whereToText');

  /// "Enter DropOff Location" field (read-only, rotating hints) | AnimatedHintField | tap | added 2026-12-02
  static const dropOffField = ValueKey<String>('home_home_dropOffField');

  /// Saved place by place id | AppTile | tap | added 2026-12-02
  static ValueKey<String> savedPlaceTile(String id) =>
      ValueKey<String>('home_home_savedPlaceTile_$id');

  /// "Recent Destinations" title | Text | read | added 2026-12-03
  static const recentDestinationsText = ValueKey<String>(
    'home_home_recentDestinationsText',
  );

  /// Recent destination by place id (long-press: remove) | AppTile | tap | added 2026-12-03
  static ValueKey<String> recentDestinationTile(String id) =>
      ValueKey<String>('home_home_recentDestinationTile_$id');

  // removed 2026-12-01: home_home_logoutButton (Logout moved to Profile → profile_profile_logoutButton)
}
