# Folder structure

Source templates: `PROJECT_STRUCTURE.md` (Clean Architecture + BLoC) and `env_flavor_setup_guide.md` (flavors). Where they conflict, the **flavor guide wins** on env/config: `envied` + `env/` + `main_<flavor>.dart` replaces `flutter_dotenv` + root `.env.*` + `main.dart`.

Files under `core/` are **stubs** (empty classes with a one-line purpose comment). Contents are added manually; keep the file and class names.

## Root

```
customer_lux_enroute/
├── android/                 # Flavors in app/build.gradle.kts (see environments.md)
├── ios/
│   ├── Flutter/             # {Debug,Release,Profile}-{flavor}.xcconfig
│   └── scripts/             # write_dart_defines_xcconfig.sh (scheme pre-action)
├── assets/
│   ├── fonts/               # one subfolder per family
│   ├── ic_launcher/
│   ├── images/
│   ├── lottie/
│   └── svgs/
├── docs/                    # Knowledge base (this folder)
├── env/
│   ├── .env.example         # committed
│   └── .env.{development,staging,production}   # git-ignored
├── lib/
├── test/
│   └── support/             # FakeEnvValues and other test doubles
├── .idea/runConfigurations/ # Android Studio run configs per flavor (committed)
├── .vscode/launch.json      # VS Code run configs per flavor
├── docs/project/rules.md                # Working rules
├── l10n.yaml
└── pubspec.yaml             # flutter_gen config lives here
```

## `lib/`

```
lib/
├── main_development.dart     # bootstrap(AppEnvironment.development, EnvDevelopment())
├── main_staging.dart
├── main_production.dart
├── app/
│   ├── bootstrap.dart        # flavor check, EnvironmentConfig, BlocObserver, HydratedStorage, DI, runApp
│   └── app.dart              # MaterialApp.router (themes, l10n, router)
├── config/env/               # AppEnvironment, EnvKeys, EnvValues, Env<Flavor>, EnvironmentConfig, env.dart barrel
├── injection_container.dart  # getIt + ServiceLocator.setup() + service shortcuts
├── generated/
│   └── assets.gen.dart       # flutter_gen output — DO NOT EDIT
├── core/
└── features/
```

## `lib/core/`

```
core/
├── constants/          constants.dart (barrel), app_constants, app_strings, app_urls (baseUrl from env), key_constants
├── design_system/      design_system.dart (barrel)
│   ├── tokens/         app_colors, app_text_styles, app_fonts, app_spacing, app_radius, app_elevation
│   └── theme/          app_light_theme, app_dark_theme
│       └── component_themes/   custom_app_bar_theme, custom_input_decoration_theme, custom_dialog_theme,
│                               custom_switch_theme, custom_tab_bar_theme
├── enums/              one enum per file + enums.dart barrel
├── extensions/         context_, map_, num_, widget_extensions + extensions.dart barrel
├── global/
│   ├── cubits/         theme_cubit, locale_cubit
│   ├── states/         locale_state
│   ├── models/         pagination_model
│   └── observer/       bloc_observer (AppBlocObserver — implemented)
├── localization/
│   ├── app_locale.dart
│   └── l10n/           app_en.arb (+ generated app_localizations*.dart)
├── mixins/             mixins.dart barrel
├── network/            network.dart barrel
│   ├── api_response/   api_response (ApiStatus + ApiResponse<T>)
│   ├── app_exception/  app_exceptions
│   ├── constants/      network_constants
│   └── dio/            api_service (abstract), dio_api_service
├── services/           services.dart barrel
│   ├── alert_service/  base_alert_service
│   ├── auth_service/   base_auth_service
│   ├── dialog_service/ base_dialog_service
│   ├── navigation_service/
│   │   ├── navigation_service.dart   # BaseNavigationService + global navigatorKey (implemented)
│   │   ├── router.dart               # GoRouter + appRoute() helper (implemented)
│   │   ├── bottom_nav_bar_wrapper.dart
│   │   └── navigation_args/          # typed `extra` args
│   ├── notification_service/  model/, navigator/, service/ (after Firebase)
│   ├── storage_service, internet_service, permission_service, file_picker_service, download_service
├── utils/              date_time_utils, ui_utils, url_launcher_utils + utils.dart barrel
├── validators/         app_validators + validators.dart barrel
└── widgets/            widgets.dart barrel
    ├── app_bars/ bottom_nav_bar/ bottom_sheets/ buttons/ checkboxes/ dialogs/
    ├── dropdowns/ otp_fields/ pull_to_refresh/ radio_buttons/ text_fields/
    └── *.dart          single-file widgets (app_loading_indicator …)
```

**Barrels:** every `core/` subfolder exposes one `<folder>.dart` exporting its files. When you add a file, add it to the barrel.

## `lib/features/<feature>/`

```
features/<feature>/
├── inject_<feature>.dart
├── data/
│   ├── data_sources/{local,remote}/<feature>_{local,remote}_data_source.dart
│   ├── models/<thing>_model.dart, models/request/<thing>_request_model.dart
│   └── repositories/<feature>_repository_impl.dart
├── domain/
│   ├── entities/<thing>_entity.dart, <thing>_param.dart
│   ├── repositories/<feature>_repository.dart
│   └── use_cases/<feature>_use_case.dart
└── presentation/
    ├── bloc/<flow>/<flow>_{bloc,event,state}.dart
    ├── screens/
    └── widgets/
```

Current features: `splash` (placeholder screen that shows the app name and flavor).
