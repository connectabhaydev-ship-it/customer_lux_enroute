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

  /// Scrollable content, pull down to refresh the profile | SingleChildScrollView | swipe | added 2026-12-02
  static const scrollView = ValueKey<String>('profile_profile_scrollView');

  /// Profile photo | AppAvatar | read | added 2026-12-01
  static const avatarImage = ValueKey<String>('profile_profile_avatarImage');

  /// User's full name | Text | read | added 2026-12-01
  static const nameText = ValueKey<String>('profile_profile_nameText');

  /// User's email | Text | read | added 2026-12-01
  static const emailText = ValueKey<String>('profile_profile_emailText');

  /// "Messages" row | ProfileMenuTile | tap | added 2026-12-10
  static const messagesTile = ValueKey<String>('profile_profile_messagesTile');

  /// Unread chats count on "Messages" | ChatUnreadBadge | read | added 2026-12-10
  static const messagesUnreadBadge = ValueKey<String>(
    'profile_profile_messagesUnreadBadge',
  );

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

  /// "Disclaimer" row | ProfileMenuTile | tap | added 2026-12-12
  static const disclaimerTile = ValueKey<String>(
    'profile_profile_disclaimerTile',
  );

  /// "Terms and Conditions" row | ProfileMenuTile | tap | added 2026-12-12
  static const termsTile = ValueKey<String>(
    'profile_profile_termsTile',
  );

  /// "Privacy Policy" row | ProfileMenuTile | tap | added 2026-12-12
  static const privacyPolicyTile = ValueKey<String>(
    'profile_profile_privacyPolicyTile',
  );

  /// "Refund Policy" row | ProfileMenuTile | tap | added 2026-12-12
  static const refundPolicyTile = ValueKey<String>(
    'profile_profile_refundPolicyTile',
  );

  /// "Copyright" row | ProfileMenuTile | tap | added 2026-12-12
  static const copyrightTile = ValueKey<String>(
    'profile_profile_copyrightTile',
  );

  /// "Help" row | ProfileMenuTile | tap | added 2026-12-12
  static const helpTile = ValueKey<String>(
    'profile_profile_helpTile',
  );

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

  /// "Change" link in the email field (Edit Profile mode) | AppTextLink | tap | added 2026-12-02
  static const editProfileEmailChangeButton = ValueKey<String>(
    'profile_editProfile_emailChangeButton',
  );

  /// "Change" link in the phone field (Edit Profile mode) | AppTextLink | tap | added 2026-12-02
  static const editProfilePhoneChangeButton = ValueKey<String>(
    'profile_editProfile_phoneChangeButton',
  );

  // ── Screen: Change Contact Dialog | lib/features/profile/presentation/widgets/change_contact_dialog.dart
  // removed 2026-12-02: profile_changeContact_sheet (sheet became a dialog)
  /// Dialog root (change email / phone) | AppDialogFrame | wait | added 2026-12-02, renamed from profile_changeContact_sheet
  static const changeContactDialog = ValueKey<String>(
    'profile_changeContact_dialog',
  );

  /// Close (✕) button | AppCircleButton.close | tap | added 2026-12-02
  static const changeContactCloseButton = ValueKey<String>(
    'profile_changeContact_closeButton',
  );

  /// New email | EmailField | type | added 2026-12-02
  static const changeContactEmailField = ValueKey<String>(
    'profile_changeContact_emailField',
  );

  /// New phone number | PhoneField | type | added 2026-12-02
  static const changeContactPhoneField = ValueKey<String>(
    'profile_changeContact_phoneField',
  );

  // removed 2026-12-02: profile_changeContact_saveButton (email now sends a code too; the Send Code button covers both)

  /// "Send Code" (email / phone) | AppButton | tap | added 2026-12-02
  static const changeContactSendCodeButton = ValueKey<String>(
    'profile_changeContact_sendCodeButton',
  );

  /// Code sent to the new email / number | OtpField | type | added 2026-12-02
  static const changeContactOtpField = ValueKey<String>(
    'profile_changeContact_otpField',
  );

  /// "Verify" (saves the new email / number) | AppButton | tap | added 2026-12-02
  static const changeContactVerifyButton = ValueKey<String>(
    'profile_changeContact_verifyButton',
  );

  /// "Edit email" / "Edit number" (back to the value step) | AppTextLink | tap | added 2026-12-02
  static const changeContactEditNumberLink = ValueKey<String>(
    'profile_changeContact_editNumberLink',
  );

  // ── Screen: Change Password | lib/features/profile/presentation/screens/change_password_screen.dart
  /// Page root | Scaffold | wait | added 2026-12-02
  static const changePasswordPage = ValueKey<String>(
    'profile_changePassword_page',
  );

  /// Current password | PasswordField | type | added 2026-12-02
  static const changePasswordCurrentField = ValueKey<String>(
    'profile_changePassword_currentField',
  );

  /// Current password show / hide toggle | PressableContainer | tap | added 2026-12-02
  static const changePasswordCurrentToggle = ValueKey<String>(
    'profile_changePassword_currentToggle',
  );

  /// New password | PasswordField | type | added 2026-12-02
  static const changePasswordNewField = ValueKey<String>(
    'profile_changePassword_newField',
  );

  /// New password show / hide toggle | PressableContainer | tap | added 2026-12-02
  static const changePasswordNewToggle = ValueKey<String>(
    'profile_changePassword_newToggle',
  );

  /// Confirm new password | PasswordField | type | added 2026-12-02
  static const changePasswordConfirmField = ValueKey<String>(
    'profile_changePassword_confirmField',
  );

  /// Confirm new password show / hide toggle | PressableContainer | tap | added 2026-12-02
  static const changePasswordConfirmToggle = ValueKey<String>(
    'profile_changePassword_confirmToggle',
  );

  /// "Save Changes" | AppButton | tap | added 2026-12-02
  static const changePasswordSaveButton = ValueKey<String>(
    'profile_changePassword_saveButton',
  );

  // ── Screen: Payment | lib/features/profile/presentation/screens/payment_screen.dart
  /// Page root | Scaffold | wait | added 2026-12-02
  static const paymentPage = ValueKey<String>('profile_payment_page');

  /// "+" add card | AppCircleButton | tap | added 2026-12-02
  static const paymentAddButton = ValueKey<String>('profile_payment_addButton');

  /// "No saved cards" | AppEmptyState | read | added 2026-12-02
  static const paymentEmptyState = ValueKey<String>(
    'profile_payment_emptyState',
  );

  /// "Add your card" (empty state) | AppButton | tap | added 2026-12-02
  static const paymentEmptyAddButton = ValueKey<String>(
    'profile_payment_emptyAddButton',
  );

  /// Saved card row by card id | AppTile | read | added 2026-12-02
  static ValueKey<String> paymentCardTile(String id) =>
      ValueKey<String>('profile_payment_cardTile_$id');

  /// "Remove card" in a card's actions dialog by card id | AppButton | tap | added 2026-12-02
  static ValueKey<String> paymentCardDeleteButton(String id) =>
      ValueKey<String>('profile_payment_cardDeleteButton_$id');

  /// ⋮ on a saved card row (opens the card's actions dialog) by card id | PressableContainer | tap | added 2026-12-03
  static ValueKey<String> paymentCardMoreButton(String id) =>
      ValueKey<String>('profile_payment_cardMoreButton_$id');

  // removed 2026-12-03: common_actionSheet_page (card options moved to a dialog)

  /// "Set as default" in a card's actions dialog by card id | AppButton | tap | added 2026-12-03
  static ValueKey<String> paymentCardSetDefaultItem(String id) =>
      ValueKey<String>('profile_payment_cardSetDefaultItem_$id');

  /// "Default" badge on the default card row by card id | AppToneBadge | read | added 2026-12-03
  static ValueKey<String> paymentCardDefaultChip(String id) =>
      ValueKey<String>('profile_payment_cardDefaultChip_$id');

  // ── Screen: Card Details (add / view / edit) | lib/features/profile/presentation/screens/card_details_screen.dart
  /// Page root, add mode | Scaffold | wait | added 2026-12-02
  static const addCardPage = ValueKey<String>('profile_addCard_page');

  /// Page root, read-only mode | Scaffold | wait | added 2026-12-02
  static const cardDetailsPage = ValueKey<String>('profile_cardDetails_page');

  /// Page root, edit mode | Scaffold | wait | added 2026-12-02
  static const editCardPage = ValueKey<String>('profile_editCard_page');

  /// "Edit" action (read-only mode) | AppTextLink | tap | added 2026-12-02
  static const cardDetailsEditButton = ValueKey<String>(
    'profile_cardDetails_editButton',
  );

  /// Card number | CustomFormField | type | added 2026-12-02
  static const cardDetailsNumberField = ValueKey<String>(
    'profile_cardDetails_numberField',
  );

  /// Card holder name | CustomFormField | type | added 2026-12-02
  static const cardDetailsHolderNameField = ValueKey<String>(
    'profile_cardDetails_holderNameField',
  );

  /// Expiry date (MM-YYYY) | CustomFormField | type | added 2026-12-02
  static const cardDetailsExpiryField = ValueKey<String>(
    'profile_cardDetails_expiryField',
  );

  /// CVV | CustomFormField | type | added 2026-12-02
  static const cardDetailsCvvField = ValueKey<String>(
    'profile_cardDetails_cvvField',
  );

  /// "Add Account" (add mode) | AppButton | tap | added 2026-12-02
  static const addCardSubmitButton = ValueKey<String>(
    'profile_addCard_submitButton',
  );

  /// "Save Changes" (edit mode) | AppButton | tap | added 2026-12-02
  static const editCardSaveButton = ValueKey<String>(
    'profile_editCard_saveButton',
  );
}
