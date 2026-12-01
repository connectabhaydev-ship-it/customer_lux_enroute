# Decision log

Newest first. One entry per decision: what, why, date.

## 2026-12-01 — Project setup (`feature/2026-12-01-project-setup`)

- **Three flavors** (`development`, `staging`, `production`) with IDs `com.luxenroute.customer{.dev,.staging,}`. Customer prefix because the driver app shares the org (`com.luxenroute.driver…`).
- **env via `envied`**, not `flutter_dotenv`. Follows the flavor guide, which supersedes the env section of the structure template. Values are obfuscated at build time and secrets are git-ignored.
- **Structure only, stub files.** Design tokens, themes, services, network and widgets are empty stubs, filled in manually. Only the wiring needed to run (bootstrap, DI, router, navigation service, bloc observer, splash) is implemented.
- **compileSdk / targetSdk 37** (highest installed). `permission_handler` 13.x requires compileSdk ≥ 37.
- **AGP 9.2.1 + Gradle 9.8.1** (template had 9.1.0 / 9.3.1). AGP 9.1 doesn't officially support SDK 37; 9.2.1 needs Gradle ≥ 9.4.1.
- **iOS uses Swift Package Manager** (Flutter 3.47 default), so there is no Podfile. The xcconfigs still `#include?` the Pods files so CocoaPods would work if it comes back.
- **iOS env pre-action is merged into the scheme's existing `<PreActions>`**. A second `<PreActions>` block is silently ignored by Xcode, so `DartDefines.xcconfig` was never written.
- **`flutter_gen` output** is `lib/generated/assets.gen.dart` (current flutter_gen naming; the template said `assets.dart`).
- **Firebase deferred** until a Firebase project exists per flavor.
