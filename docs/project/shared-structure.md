# Shared structure: customer and driver apps

Lux Enroute has two Flutter apps in `~/AndroidStudioProjects/LuxEnroute/`:

| App | Folder / package | ID prefix |
|---|---|---|
| Customer | `customer_lux_enroute` | `com.luxenroute.customer` namespace; dev `com.luxenroute.customer.dev`, staging/production `com.luxenroute.customer` (temporary; `com.cluxapp.app` before the Play Store release) / iOS `com.cluxapp.ios` |
| Driver | `driver_lux_enroute` | `com.luxenroute.driver` |

Both use the **same** structure, flavors and KB:
- Same `lib/` layout ([folder-structure.md](folder-structure.md)) and architecture rules.
- Same three flavors. IDs: `.dev` suffix for development, none for production. Staging: the customer app uses the production IDs (2026-12-15); the driver app still uses `.staging`.
- Same env mechanism, toolchain (AGP / Gradle / SDK 37) and `docs/project/rules.md` rules.
- Same `docs/` layout.

## Creating the driver app from this one

1. `flutter create --org com.luxenroute --project-name driver_lux_enroute --platforms android,ios driver_lux_enroute`
2. Copy `lib/`, `test/`, `env/.env.example`, `l10n.yaml`, `docs/`, `docs/project/rules.md`, `.vscode/`, `.idea/runConfigurations/`, `ios/scripts/` and the `pubspec.yaml` deps / `flutter:` / `flutter_gen:` sections.
3. Replace `package:customer_lux_enroute/` with `package:driver_lux_enroute/`, and `com.luxenroute.customer` with `com.luxenroute.driver` (Gradle namespace + applicationId, `MainActivity` package, iOS bundle IDs).
4. Apply the Android Gradle changes (flavors, compileSdk/targetSdk 37, AGP 9.3.1, Gradle 9.8.1) and the iOS configs/xcconfigs/schemes ([environments.md](environments.md)). Merge the env pre-action into the scheme's **existing** `<PreActions>` block.
5. Update the docs' app names and IDs.

## Keeping them in sync

A change to shared structure or conventions in one app (new `core/` folder, flavor change, new rule) gets mirrored in the other app, and both KBs are updated. Note it in [decisions.md](decisions.md).
