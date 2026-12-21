# Folder structure

Source templates: `PROJECT_STRUCTURE.md` (Clean Architecture + BLoC) and `env_flavor_setup_guide.md` (flavors). Where they conflict, the **flavor guide wins** on env/config: `envied` + `env/` + `main_<flavor>.dart` replaces `flutter_dotenv` + root `.env.*` + `main.dart`.

`core/` is partly implemented — see the ✅ markers in [`lib/core/`](#libcore). The rest are stubs filled in manually.

## Root

```
customer_lux_enroute/
├── android/                 # Flavors in app/build.gradle.kts (see environments.md)
│   └── app/src/{development,staging,production}/  # google-services.json per flavor
├── ios/
│   ├── config/{development,staging,production}/   # GoogleService-Info.plist per flavor
│   ├── Flutter/             # {Debug,Release,Profile}-{flavor}.xcconfig
│   └── scripts/             # write_dart_defines_xcconfig.sh (scheme pre-action), copy_google_service_info.sh (build phase)
├── assets/
│   ├── fonts/               # one subfolder per family: poppins/ (400/500/600/700 + OFL.txt)
│   ├── ic_launcher/          # launcher_icon.png — provided
│   ├── splash/               # android12_logo.png (padded launcher icon for Android 12+ splash; not bundled)
│   ├── images/               # app_logo (Lux Enroute logo), auth_form_logo, pickup_marker, drop_off_marker, location_marker, no_history — provided
│   └── svgs/                 # provided icons + welcome_intro → Assets.svgs.<name>.svg()
├── docs/                    # Knowledge base (this folder); appium_keys_mapping.md/.xlsx are generated; api/ = backend Postman collection
├── tool/                    # run.sh, build_flavor.sh (+ flavor_common.sh), generate_key_mapping.py — scripts ported from the Zippiee driver app
├── env/
│   ├── .env.example         # committed
│   └── .env.{development,staging,production}   # git-ignored
├── lib/
├── test/                    # mirrors lib/ (test/core/network/…, test/config/…)
│   ├── architecture/        # rule checks over lib/: disposables (focus nodes/controllers), no raw logging, no setState, no built-in icons, no raw spacing/durations, offline-first blocs, class shape (abstract final / DI singletons / @immutable), taps via PressableContainer (helper: support/source_rules.dart)
│   └── support/             # FakeEnvValues, FakeAuthService, FakeHttpAdapter, RecordingLogger, InMemoryHydratedStorage
├── .idea/runConfigurations/ # Android Studio run configs per flavor (committed)
├── .vscode/launch.json      # VS Code run configs per flavor
├── docs/project/rules.md                # Working rules
├── analysis_options.yaml    # flutter_lints + strict typing + extra lints (clean-architecture.md)
├── flutter_launcher_icons.yaml  # app icon config (all flavors)
├── flutter_native_splash.yaml   # native splash config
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
│   ├── app_keys.dart         # single import for all Appium widget keys (CommonWidgetKeys + every <Feature>WidgetKeys)
│   ├── bootstrap.dart        # flavor check, EnvironmentConfig, BlocObserver, storage, DI + startup status log, runApp
│   ├── flavor_banner.dart    # DEV / STAGING corner banner (none in production)
│   ├── text_settings_lock.dart # ignores the phone's font size and bold text settings
│   └── app.dart              # MaterialApp.router (themes, l10n, router)
├── config/env/               # AppEnvironment, EnvKeys, EnvValues, Env<Flavor>, EnvironmentConfig, env.dart barrel
├── injection_container.dart  # getIt + ServiceLocator.setup() + service shortcuts
├── generated/
│   └── assets.gen.dart       # flutter_gen output — DO NOT EDIT
├── core/
└── features/
```

## `lib/core/`

✅ = implemented (generic code ported from the `pcs` reference, 2026-12-01). Everything else is a **stub** (empty class + one-line purpose comment), filled in manually — keep the file and class names.

```
core/
├── constants/          constants.dart (barrel)
│   ├── app_constants     ✅ pagination defaults, scroll offset, OTP length
│   ├── common_keys       ✅ Appium keys for shared widgets (`common_…`; see widget-keys.md)
│   ├── precache_assets   ✅ large images and first-screen SVGs decoded at app start
│   └── app_strings, key_constants          stubs
├── design_system/      design_system.dart (barrel)
│   ├── tokens/         ✅ app_spacing, app_radius, app_elevation, app_sizes, app_motion, app_opacity,
│   │                      app_breakpoints (Material 3 values — see clean-architecture.md § Design tokens)
│   │                   ✅ app_colors, app_fonts, app_text_styles (from the design stylesheet)
│   └── theme/          ✅ app_light_theme; app_dark_theme = null until a dark palette is designed
│       └── component_themes/   ✅ one class per component, `light(ColorScheme)`: custom_app_bar_theme,
│                               custom_button_theme (filled/elevated/outlined/text), custom_card_theme,
│                               custom_bottom_sheet_theme, custom_input_decoration_theme, custom_dialog_theme,
│                               custom_switch_theme, custom_tab_bar_theme
├── enums/              ✅ app enums (TripStatus, TripHistoryTab, OtpPurpose, OtpChannel, AppPermission), one per file with its UI extension + enums.dart barrel
├── extensions/         ✅ context_ (theme, l10n, media query), map_ (removeNullOrEmpty),
│                          widget_ (skeletonize, pull-to-refresh, withPadding(EdgeInsets)) + extensions.dart barrel
├── global/             global.dart barrel
│   ├── cubits/         ✅ theme_cubit, locale_cubit (HydratedCubit, provided in app.dart)
│   ├── states/         ✅ locale_state
│   └── observer/       ✅ bloc_observer (AppBlocObserver)
├── localization/       localization.dart barrel
│   ├── app_locale.dart ✅ SupportedLanguage enum + AppLocale.supportedLocales
│   ├── app_l10n.dart   ✅ `appL10n` — strings without a BuildContext (validators, network, services)
│   └── l10n/           app_en.arb (+ generated app_localizations*.dart)
├── mixins/             ✅ infinite_scroll_mixin + mixins.dart barrel
├── motion/             ✅ EntranceAnimation, AppAnimatedSwitcher, SkeletonSwitcher + motion.dart barrel (Flutter built-ins only)
├── network/            ✅ network.dart barrel
│   ├── api_response/   ApiStatus (+ isLoading/isSuccess…)
│   ├── app_exception/  AppExceptions + one subclass per failure (BadRequest, UnAuthorized, NotFound …)
│   ├── constants/      api_endpoints (endpoint paths, relative to env base URL), network_constants (timeouts, content types, auth header)
│   ├── dio/            ApiService (abstract) + DioApiService (HTTP calls + error mapping; takes interceptors)
│   ├── interceptors/   one class per concern + interceptors.dart barrel:
│   │                     connectivity_, auth_token_, unauthorized_ (refresh + retry / sign-out), logging_
│   └── utils/          api_error_parser (server error body → message)
├── services/           services.dart barrel (everything except router.dart — see clean-architecture.md)
│   ├── alert_service/  ✅ BaseAlertService + ToastAlertService (+ alert_service.dart barrel)
│   ├── app_info_service/ ✅ BaseAppInfoService + PackageInfoAppInfoService (`package_info_plus`): app version
│   ├── logger_service/ ✅ AppLogger (static facade — the only way to log), BaseLoggerService,
│   │                      ConsoleLoggerService (package:logger, silent in release) + logger_service.dart barrel
│   ├── auth_service/   ✅ BaseAuthService contract only — AuthService comes with the auth feature
│   ├── card_token_service/ ✅ BaseCardTokenService.createCardToken → `tok_…` + StripeCardTokenService (card number/CVC never reach our API)
│   ├── social_auth_service/ ✅ BaseSocialAuthService.signIn(provider) → SocialAccount + NativeSocialAuthService (google_sign_in, sign_in_with_apple)
│   ├── file_upload_service/ ✅ BaseFileUploadService.uploadImage → URL + S3FileUploadService (`/api/v1/s3upload/image-upload`)
│   ├── dialog_service/ ✅ BaseDialogService.confirm + AppDialogService (shows AppDialog) + dialog_service.dart barrel
│   ├── navigation_service/
│   │   ├── navigation_service.dart   ✅ BaseNavigationService + global navigatorKey
│   │   └── router.dart               ✅ GoRouter + appRoute() helper (route args live in each feature's `presentation/args/`; tab shell is `features/dashboard`)
│   ├── app_badge_service/ ✅ BaseAppBadgeService + AppBadgePlusService (launcher icon count = server unread count; cleared on logout) + app_badge_service.dart barrel
│   ├── notification_service/ ✅ BaseNotificationService + FcmNotificationService (FCM) + LocalNotificationService (channels, display, background handler) · model/PushNotificationModel · navigator/ (NotificationNavigator, notification_route.dart: tap → screen per `PushNotificationType`) · `pushes` stream (foreground pushes, read by `BookingUpdatesRepository`) + notification_service.dart barrel
│   ├── storage_service/ ✅ BaseStorageService + HiveStorageService (Hive local, secure storage, screen-cache clearing) + storage_service.dart barrel
│   ├── location_service/ ✅ BaseLocationService + DeviceLocationService (`location` pkg) + GeoPoint
│   ├── maps_service/   ✅ BaseMapsService + GoogleMapsService (Geocoding, Places (New), Routes over its own ApiService) + `models/` request models (ComputeRouteRequestModel, PlaceAutocompleteRequestModel) + PlaceAddress, PlaceSuggestion + RouteProgress (live route: forward-only matching cuts off the travelled part; off the route the line stays)
│   ├── internet_service ✅ (online/offline + `onNetworkChanged` for Wi-Fi ↔ mobile), permission_service ✅
│   ├── realtime_service/ ✅ BaseRealtimeService + MqttRealtimeService (the only `mqtt_client` import: backoff reconnect, re-subscribe) + RealtimeConfig, RealtimeTopics (`lux/{env}/…`), RealtimeMessage, RealtimeConnectionManager (session / lifecycle / network → connect, foreground status) + realtime_service.dart barrel (same files as the driver app, minus its location publisher and retained publishing; also carries chat)
│   └── file_picker_service   stub (needs file_picker package)
├── utils/              utils.dart barrel
│   ├── date_time_utils, enum_utils, ui_utils   ✅
│   ├── geo_utils, polyline_utils                          ✅ distance, bearing, short-way turn, nearest point on a segment; Google encoded polylines
│   └── url_launcher_utils                                 ✅ UrlLauncherUtils.open (external links)
├── validators/         ✅ app_validators (localized) + validators.dart barrel
├── widget_keys/        ✅ ALL Appium widget keys, one file per feature (see widget-keys.md)
│   ├── widget_keys.dart          barrel — the one import
│   ├── common_widget_keys.dart   CommonWidgetKeys (shared widgets, `common_…`)
│   └── <feature>_widget_keys.dart   <Feature>WidgetKeys (`<feature>_…`), e.g. splash_widget_keys.dart
└── widgets/            widgets.dart barrel
    ├── common_divider, universal_image   ✅ (theme-driven)
    ├── pressable_container   ✅ the only tap wrapper for custom items (press scale, feedback, semantics)
    ├── buttons/app_circle_button   ✅ AppCircleButton: round icon button (.close() / .back() + keys)
    ├── checkboxes/   ✅ AppCheckbox (rounded square, inner fill, optional label) + checkboxes.dart barrel
    ├── dialogs/   ✅ AppDialog: confirmation dialog (tone, ringed badge) + dialogs.dart barrel
    ├── buttons/app_button   ✅ AppButton: primary / destructive / secondary (+ icon, loading, disabled)
    ├── app_loading_indicator   ✅ the only spinner (small/medium/large, .page())
    ├── web_view/      ✅ AppWebViewScreen + WebPageArgs + WebPageError (`/web-page`) + web_view.dart barrel
    ├── page_not_found_screen   ✅ PageNotFoundScreen: router fallback for an unknown location
    ├── image_viewer/  ✅ ImageViewerScreen + ImageViewerArgs (full-screen zoomable photo, `/image-viewer`) + image_viewer.dart barrel
    ├── otp_fields/    ✅ OtpField (6 boxes, built-in TextField, SMS autofill) + otp_fields.dart barrel
    ├── text_fields/   ✅ CustomFormField, FieldTitle, EmailField, PasswordField, PhoneField, AppSelectField, OutsideTapUnfocus + text_fields.dart barrel
    ├── tiles/         ✅ AppTile (pill / card; leading, title, subtitle, trailing) + tiles.dart barrel
    └── app_bars/ bottom_nav_bar/ bottom_sheets/ checkboxes/ dialogs/ dropdowns/
        otp_fields/ pull_to_refresh/ radio_buttons/   empty — styled widgets come with the design system
```

**Barrels:** every `core/` subfolder exposes one `<folder>.dart` exporting its files. When you add a file, add it to the barrel.

## `lib/features/<feature>/`

```
features/<feature>/
├── inject_<feature>.dart
├── data/
│   ├── data_sources/{local,remote,realtime}/<feature>_{local,remote,realtime}_data_source.dart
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

Current features:
- `app_update`: launch version check, customer-only `appType`; `AppUpdateCubit` (cache off) → `AppUpdateUseCase` (version from `BaseAppInfoService`, `appType` android/ios from the platform via `core/enums/AppVersionPlatform`) → `GET /api/v1/version/check`; `presentation/widgets/AppUpdateGate` (in `App`'s builder) shows `UpdateAvailableDialog` once the app leaves the splash, optional or forced (`AppUpdateType`), and opens the store (`StoreEndpoints`); `inject_app_update.dart`.
- `static_pages`: Terms, Privacy … (`/static-page`, extra: `StaticPage`); `StaticPageCubit` (cached per page) → `GET /api/v1/webview?status=` → shown in `AppWebViewScreen`.
- `splash`: launch screen; `/splash` forwards to Home or Welcome by session.
- `auth`: Welcome, Login, Sign up, common Verify code, Forgot password, Reset password; `AuthService` (`data/services/`); `presentation/auth_routes.dart` (routes + public set); `args/`, `widgets/` (`AuthFormLayout`, `AuthLogo`, `SocialSignInButtons`, `LegalLinks`).
- `dashboard`: signed-in shell (`DashboardShell` + `AppBottomNavBar`), `presentation/dashboard_routes.dart` (`StatefulShellRoute.indexedStack`, one branch per tab), `widgets/OnTripCards` (floating card / carousel of rides under way, from the shell's `TripHistoryCubit`).
- `home`: Home tab (greeting, current-location map, "Where to?" field, saved places); `HomeCubit` caches saved places.
- `booking`: "Where to?" booking form (`/booking`, route map with pins), Choose Locations (`/booking/location`, search + recents) and Choose on map (`/booking/location/map`, centre-pin picker), Choose your Ride (`/booking/vehicle`, vehicle cards), Ride Summary (`/booking/vehicle/summary`, `RideSummaryArgs`, `RideSummaryCubit`, shared `args/bookingTrip`), Booking confirmation (`/booking/vehicle/confirmation`), Pickup date (`/booking/date-time`, calendar + time slots, returns a `DateTime`); `widgets/` (`RecentDestinations` + `confirmRemoveRecentDestination`, shared with Home; `FareBreakdownCard`, shared with Trip Details); `args/` (`BookingRequestArgs` (optional drop-off), `ChooseLocationArgs`, `ChosenLocations`, `ChooseOnMapArgs`, `ChooseVehicleArgs`, `BookingConfirmationArgs`, `PickupDateTimeArgs`); `data/` (`BookingRemoteDataSource`, `BookingLocalDataSource` (recent drop-offs), `BookingRepositoryImpl`, models incl. `request/BookingRequestModel`), `domain/` (`BookingRepository`, `BookingUseCase`; entities `VehicleOption`, `FareEstimate` + `FareBreakdownItem` + `FareDetails`, `FareBreakdownMixin` (fare lines for anything with a fare), `BookingDraft`, `BookingEntity` (parts `BookingFare`, `BookingPayment`, `BookingCancellation`, `BookingDispatch`), `BookingWindow`, `CancellationQuote`, `CreateBookingParams`). Places come from `BaseMapsService`; vehicles, window, create and cancel from the booking API. `BookingUpdatesRepository` (+ `BookingUpdatesUseCase`, lazy singleton): one booking fetched by id after a push, shared by every screen showing it. `RideTrackingRepository` (+ `RideTrackingUseCase`, `data/data_sources/realtime/RideTrackingRealtimeDataSource`): a ride followed over MQTT, its booking topic (`BookingLiveEvent`) and its driver's location topic (`DriverLocationFix`); used by `TripDetailsCubit` and `DriverLocationCubit` (Active Ride).
- `chat`: rider ↔ driver chat, same code as the driver app (only `ChatConfig` in `inject_chat.dart` differs: `ChatUserType.user`, history by `driverId`); REST history / inbox / unread / delete + MQTT send and receipts (`ChatRealtimeDataSource`), `ChatCubit` (per driver id), `ConversationsCubit` (`/chats`), `UnreadChatsCubit` (Profile badge), `PeerUnreadCubit` + `PeerChatButton` (chat button with the peer's unread badge: Active Ride, Trip Details), `ChatScreen` (`/chat`, `ChatArgs` or `RoutePaths.chatLink`), `ConversationsScreen`, `chat_routes.dart`; `inject_chat.dart`.
- `trip_history`: Trip History tab (Upcoming / Past); `domain/entities/TripEntity` (status: `core/enums/TripStatus`) + booking's `BookingDriver` (`driverDetails`) + rating's `RideRating` (`ratingByUser`), `data/models/TripModel` (JSON for API and cache), `TripHistoryCubit` (HydratedCubit, both lists), `TripDetailsScreen` ("Go to Ride" while `TripStatus.isLive`), `ActiveRideScreen` (`/trip-history/active`: map with route, pins and the driver's last position, trip in an `AppDraggableSheet`), `TripReceiptScreen`, `CancelTripScreen` (cancel + cancelled view; `CancelTripCubit` → `BookingUseCase` cancel preview + cancel), `TripRouteCubit` (HydratedCubit per trip id, route line from `BaseMapsService`), `TripDetailsCubit` (HydratedCubit per trip id, kept live by booking pushes) + `widgets/TripScope` (gives details / receipt / cancelled / active ride their live trip; `?tripId=` alone loads it once, for notification taps), `RideSupportScreen` (help options, `core/enums/RideSupportTopic`), all status-driven with the trip passed as route `extra`, `trip_history_routes.dart`, `widgets/` (`TripCard` plus the shared `TripVehicleRow`, `TripRouteBox`, `TripRideSummary`, `TripStatusLabel`, `TripRouteMap` (+ `tripMarkers`), `TripOverviewCard`, `TripInfoCard`, `TripAirportCard` (shared with Ride Summary), `confirmCancelRide`); `inject_trip_history.dart`.
- `rating`: Rate Driver after a completed ride (`RateDriverScreen`, `/trip-history/rate`, opened from Active Ride and Trip Details); `RateDriverCubit` (cache off) → `RatingUseCase` → `POST /api/v1/rating/user` (stars, questions, tip via `core/enums/TipOption`, remarks, or skip); `RatingQuestionsCubit` (HydratedCubit, `GET /api/v1/rating/questions`); `inject_rating.dart`.
- `profile`: Profile tab (header + photo, name, email, menu, Logout); `data/` (`ProfileRemoteDataSource` + mock, `ProfileRepositoryImpl`), `domain/` (`ProfileRepository`, `ProfileUseCase`), `bloc/profile/ProfileCubit` (reads the session user; provided by `DashboardShell`, fetched at dashboard start only if no user is stored, and on pull to refresh); Personal Details / Edit Profile (`PersonalDetailsScreen(editing:)`; email/phone change in `widgets/ChangeContactDialog` + `bloc/change_contact/ChangeContactCubit`); Change Password; Payment / Card Details (`PaymentScreen`, `CardDetailsScreen`; cards API in `data/` `CardRemoteDataSource` + `CardLocalDataSource` (secure storage) + `CardRepositoryImpl`, `domain/` `CardRepository`, `CardUseCase`, `PaymentMethodEntity`, `AddCardParams`; `bloc/payment_methods/PaymentMethodsCubit`, `bloc/add_card/AddCardCubit`); `presentation/profile_routes.dart` (sub-routes on the root navigator, over the bottom nav); `widgets/` (`ProfileHeader`, `ProfileMenuTile`, `ChangeContactDialog`, `PaymentCardTextX` card title / masked number); `inject_profile.dart`.
