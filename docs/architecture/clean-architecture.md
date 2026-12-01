# Clean Architecture + BLoC

## Data flow

```
Screen ──event──▶ Bloc ──▶ UseCase ──▶ Repository (abstract)
                                         │
                                         ▼
                                  RepositoryImpl ──▶ RemoteDataSource ──▶ ApiService (Dio)
                                         │                 │
                    Either<Exception,Entity> ◀── Model.fromJson(json)
Screen ◀──state── Bloc (result.fold → emit)
```

## Layer rules

- **domain/** is pure Dart: no Flutter, Dio or JSON imports. Repositories are abstract and return `Either<Exception, T>` (`dartz`).
- **data/** response models `extend` their entity and add `fromJson`. Request models `extend` their param and add `toJson()` + `fromEntity()`.
- Remote data sources: an abstract class + `…Impl`. They call only `ApiService` methods. Every endpoint path is a `static const` in `ApiEndpoints` (`core/network/constants/api_endpoints.dart`), relative to the env base URL.
- Repository impls catch `Exception` and return `Left(e)`.
- Use cases: one class per feature, one method per action.
- Blocs: one folder per bloc; `_event`/`_state` are `part of` the bloc. State has `ApiStatus apiStatus`, `errorMessage` and the data fields, plus `copyWith` (with `clearX` flags for nullable fields).
- DI: `inject_<feature>.dart` registers Bloc (factory), Repository / UseCase / DataSource (lazy singletons). Call it from `ServiceLocator.setup()`.
- Screens: `static const String routeName`; get the bloc via `BlocProvider(create: (_) => getIt<XBloc>())`; register the route in `router.dart` with `appRoute(...)`.

- Dependency direction: `features/` may import `core/`, never the reverse. The one exception is `core/services/navigation_service/router.dart`, which imports screens, so it is **not** in the `services.dart` barrel.

## State management — no `setState`

`setState` is never used (enforced by `test/architecture/no_set_state_test.dart`).

| State | Where it lives |
|---|---|
| Anything loaded, submitted or shared (API data, form submission, selections other widgets read) | Cubit / Bloc in `presentation/bloc/<flow>/`, state with `ApiStatus` |
| App-wide (theme, locale, session) | Global cubits in `core/global/cubits/` |
| Purely visual and local to one widget (obscure-text toggle, expanded/collapsed, a tab index nothing else reads) | `ValueNotifier` owned by the widget + `ValueListenableBuilder` |

- A `StatefulWidget` is fine for owning and disposing `TextEditingController`, `FocusNode`, `ScrollController`, `AnimationController`, `ValueNotifier` — just never call `setState`.
- Rebuild only what changes: `BlocBuilder` / `BlocSelector` with `buildWhen`, or `context.select`.

```dart
// Widget-local visual state, no setState:
final _obscure = ValueNotifier<bool>(true);   // dispose() in State.dispose
ValueListenableBuilder<bool>(
  valueListenable: _obscure,
  builder: (_, obscure, _) => TextField(obscureText: obscure, ...),
);
```

## Design tokens

All layout values come from tokens in `core/design_system/tokens/` (import `design_system.dart`). Never use a raw number for spacing, radius, size, duration or opacity in UI. If no token fits, add one.

| Token | Based on | Use |
|---|---|---|
| `AppSpacing` | 4 dp grid (M3 layout) | `xxs 2 · xs 4 · sm 8 · smd 12 · md 16 · mlg 20 · lg 24 · xl 32 · xxl 40 · xxxl 48 · huge 64`; insets `allMd`, `hMd`, `vMd`, `screen`, `card`; gaps `vGapMd` (Column), `hGapMd` (Row); semantic `screenHorizontal`, `gutter`, `section` |
| `AppRadius` | M3 shape scale | `xs 4 · sm 8 · md 12 · lg 16 · xl 28 · full`; `rMd` (BorderRadius); semantic `button`, `input`, `card`, `chip`, `dialog`, `bottomSheet` |
| `AppElevation` | M3 elevation levels | `level0–5` (0, 1, 3, 6, 8, 12 dp); semantic `card`, `fab`, `dialog` …; `shadows(level, context.colors.shadow)` for custom containers |
| `AppSizes` | M3 + accessibility | `minTouchTarget 48`, icons `iconSm/Md/Lg`, avatars, component heights, border widths, `maxContentWidth` |
| `AppMotion` | M3 motion (`Durations`, `Easing`) | `instant/fast/normal/slow/slower`, curves `standard`, `enter`, `exit`, `searchDebounce` |
| `AppOpacity` | M3 state layers | `hover`, `pressed`, `disabledContent 0.38`, `disabledContainer 0.12`, `scrim` |
| `AppBreakpoints` | M3 window size classes | `context.windowSizeClass` → `compact / medium / expanded / large / extraLarge` |

### Colours and typography (design stylesheet)

**Palette** (`AppColors`, hue names: don't use these in UI) mapped to **roles** (use `context.colors.<role>` or the semantic `AppColors` names):

| Palette | Hex | Role | `ColorScheme` |
|---|---|---|---|
| Black | `#0F0F0F` | primary, text | `primary`, `onSurface`, `inverseSurface` |
| White | `#FFFFFF` | background, surface, on-primary | `surface`, `onPrimary` |
| Light Gray | `#F7F7F7` | muted surface: filled inputs, chips, grouped sections | `surfaceContainer*` |
| Green | `#34C759` | success, "on" toggles | `secondary` / `AppColors.success` |
| Yellow | `#FBBB00` | warning, pending, rating | `tertiary` / `AppColors.warning` |
| Red | `#FF383C` | error, destructive | `error` |

Outlines and dividers have no stylesheet colour. They are black with `AppOpacity` (`outline` 38 %, `outlineVariant` 12 %), so no new hex values are introduced.

**Typography:** Poppins (bundled). Styles carry no colour; the theme applies `onSurface`.

| Stylesheet | Size / weight | Use (`context.text.…`) |
|---|---|---|
| Heading 1 | 32 / 500 | `headlineLarge` |
| Heading 2 | 24 / 600 | `headlineSmall` (also dialog titles) |
| Large Text | 18 / 500 | `titleLarge`, `titleMedium` (app bar titles) |
| Body | 14 / 400 | `bodyMedium`, `bodyLarge` (text fields) |
| Small Text | 14 / 500 | `labelLarge` (buttons, tabs, field labels) |

Roles the stylesheet doesn't define (`display*`, `bodySmall`, `labelSmall` …) keep Material sizes in Poppins. Letter spacing is 0.

**Icons:** only the ones the developer provides, as assets in `assets/svgs/` or `assets/images/`, used through the generated `Assets` class (`Assets.svgs.x.svg(colorFilter: SvgUtils.colorFilter(context.colors.onSurface))` or `UniversalImage`). Never `Icons.*` / `CupertinoIcons.*` or icon packages (enforced by `test/architecture/no_builtin_icons_test.dart`). Missing icon → `// TODO(icon): <name>` and ask.

**Themes:** `AppLightTheme` builds the `ColorScheme`, `TextTheme` and component themes (`component_themes/`, each `light(ColorScheme)`). Dark mode isn't designed: `AppDarkTheme.theme` is null, so the light theme is used everywhere.

Semantic tokens (e.g. `AppRadius.button`) map components to the scale; when the design differs, change the mapping in the token file, not at call sites.

## Core services (registered in `ServiceLocator.setup()`)

| Type | Implementation | Notes |
|---|---|---|
| `BaseNavigationService` | `NavigationService` | global `navigatorStateKey` used by GoRouter |
| `BaseAlertService` | `ToastAlertService` | toasts; needs `ToastificationWrapper` (in `app.dart`) |
| `StorageService` | — (async init) | local = SharedPreferences, secure = FlutterSecureStorage |
| `InternetService` | — (async init) | `isConnected`; toasts on drop / reconnect |
| `PermissionService` | — | request → on denial offers "Open Settings" |
| `ApiService` | `DioApiService` + interceptor chain | see below |
| `BaseAuthService` | registered by the **auth feature** | `token`, `isAuthenticated`, `refreshToken()`, `clearSession()` |

Shortcuts in `injection_container.dart`: `navigationService`, `alertService`, `storageService`, `apiService`.

## Networking and errors

`DioApiService` does only transport (base options from env, HTTP calls) and error mapping. Cross-cutting behaviour is a chain of single-purpose interceptors in `core/network/interceptors/`, composed in `ServiceLocator._createApiService()` and run in this order:

| # | Interceptor | Job |
|---|---|---|
| 1 | `ConnectivityInterceptor` | Rejects immediately while offline (`InternetService.isConnected`). |
| 2 | `AuthTokenInterceptor` | Adds `Authorization: Bearer <token>` from `BaseAuthService.token`, read per request. |
| 3 | `UnauthorizedInterceptor` | On 401 for an authenticated request: if the token already changed, retry; else `refreshToken()` **once** (parallel 401s share it) and retry; if refresh fails or the retry is 401 again, `clearSession()` once and show the server message / `kSessionExpired`. 401s without a token (e.g. wrong login password) pass through. |
| 4 | `LoggingInterceptor` | Logs request / response / error via `AppLogger` (tag `HTTP`), masks auth/cookie headers and password/token/OTP fields, truncates long bodies. |

**Adding an interceptor:** create `core/network/interceptors/<name>_interceptor.dart` (extend `Interceptor`, take dependencies as constructor callbacks — no `getIt` inside), export it from `interceptors.dart`, insert it in the list in `injection_container.dart` at the right position, add a test in `test/core/network/interceptors/`.

**Token refresh:** `BaseAuthService.refreshToken()` must call the refresh endpoint with a **separate bare `Dio`**, never `ApiService` — otherwise the refresh request hits the same interceptor and waits on itself. Return false if the backend has no refresh endpoint; the user is then signed out on 401.

Errors:
- Every failure is thrown as an `AppExceptions` subclass whose `toString()` is a user-facing, localized message (server `message`/`msg`/`error(s)` via `ApiErrorParser`, else a generic string). Blocs put `e.toString()` in `errorMessage`.
- `RequestCancelledException` means the caller cancelled it — blocs should ignore it and not show an error.
- Request bodies: `RequestModel.toJson()` → `.removeNullOrEmpty()` so optional fields are not sent.

## Logging

One entry point: `AppLogger` (`core/services/logger_service/app_logger.dart`).

```dart
AppLogger.debug('Loaded ${items.length} bookings', tag: 'Booking');
AppLogger.error('Payment failed', tag: 'Payment', error: e, stackTrace: s);
```

- **Never** `print`, `debugPrint`, `dart:developer` or `package:logger` — `test/architecture/no_raw_logging_test.dart` fails if you do. Only `ConsoleLoggerService` imports `package:logger`.
- Static facade (not GetIt) so it works in `bootstrap.dart`, the bloc observer and global error handlers before DI exists.
- Backends implement `BaseLoggerService`; `AppLogger.init([...])` swaps them. Default: `ConsoleLoggerService` — pretty console output in debug/profile, **silent in release**. A crash-reporting backend (e.g. Crashlytics, after Firebase) is added as a second backend in `bootstrap.dart`.
- `bootstrap.dart` routes `FlutterError.onError` and `PlatformDispatcher.onError` to `AppLogger.error`; `AppBlocObserver` logs state changes (debug) and bloc errors.
- Use a `tag` per area (`HTTP`, `Auth`, `Bloc`, feature name). Never log secrets or full personal data.
- Tests: `AppLogger.init([RecordingLogger()])` to assert on or silence logs.

## Strings outside widgets

Widgets use `context.l10n`. Code without a `BuildContext` (validators, network, services) uses `appL10n` (`core/localization/app_l10n.dart`), which falls back to English when no navigator is mounted (unit tests). Form fields use `validator: AppValidators.email` etc.

## Code style and lints

`analysis_options.yaml` = `flutter_lints` + strict typing (`strict-casts`, `strict-inference`, `strict-raw-types`) + extra lints. Generated code (`lib/generated/`, `*.g.dart`, `app_localizations*.dart`) is excluded.

- Imports inside `lib/` are **relative** (`prefer_relative_imports`); import a `core/` folder through its barrel (`core/services/services.dart`), not individual files.
- Single quotes, `const` wherever possible, `final` locals, sorted directives.
- No un-awaited futures (`unawaited_futures`); wrap fire-and-forget calls in `unawaited(...)`.
- `dart fix --apply` fixes most lint findings automatically.

## Naming

| Item | Convention | Example |
|---|---|---|
| Files | `snake_case.dart` | `login_screen.dart` |
| Feature DI | `inject_<feature>.dart` → `inject<Feature>()` | `injectBooking()` |
| Remote DS | `<Feature>RemoteDataSource` + `…Impl` | |
| Repository | `<Feature>Repository` / `<Feature>RepositoryImpl` | |
| Use case | `<Feature>UseCase` | |
| Entity / Param | `<Thing>Entity`, `<Thing>Params` | |
| Model | `<Thing>Model`, `<Thing>RequestModel` | |
| Bloc folder | `bloc/<flow>/` | `bloc/login/` |
| Screen | `<Name>Screen` + `static routeName` | |
| Abstract service | `Base<Name>Service` | `BaseAlertService` |
| Enums | one per file in `core/enums/` | |

## New feature checklist

1. Write `docs/plans/<feature>_plan.md` (template in `docs/templates/`); implement after it's approved.
2. Create `lib/features/<feature>/` with `data/`, `domain/` and `presentation/`.
3. Endpoint paths in `ApiEndpoints`.
4. Domain: entities/params, abstract repository, use case.
5. Data: request/response models, remote data source (abstract + Impl), repository impl.
6. Presentation: bloc/event/state, screens (`routeName`), widgets.
7. `inject_<feature>.dart` → call from `ServiceLocator.setup()`.
8. Routes in `router.dart`.
9. Strings in every `.arb` file.
10. Update the KB (folder-structure feature list, any new conventions).
