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

  // ── Screen: Home (empty) | lib/features/home/presentation/screens/home_screen.dart
  /// Page root | Scaffold | wait
  static const page = ValueKey<String>('home_home_page');

  // removed 2026-12-01: home_home_logoutButton (Logout moved to Profile → profile_profile_logoutButton)
}
