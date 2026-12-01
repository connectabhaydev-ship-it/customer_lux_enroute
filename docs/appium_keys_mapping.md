# Appium Key Mapping

Generated 2026-12-01 from the widget-keys classes in `lib/core/widget_keys/` by `tool/generate_key_mapping.py`. **Do not edit by hand**: change the keys file and re-run the script. Spreadsheet version: `docs/appium_keys_mapping.xlsx`.

**16 keys** · 2 of them are key builders that end with an id (shown as `<id>`).

## How to use

- Naming: `<feature>_<screen>_<element>` in lowerCamelCase parts, e.g. `auth_signIn_phoneField`.
- Find by key with the Appium Flutter integration driver: `{ using: 'key', value: 'auth_signIn_phoneField' }` (e.g. `driver.execute('flutter: waitForVisible', { locator: { using: 'key', value: '…' }, timeout: 10000 })`), or `find.byValueKey('…')` in Flutter tests.
- Dynamic keys end with an id from the data: a booking id, a vehicle id, a server field key, a date (`yyyy-MM-dd`) or a position (`0`, `1`, …).
- Shared keys (`common_*`) appear on many screens. When one may be on screen more than once (media ⋮ button, document “change” link, item rows), find it as a descendant of the keyed card or page.

## New keys

Keys added, renamed or removed after the first rollout (2026-12-01), newest first. New keys also appear in their normal screen table below.

No new keys yet.

## Common

### Avatar

`lib/core/widgets/avatar/app_avatar.dart`

| Widget (element) | Type | Action | Key | Dart |
|---|---|---|---|---|
| Edit-photo badge | `PressableContainer` | tap | `common_avatar_editButton` | `CommonWidgetKeys.avatarEditButton` |

### Shared buttons

`lib/core/widgets/buttons/app_circle_button.dart`

| Widget (element) | Type | Action | Key | Dart |
|---|---|---|---|---|
| Back button (default; a screen with two passes its own) | `AppCircleButton.back` | tap | `common_shared_backButton` | `CommonWidgetKeys.backButton` |
| Close (✕) button of dialogs and sheets | `AppCircleButton.close` | tap | `common_shared_closeButton` | `CommonWidgetKeys.closeButton` |

### Confirmation dialog

`lib/core/widgets/dialogs/app_dialog.dart`

| Widget (element) | Type | Action | Key | Dart |
|---|---|---|---|---|
| Dialog card root | `AppDialog` | wait | `common_dialog_page` | `CommonWidgetKeys.dialog` |
| Title | `Text` | read | `common_dialog_titleText` | `CommonWidgetKeys.dialogTitle` |
| Main action ("Yes, Cancel", "Logout") | `AppButton` | tap | `common_dialog_confirmButton` | `CommonWidgetKeys.dialogConfirmButton` |
| Secondary text action ("Cancel") | `PressableContainer` | tap | `common_dialog_cancelButton` | `CommonWidgetKeys.dialogCancelButton` |

### Bottom navigation

`lib/core/widgets/bottom_nav_bar/app_bottom_nav_bar.dart`

| Widget (element) | Type | Action | Key | Dart |
|---|---|---|---|---|
| Tab by id ("home", "tripHistory", "profile") | `AppBottomNavBar` | tap | `common_bottomNav_tab_<id>` | `CommonWidgetKeys.bottomNavTab(String id)` |

### Segmented control

`lib/core/widgets/segmented/app_segmented_control.dart`

| Widget (element) | Type | Action | Key | Dart |
|---|---|---|---|---|
| One option ("Upcoming", "Past", "Pickup / Drop Off") by its id | `AppSegmentedControl` | tap | `common_segmentedControl_option_<id>` | `CommonWidgetKeys.segment(String id)` |

### Resend code timer

`lib/core/widgets/otp_fields/resend_code_timer.dart`

| Widget (element) | Type | Action | Key | Dart |
|---|---|---|---|---|
| Countdown text ("Resend code in 00:30") | `Text` | read | `common_resendTimer_countdownText` | `CommonWidgetKeys.resendCountdown` |
| "Resend code" link after the countdown | `AppTextLink` | tap | `common_resendTimer_resendButton` | `CommonWidgetKeys.resendCodeButton` |

### Password field

`lib/core/widgets/text_fields/password_field.dart`

| Widget (element) | Type | Action | Key | Dart |
|---|---|---|---|---|
| Show / hide password toggle | `PressableContainer` | tap | `common_passwordField_visibilityToggle` | `CommonWidgetKeys.passwordVisibilityToggle` |

### OTP field

`lib/core/widgets/otp_fields/otp_field.dart`

| Widget (element) | Type | Action | Key | Dart |
|---|---|---|---|---|
| Whole OTP input (type the full code) | `TextField` | type | `common_otpField_input` | `CommonWidgetKeys.otpInput` |

### Flavor banner (DEV / STAGING, every screen)

`lib/app/flavor_banner.dart`

| Widget (element) | Type | Action | Key | Dart |
|---|---|---|---|---|
| Flavor ribbon, top-right | `Banner` | read | `common_shared_flavorBanner` | `CommonWidgetKeys.flavorBanner` |

## Splash

### Splash

`lib/features/splash/presentation/screens/splash_screen.dart`

| Widget (element) | Type | Action | Key | Dart |
|---|---|---|---|---|
| Page root | `Scaffold` | wait | `splash_splash_page` | `SplashWidgetKeys.page` |
| Logo, read by screen readers as the app name | `Semantics` | read | `splash_splash_appNameText` | `SplashWidgetKeys.appNameText` |
