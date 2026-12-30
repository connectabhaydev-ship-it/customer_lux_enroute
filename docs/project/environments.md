# Environments and flavors

## Flavors and IDs

| Flavor | Android applicationId / iOS bundle ID | App name (from env) | Entry point | Env file |
|---|---|---|---|---|
| development | `com.luxenroute.customer.dev` | `Lux Enroute Dev` | `lib/main_development.dart` | `env/.env.development` |
| staging | Same as production (one store app) | `Lux Enroute Stg` | `lib/main_staging.dart` | `env/.env.staging` |
| production | Android `com.luxenroute.customer` (temporary) · iOS `com.cluxapp.ios` | `Lux Enroute` | `lib/main_production.dart` | `env/.env.production` |

Development and staging show a corner **banner** (`DEV` / `STAGING`, yellow, bottom-right; `AppEnvironment.bannerLabel`, `lib/app/flavor_banner.dart`). Production shows none, and Flutter's DEBUG banner is disabled.

Run and build with `tool/run.sh` / `tool/build_flavor.sh` (they check the env file and regenerate env classes first). See README §4–5.

Development is `com.luxenroute.customer.dev`. Staging and production use iOS `com.cluxapp.ios` (the live App Store app: Apple ID `6454791295`, SKU `LuxEnroute`) and, for now, Android `com.luxenroute.customer`. The driver app uses `com.luxenroute.driver`.

**TODO before the Play Store release (Android):** the live Play app is `com.cluxapp.app`, and Play only accepts an update with that ID.
1. Set staging and production to `com.cluxapp.app` in `appFlavors` (`android/app/build.gradle.kts`).
2. Add an Android app `com.cluxapp.app` in Firebase and replace both `google-services.json` files (staging, production).
3. Allow the package and signing SHA-1 on the Android Maps key; check the Google OAuth client and the package in the backend's Apple callback.

**Staging shares the production IDs**: it is the test build for TestFlight, on the dev server for now. Installing one replaces the other (development installs beside them), and uploads of both need a build number not used before. Never submit a staging build for App Store review.

## How values flow

```
env/.env.<flavor>
 ├─ envied (build_runner) ──▶ lib/config/env/env_<flavor>.g.dart ──▶ EnvironmentConfig.instance (Dart)
 ├─ android/app/build.gradle.kts reads the file ──▶ resValue / manifestPlaceholders (Android)
 └─ ios/scripts/write_dart_defines_xcconfig.sh (scheme pre-action) ──▶ ios/Flutter/DartDefines.xcconfig ──▶ Info.plist $(KEY)
```

- Only `env/.env.example` is committed. `env/.env.*`, `*.g.dart` under `lib/config/env/` and `ios/Flutter/DartDefines.xcconfig` are git-ignored.
- Dart reads values only through `EnvironmentConfig.instance` (`lib/config/env/environment_config.dart`).
- `bootstrap()` throws at startup if the native flavor and the Dart entry point don't match.

## Current keys

| Key | Dart | Android | iOS |
|---|---|---|---|
| `FLAVOR` | — (checks) | dart-define match | dart-define match |
| `APP_NAME` | `EnvironmentConfig.appName` | `@string/app_name` (resValue) | `CFBundleDisplayName = $(APP_NAME)` |
| `API_BASE_URL` | `EnvironmentConfig.apiBaseUrl` → Dio `baseUrl` (set in `DioApiService`) | — | — |
| `GOOGLE_MAPS_API_KEY_ANDROID` | `EnvironmentConfig.googleMapsApiKey` on Android → `GoogleMapsService` (Geocoding, Places (New), Routes; masked in logs) | `manifestPlaceholders["googleMapsApiKey"]` → `com.google.android.geo.API_KEY` meta-data | — |
| `GOOGLE_MAPS_API_KEY_IOS` | `EnvironmentConfig.googleMapsApiKey` on iOS → `GoogleMapsService` | — | `NATIVE_KEYS` → `GMSApiKey = $(GOOGLE_MAPS_API_KEY_IOS)` in Info.plist → `GMSServices.provideAPIKey` in `AppDelegate` |
| `STRIPE_PUBLISHABLE_KEY` | `EnvironmentConfig.stripePublishableKey` → `StripeCardTokenService` (set on first card add, not at startup) | — | — |
| `MQTT_HOST`, `MQTT_PORT` (default 1883), `MQTT_USE_TLS` | `EnvironmentConfig.mqttHost` / `mqttPort` / `mqttUseTls` → `RealtimeConfig` → `MqttRealtimeService` (ride tracking). Empty host = realtime off | — | — |
| `MQTT_USERNAME`, `MQTT_PASSWORD` | The broker login shared by every client (from the backend team); never logged | — | — |
| `MQTT_TOPIC_ENV` | The server's `environment` (`dev` …): topics are `lux/{env}/…`. Empty = realtime off | — | — |
| `APP_STORE_ID` | `EnvironmentConfig.appStoreId` → `AppUpdateGate`: iOS "Update Now" opens `apps.apple.com/app/id<ID>` (Android uses the package name). Empty = no iOS link | — | — |
| `SUPPORT_PHONE` | `EnvironmentConfig.supportPhone` → Pickup Date "too soon" dialog's Call button (`tel:`). Empty = no Call button | — | — |
| `GOOGLE_SERVER_CLIENT_ID` | `EnvironmentConfig.googleServerClientId` → `NativeSocialAuthService` (Google sign-in on Android; web OAuth client). Empty = Google off on Android | — | — |
| `GOOGLE_IOS_CLIENT_ID` | `EnvironmentConfig.googleIosClientId` → `NativeSocialAuthService`. Empty = Google off on iOS | — | `NATIVE_KEYS` → `GIDClientID` in Info.plist |
| `GOOGLE_IOS_REVERSED_CLIENT_ID` | — | — | `NATIVE_KEYS` only. Not in Info.plist while social login is off; restore `CFBundleURLTypes` at launch (`social-login-setup.md`) |
| `APPLE_SERVICE_ID` / `APPLE_REDIRECT_URI` | `EnvironmentConfig.appleServiceId` / `appleRedirectUri` → Apple sign-in web flow on Android. Empty = Apple off on Android (iOS needs neither) | `SignInWithAppleCallback` activity in the manifest | — |

## Android

`android/app/build.gradle.kts`:
- `appFlavors` maps flavor → full `applicationId` (`com.luxenroute.customer.dev`; `com.luxenroute.customer` for staging and production until the Play Store release).
- `readEnvFile(flavor)` parses `../env/.env.<flavor>`; dart-defines override it when their `FLAVOR` matches.
- `resValue("string", "app_name", …)`. `AndroidManifest.xml` uses `android:label="@string/app_name"`.
- `manifestPlaceholders["googleMapsApiKey"]` from `GOOGLE_MAPS_API_KEY_ANDROID` (Maps SDK meta-data in `AndroidManifest.xml`).
- Namespace and `MainActivity` package: `com.luxenroute.customer` (independent of the application ID).
- Firebase: one `google-services.json` per flavor in `android/app/src/<flavor>/` (read by the Google services Gradle plugin). All are in one Firebase project (`lux-enroute-d4397`); staging holds a copy of the production file (same ID): replace both together.

## iOS

- Build configurations: `Debug|Release|Profile-<flavor>` (9), plus the original `Debug/Release/Profile`. Created with the `xcodeproj` gem.
- One xcconfig per configuration in `ios/Flutter/` (e.g. `Debug-staging.xcconfig`):
  ```
  #include "Generated.xcconfig"
  FLUTTER_TARGET = lib/main_staging.dart   // this flavor's entry point
  APP_NAME = Lux Enroute          // fallback
  #include? "DartDefines.xcconfig"
  ```
- `FLUTTER_TARGET` must stay after the `Generated.xcconfig` include: Flutter resets that file to `lib/main.dart` (which doesn't exist) whenever it runs without `-t`, e.g. `flutter pub get`, and Product → Archive would then fail.
- Xcode doesn't regenerate the env classes. After changing `env/.env.<flavor>`, run `dart run build_runner build --delete-conflicting-outputs` before archiving.
- `PRODUCT_BUNDLE_IDENTIFIER` is set per configuration (Runner + `RunnerTests`).
- Shared schemes `development`, `staging`, `production` (`ios/Runner.xcodeproj/xcshareddata/xcschemes/`). Each has a Build pre-action that runs `ios/scripts/write_dart_defines_xcconfig.sh` (Provide build settings from: Runner).
- No CocoaPods: plugins build through Swift Package Manager; there is no Podfile and no Pods include in the xcconfigs. If a plugin ever forces CocoaPods back, add the Pods includes and the nine `'<Mode>-<flavor>' => :debug/:release` entries to the generated Podfile's `project 'Runner', {…}` block.
- Firebase: one `GoogleService-Info.plist` per flavor in `ios/config/<flavor>/`, copied into the app by the Runner build phase "Copy GoogleService-Info.plist" (`ios/scripts/copy_google_service_info.sh`, flavor from `${CONFIGURATION#*-}`). A missing file is a build warning and push stays off. Staging holds a copy of the production file (same ID): replace both together. The Push Notifications capability is on for every flavor (`aps-environment` in `ios/Runner/Runner.entitlements`; `development` there, Xcode switches it to `production` when exporting for TestFlight / App Store). The APNs key is uploaded to the Firebase project.

## Adding a new env key (checklist)

1. Add it to `env/.env.example` (placeholder) and every `env/.env.<flavor>`.
2. `EnvKeys` + a getter on `EnvValues`.
3. `@EnviedField` + override in `EnvDevelopment`, `EnvStaging`, `EnvProduction`.
4. A getter on `EnvironmentConfig`.
5. Native only: read it in `build.gradle.kts` (`resValue` / `manifestPlaceholders`) and add it to `NATIVE_KEYS` in the iOS script (and a fallback in the xcconfigs if needed).
6. `dart run build_runner build --delete-conflicting-outputs`.
7. Update the **Current keys** table above.

## Adding a new flavor

Add it to `AppEnvironment`, add a `main_<flavor>.dart`, `env_<flavor>.dart` and `env/.env.<flavor>`, add it to `appFlavors` in Gradle, then create the three iOS configs, xcconfigs and scheme. Update this doc.
