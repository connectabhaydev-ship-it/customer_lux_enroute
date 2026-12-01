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

  // ── Screen: Personal Details | lib/features/profile/presentation/screens/personal_details_screen.dart
  /// Page root (view mode) | Scaffold | wait | added 2026-12-02
  static const personalDetailsPage = ValueKey<String>(
    'profile_personalDetails_page',
  );

  /// "Edit" action (view mode) | AppTextLink | tap | added 2026-12-02
  static const personalDetailsEditButton = ValueKey<String>(
    'profile_personalDetails_editButton',
  );

  /// Profile photo with the edit-photo badge (both modes) | AppAvatar | read | added 2026-12-02
  static const personalDetailsAvatarImage = ValueKey<String>(
    'profile_personalDetails_avatarImage',
  );

  /// Full name (both modes; editable in Edit Profile) | CustomFormField | type | added 2026-12-02
  static const personalDetailsNameField = ValueKey<String>(
    'profile_personalDetails_nameField',
  );

  /// Email (both modes; editable in Edit Profile) | EmailField | type | added 2026-12-02
  static const personalDetailsEmailField = ValueKey<String>(
    'profile_personalDetails_emailField',
  );

  /// Phone number (both modes; editable in Edit Profile) | PhoneField | type | added 2026-12-02
  static const personalDetailsPhoneField = ValueKey<String>(
    'profile_personalDetails_phoneField',
  );

  /// Page root (Edit Profile mode) | Scaffold | wait | added 2026-12-02
  static const editProfilePage = ValueKey<String>('profile_editProfile_page');

  /// "Save Changes" (Edit Profile mode) | AppButton | tap | added 2026-12-02
  static const editProfileSaveButton = ValueKey<String>(
    'profile_editProfile_saveButton',
  );
}
