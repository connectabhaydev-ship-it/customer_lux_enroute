# Decision log

Newest first. One entry per decision: what, why, date.

## 2026-12-01 — Icons only from the developer

- **Rule:** never add icons (built-in `Icons` / `CupertinoIcons`, icon packages, downloaded or generated icon files, launcher icon). Every icon is provided by the developer as an asset and used through `Assets`. Missing icons get a `// TODO(icon)` placeholder and a request.
- **Enforced by `test/architecture/no_builtin_icons_test.dart`.**
- `UniversalImage`'s error fallback was a built-in broken-image icon. It is now a plain muted box, and callers can pass a provided icon through `errorWidget`.
- **`cupertino_icons` removed.** Nothing used it, and the rule bans it. `uses-material-design: true` stays because Flutter's own widgets (back button, etc.) need the Material icon font internally. That is framework UI, not icons we add.
- **Follow-up (driver app):** same rule and test.

## 2026-12-01 — Design stylesheet applied (colours, Poppins, typography, light theme)

- **Colour roles.** The stylesheet lists six colours with no roles, so the roles were assigned as follows:
  - black = primary (buttons, text), which suits a luxury brand;
  - green = success / "on";
  - yellow = warning / rating;
  - red = error;
  - white = background and surface;
  - light gray = muted surface.

  This mapping lives in one place (`AppLightTheme.colorScheme` and the semantic `AppColors`). If design wants green as the brand colour, change `primary` there.
- **No invented colours.** Outlines and dividers are black at the M3 opacities (38 % / 12 %). `surfaceTint` is transparent, so white surfaces stay white (M3 would otherwise tint them).
- **Typography → M3 roles.** Heading 1 → `headlineLarge`, Heading 2 → `headlineSmall`, Large Text → `titleLarge`/`titleMedium`, Body → `bodyMedium`/`bodyLarge`, Small Text → `labelLarge`. Letter spacing is 0, since the stylesheet sets no tracking and M3's defaults would add some. Line height uses Poppins' own metrics.
- **"Small Text" is 14 px / 500, the same size as Body.** Kept as specified, because it matches M3 `labelLarge` (the button/label style) exactly. If design meant a smaller caption (e.g. 12 px), change `AppTextStyles.smallText` and map it to `bodySmall`/`labelMedium`.
- **Fonts are bundled, not loaded with `google_fonts`.** That avoids a runtime download, works offline, and needs no extra package. Weights 400/500/600 come from the stylesheet. 700 is added so bold text isn't synthesized. Source: the google/fonts repository (OFL; licence in `assets/fonts/poppins/OFL.txt`).
- **Light-only.** No dark palette exists, so `AppDarkTheme.theme` is null and MaterialApp uses the light theme in dark mode. `ThemeCubit` stays, ready for when dark mode is designed.
- **Component themes:**
  - app bar: flat white, Large Text title;
  - buttons: black pill, 48 dp minimum, Small Text;
  - inputs: filled light gray, black focus ring, red error;
  - card, dialog and bottom sheet: white, with token radii;
  - switch: green when on;
  - tabs;
  - divider.
- **Follow-up (driver app):** same stylesheet, if the driver app shares the brand.

## 2026-12-01 — Layout design tokens (Material 3)

Requested by the developer: every common token except colours, fonts and text styles.

- **Values come from Material 3, not pcs.** pcs's tokens belonged to its own design ("Sovereign Heritage", green-tinted shadows). M3 is the industry standard, and it is what Flutter's widgets already use, so tokens and default component styling agree.
- **Tokens:**
  - `AppSpacing`: 4 dp grid. `smd` (12) and `mlg` (20) fill pcs's gaps without renaming its familiar `sm 8 / md 16 / lg 24`.
  - `AppRadius`: M3 shape scale, with xl = 28.
  - `AppElevation`: M3 levels 0–5 plus a theme-coloured `shadows()` helper. No colour is hard-coded.
  - New: `AppSizes` (48 dp touch target, icon / avatar / component sizes, borders), `AppMotion` (aliases of Flutter's `Durations` / `Easing`), `AppOpacity` (M3 state layers) and `AppBreakpoints` (M3 window size classes, with `context.windowSizeClass`).
- **Semantic tokens** (`AppRadius.button`, `AppElevation.card` …) use the M3 component defaults. When the design arrives, change the mapping in the token file, not at call sites.
- The docs/project/rules.md rule changed from "don't invent spacing" to "use a token, never a raw value". Colours, fonts and text styles stay manual.
- **Follow-up (driver app):** same token files.

## 2026-12-01 — `AppUrls` → `ApiEndpoints`

- Renamed to `ApiEndpoints` and moved to `core/network/constants/api_endpoints.dart`, next to `network_constants`. Only the network layer and remote data sources use it, the common name for a class of API paths. `AppEndpoints` would be ambiguous, since it could mean deep links or app routes.
- **The base URL was moved out.** It's environment config, so `DioApiService` now reads it straight from `EnvironmentConfig.instance.apiBaseUrl`. `ApiEndpoints` holds only relative paths.
- **Follow-up (driver app):** same rename.

## 2026-12-01 — No `setState`

- **Rule:** `setState` is never used. Shared or loaded state goes in a Cubit/Bloc. Purely visual widget-local state uses `ValueNotifier` + `ValueListenableBuilder`. This keeps all logic in testable blocs, keeps rebuilds scoped, and gives one obvious place for every piece of state.
- `StatefulWidget` stays allowed for controller and animation lifecycles. Banning it would force workarounds for things like disposing a `TextEditingController`.
- **Enforced by `test/architecture/no_set_state_test.dart`.** Architecture tests share `test/support/source_rules.dart`.
- **Follow-up (driver app):** same rule and test.

## 2026-12-01 — Interceptor chain and a single logging service

- **Interceptors split by concern.** Connectivity, auth token, unauthorized (refresh + retry), logging. `DioApiService` takes them as a list, and DI composes the chain. Each one can be added, reordered or tested on its own, without touching the transport.
- **401 → refresh once, then retry.** `UnauthorizedInterceptor` is a plain `Interceptor` with a shared in-flight `Future`, not a `QueuedInterceptor`. With a queued interceptor, a retry that 401s again would wait behind its own handler and deadlock. Retried requests are marked in `extra`, so a second 401 signs out instead of looping.
- **`BaseAuthService.refreshToken()`** was added to the contract. If the backend has no refresh endpoint, it returns false.
- **`AppLogger` static facade + pluggable `BaseLoggerService` backends.** It's static so it works before DI and in error zones. Backends let a crash reporter be added later without changing any call sites. Console output is silent in release.
- **Rule enforced by a test**, not just documented. `no_raw_logging_test.dart` scans `lib/` for `print`, `debugPrint`, `dart:developer` and `package:logger`.
- **Follow-up (driver app):** same interceptors, logger service, rule and architecture test.

## 2026-12-01 — Generic `core/` code ported from `pcs`

Requested by the developer: copy everything in `pcs/lib/core` that isn't project-specific. This overrides the "stubs are filled manually" default for these files only.

- **Ported:** network layer, storage / internet / permission / toast-alert services, the auth and dialog **contracts**, theme and locale cubits, pagination model, extensions, infinite-scroll mixin, date/enum/svg/ui utils, validators, `CommonDivider`, `PressableContainer`, `UniversalImage`. The cubits are now provided in `app.dart`, and the services are registered in DI.
- **Not ported:**
  - Design tokens, themes and every token-styled widget (button, fields, app bars, dialogs …). Design values are set manually.
  - pcs domain code: enums, `AuthService`, router, nav bar, notifications.
  - `url_launcher` / `file_picker` / `download` utils. The packages aren't installed, and pcs had them commented out.
- **Fixed while porting:**
  - pcs's custom `FormatException` shadowed `dart:core`. It is now `DataFormatException`.
  - The 401 interceptor never called `handler.next`, so the caller's future never completed. Now it does.
  - The toast service had the error and success colours swapped. It now uses toastification's type styles.
  - Bearer tokens were logged. They are now redacted.
  - pcs had hard-coded English error strings. They are now in the ARB (`kError*`).
  - `PressableContainer` never reset its pressed flag.
  - `ThemeCubit` persisted the enum index. It now persists the name.
  - `InternetService` didn't check connectivity at startup. It now does.
- **`BaseAuthService` is a minimal contract** (`init`, `isAuthenticated`, `token`, `clearSession`). pcs's version imported the login entity from a feature, which breaks the core→features rule.
- **`appL10n`** gives validators and the network layer localized strings without a `BuildContext`, so they can be unit-tested.
- **Follow-up (driver app):** port the same files to `driver_lux_enroute`.

## 2026-12-01 — Structure review against the `pcs` reference

- **Layout unchanged.** `lib/core/` and the feature layout already match the `pcs` template. Env is intentionally different (flavors + `envied`, see below).
- **Stricter analysis.** `strict-casts`, `strict-inference` and `strict-raw-types` are on, plus extra lints (relative imports, single quotes, const/final, `unawaited_futures`, `close_sinks` …). Generated code is excluded so it never blocks `flutter analyze`. Catching these at the stub stage costs nothing; adding them later means mass rewrites.
- **Barrels completed.** Added `core/global/global.dart`, `core/localization/localization.dart` and `navigation_args/navigation_args.dart`, and added navigation_service to `services.dart`. `router.dart` stays out of the barrel because it imports feature screens, and `core/` must not depend on `features/`.
- **pubspec tidied.** Removed the `flutter create` boilerplate comments and grouped the dependencies by concern. Versions and the lockfile are unchanged.
- **Follow-up (driver app):** apply the same `analysis_options.yaml`, barrels and pubspec grouping to `driver_lux_enroute` once it is created.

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
