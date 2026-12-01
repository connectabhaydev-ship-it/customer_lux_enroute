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
- Stub files in `core/` (design tokens, themes, services, network, widgets) are filled in **manually by the developer**. Do not invent colours, fonts, spacing or other design values, and do not implement a stub unless asked.

## Flavors and env
- Three flavors: `development`, `staging`, `production`. IDs: `com.luxenroute.customer.dev`, `.staging`, and `com.luxenroute.customer`.
- Always run and build with all three flags for the same flavor: `--flavor <f> -t lib/main_<f>.dart --dart-define-from-file=env/.env.<f>`.
- Every URL, key or secret lives in `env/.env.<flavor>` only and is read through `EnvironmentConfig.instance`. Never hard-code one in Dart, Gradle, xcconfig, `Info.plist` or `AndroidManifest`.
- New key: follow the checklist in `docs/project/environments.md`; add it to `env/.env.example` with a placeholder value only.
- Never commit `env/.env.<flavor>` files and never print key values.
- Startup code goes in `lib/app/bootstrap.dart`, never in the `main_<flavor>.dart` entry points.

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
