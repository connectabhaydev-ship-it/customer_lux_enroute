# Lux Enroute customer app: working rules

Customer app of Lux Enroute. The driver app (`../driver_lux_enroute`) shares the same structure, flavors and rules. The knowledge base is in `docs/` (start at `docs/README.md`).

## Knowledge base (KB) — always maintain it
- Read the relevant KB docs before changing structure, flavors, env, dependencies or conventions.
- Every change that affects any of these updates the matching doc **in the same commit**:
  - folders / new feature → `docs/project/folder-structure.md`
  - flavors, IDs, env keys → `docs/project/environments.md`
  - packages / toolchain versions → `docs/project/dependencies.md`, `docs/project/setup.md`
  - architecture / naming conventions → `docs/architecture/clean-architecture.md`
  - any non-obvious choice → a dated entry in `docs/project/decisions.md`
- Update the `Last updated` date and the Status table in `docs/README.md` when they change.
- New feature: write `docs/plans/<feature>_plan.md` from `docs/templates/plan-template.md` first; implement only after it's approved.
- Never leave the KB describing something the code no longer does.

## Shared structure with the driver app
- Customer and driver use the same `lib/` layout, flavors, toolchain and rules (`docs/project/shared-structure.md`).
- A change to shared structure or conventions here is mirrored in the driver app (and its KB), or listed as a follow-up in `docs/project/decisions.md`.

## Structure
- Follow `docs/project/folder-structure.md` exactly. Feature code lives in `lib/features/<feature>/{data,domain,presentation}` plus `inject_<feature>.dart`.
- Layering: Screen → Bloc → UseCase → Repository → DataSource → ApiService (`docs/architecture/clean-architecture.md`).
- Every `core/` subfolder has a barrel (`<folder>.dart`); add new files to it.
- Colours, font and text styles come from the design stylesheet (`AppColors`, `AppFonts`, `AppTextStyles`, mapped into `AppLightTheme`). Never add a colour or text style that isn't in the stylesheet; derive from the palette with `AppOpacity` if needed. In widgets, read them from the theme (`context.colors`, `context.text`), never `Color(0x…)` or a raw `TextStyle`.
- Dark mode is not designed yet. Don't invent a dark palette.
- **Never add icons yourself.** No `Icons.*`, no `CupertinoIcons.*`, no icon packages, no downloaded or generated icon files (app launcher icon included). The developer provides every icon as an asset (`assets/svgs/`, `assets/images/`), used through the generated `Assets` class. If a screen needs an icon that hasn't been provided, leave a clearly marked `// TODO(icon): <name>` placeholder and ask for it. `test/architecture/no_builtin_icons_test.dart` enforces this.
- Remaining stub files in `core/` (styled widgets, notification service …) are filled in manually. Do not implement a stub unless asked.
- Layout tokens are defined (Material 3): `AppSpacing`, `AppRadius`, `AppElevation`, `AppSizes`, `AppMotion`, `AppOpacity`, `AppBreakpoints`. Never hard-code a spacing, radius, size, duration or opacity in UI; use a token. If none fits, add one to the token file rather than using a raw number.

## Flavors and env
- Three flavors: `development`, `staging`, `production`. IDs: `com.luxenroute.customer.dev`, `.staging`, and `com.luxenroute.customer`.
- Always run and build with all three flags for the same flavor: `--flavor <f> -t lib/main_<f>.dart --dart-define-from-file=env/.env.<f>`.
- Every URL, key or secret lives in `env/.env.<flavor>` only and is read through `EnvironmentConfig.instance`. Never hard-code one in Dart, Gradle, xcconfig, `Info.plist` or `AndroidManifest`.
- New key: follow the checklist in `docs/project/environments.md`; add it to `env/.env.example` with a placeholder value only.
- Never commit `env/.env.<flavor>` files and never print key values.
- Startup code goes in `lib/app/bootstrap.dart`, never in the `main_<flavor>.dart` entry points.

## State management
- Never use `setState`. Screen and feature state lives in a Cubit/Bloc. Purely visual, widget-local state (password visibility, a tab index nothing else reads) uses `ValueNotifier` + `ValueListenableBuilder`.
- `StatefulWidget` is still allowed for owning and disposing controllers, focus nodes and animations.
- `test/architecture/no_set_state_test.dart` fails the build if `setState` appears in `lib/`.

## Logging
- All logging goes through `AppLogger` (`core/services/logger_service/`): `AppLogger.debug/info/warning/error(msg, tag:, error:, stackTrace:)`.
- Never use `print`, `debugPrint`, `dart:developer` `log` or `package:logger` directly. `test/architecture/no_raw_logging_test.dart` fails the build if you do.
- Never log secrets (tokens, passwords, OTPs). `LoggingInterceptor` masks them in HTTP logs.

## Dependencies and toolchain
- Use the latest package versions: `flutter pub add <pkg>`, then `flutter pub outdated --no-transitive`. Record anything held back in `docs/project/dependencies.md`.
- Android compiles and targets the highest installed SDK (currently 37). Keep AGP/Gradle versions that officially support it; don't suppress SDK warnings.
- Before using a package, read its pub.dev README (native setup) and check the API in `~/.pub-cache/hosted/pub.dev/<package>-<version>/`.

## Git
- Branches: `feature/YYYY-MM-DD-<name>`, `fix/YYYY-MM-DD-<name>`, branched from `main`.

## Done check
- `flutter analyze` has no issues and `flutter test` passes.
- After env or asset changes: `dart run build_runner build --delete-conflicting-outputs`.
- KB updated (see above).
