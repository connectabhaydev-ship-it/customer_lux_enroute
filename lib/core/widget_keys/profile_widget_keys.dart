import 'package:flutter/foundation.dart';

/// Appium / `find.byKey` keys for the profile feature (`lib/features/profile`).
/// Every value starts with `profile_`.
///
/// Format (read by `tool/generate_key_mapping.py`): `// ══ Feature:` and
/// `// ── Screen: <name> | <path>` headers, and a `/// Element | Widget | Action`
/// line above each key (`| added YYYY-MM-DD` for keys after the 2026-12-01
/// rollout). Rules: docs/project/rules.md → "Appium widget keys"; guide: docs/project/widget-keys.md.
@immutable
abstract final class ProfileWidgetKeys {
  const ProfileWidgetKeys._();

  // ══ Feature: Profile

  // ── Screen: Profile | lib/features/profile/presentation/screens/profile_screen.dart
  /// Page root | Scaffold | wait | added 2026-12-01
  static const page = ValueKey<String>('profile_profile_page');

  /// Profile photo | AppAvatar | read | added 2026-12-01
  static const avatarImage = ValueKey<String>('profile_profile_avatarImage');

  /// User's full name | Text | read | added 2026-12-01
  static const nameText = ValueKey<String>('profile_profile_nameText');

  /// User's email | Text | read | added 2026-12-01
  static const emailText = ValueKey<String>('profile_profile_emailText');

  /// "Personal Details" row | ProfileMenuTile | tap | added 2026-12-01
  static const personalDetailsTile = ValueKey<String>(
    'profile_profile_personalDetailsTile',
  );

  /// "Change Password" row | ProfileMenuTile | tap | added 2026-12-01
  static const changePasswordTile = ValueKey<String>(
    'profile_profile_changePasswordTile',
  );

  /// "Payment" row | ProfileMenuTile | tap | added 2026-12-01
  static const paymentTile = ValueKey<String>('profile_profile_paymentTile');

  /// "Delete Account" row | ProfileMenuTile | tap | added 2026-12-01
  static const deleteAccountTile = ValueKey<String>(
    'profile_profile_deleteAccountTile',
  );

  /// "Logout" row | ProfileMenuTile | tap | added 2026-12-01, renamed from home_home_logoutButton
  static const logoutButton = ValueKey<String>('profile_profile_logoutButton');
}
