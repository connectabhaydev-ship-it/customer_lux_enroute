# Appium Key Mapping

Generated 2026-12-01 from the widget-keys classes in `lib/core/widget_keys/` by `tool/generate_key_mapping.py`. **Do not edit by hand**: change the keys file and re-run the script. Spreadsheet version: `docs/appium_keys_mapping.xlsx`.

**5 keys** · 0 of them are key builders that end with an id (shown as `<id>`).

## How to use

- Naming: `<feature>_<screen>_<element>` in lowerCamelCase parts, e.g. `auth_signIn_phoneField`.
- Find by key with the Appium Flutter integration driver: `{ using: 'key', value: 'auth_signIn_phoneField' }` (e.g. `driver.execute('flutter: waitForVisible', { locator: { using: 'key', value: '…' }, timeout: 10000 })`), or `find.byValueKey('…')` in Flutter tests.
- Dynamic keys end with an id from the data: a booking id, a vehicle id, a server field key, a date (`yyyy-MM-dd`) or a position (`0`, `1`, …).
- Shared keys (`common_*`) appear on many screens. When one may be on screen more than once (media ⋮ button, document “change” link, item rows), find it as a descendant of the keyed card or page.

## New keys

Keys added, renamed or removed after the first rollout (2026-12-01), newest first. New keys also appear in their normal screen table below.

No new keys yet.

## Common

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
| App name and flavor label | `Text` | read | `splash_splash_appNameText` | `SplashWidgetKeys.appNameText` |
