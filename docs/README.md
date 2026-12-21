# Lux Enroute Customer App — Knowledge Base

Last updated: 2026-12-18

The KB for `customer_lux_enroute`, the customer app for Lux Enroute. The driver app (`driver_lux_enroute`) uses **the same structure, flavors and KB layout**; see [project/shared-structure.md](project/shared-structure.md).

Keep this KB current: every change that touches structure, flavors, env keys, dependencies or conventions updates the matching doc **in the same commit** (rule in `docs/project/rules.md`).

## Index

| Doc | What it covers |
|---|---|
| [project/setup.md](project/setup.md) | Toolchain, first run, everyday commands |
| [project/folder-structure.md](project/folder-structure.md) | Root, `lib/`, `core/` and feature layout |
| [project/environments.md](project/environments.md) | Flavors, bundle IDs, env files, Android/iOS wiring, adding a key |
| [architecture/clean-architecture.md](architecture/clean-architecture.md) | Layers, data flow, code patterns, naming, new-feature checklist |
| [architecture/webview-reference.md](architecture/webview-reference.md) | WebView pattern from the Zippiee driver app (checkout, documents) and fixes needed before reuse |
| [project/dependencies.md](project/dependencies.md) | Packages and versions, toolchain versions |
| [project/shared-structure.md](project/shared-structure.md) | How the driver app mirrors this project |
| [project/components.md](project/components.md) | Catalog of shared UI components (check before building UI) |
| [project/widget-keys.md](project/widget-keys.md) | Appium widget keys: naming, file format, mapping generator |
| [project/decisions.md](project/decisions.md) | Decision log (why things are the way they are) |
| [project/customer-fixes.md](project/customer-fixes.md) | Fixes found in the driver app for this app (from the driver team) |
| [project/driver-fixes.md](project/driver-fixes.md) | Fixes made here that the driver app still needs (handed to the driver team) |
| [api/lux_livery.postman_collection.json](api/lux_livery.postman_collection.json) | Backend API reference (Postman, with docs per request): import into Postman and set `baseUrl` |
| [api/mqtt_backend.md](api/mqtt_backend.md) | Backend MQTT guide: broker, topics, chat events, driver location, customer ride tracking |
| [api/push_notifications_backend.md](api/push_notifications_backend.md) | What the backend must send in a push (payload keys, channels, iOS, token and badge endpoints) |
| [plans/](plans/) | Feature plans (`<feature>_plan.md`), written before implementation |
| [templates/plan-template.md](templates/plan-template.md) | Template for a feature plan |

## Status

| Area | State |
|---|---|
| Project + 3 flavors (Android + iOS) | Done |
| Folder structure (`core/`, `features/`) | Done |
| Layout tokens (spacing, radius, elevation, sizes, motion, opacity, breakpoints) | Done — Material 3 values |
| Colours, fonts (Poppins), text styles, light theme + component themes | Done — from the design stylesheet |
| Dark theme | Pending — needs a dark palette from design |
| Network, services, extensions, validators, global cubits | Done — generic code ported from `pcs` (see decisions.md) |
| Appium widget keys (`CommonWidgetKeys` + `<Feature>WidgetKeys`, all in `core/widget_keys/` with one barrel, mapping generator) | Done — splash keyed; every new UI adds keys |
| Offline-first (HydratedBloc cache, Hive storage, secure tokens) | Done — rule enforced by test; feature blocs adopt it as they're built |
| Animations (Flutter built-ins, `core/motion`, themed page transitions) | Done |
| Auth (screens, session, refresh, routing) | UI + logic done against **placeholder endpoints** (no backend yet); Apple/Google sign-in pending packages |
| Interceptor chain + `AppLogger` logging service | Done — raw logging is blocked by an architecture test |
| Dashboard (bottom nav shell: Home / Trip History / Profile) | Shell done; Home UI done (live map, no API yet); Trip History done (bookings API, live via pushes) + Active Ride (map, driver, cancel); live tracking (smooth car, route shrinks as it moves, one route call per leg); Booking "Where to?" + Choose Locations + Choose on map + Pickup date done (Google Maps/Places/Routes; needs API key); booking API wired (window, vehicles, create, cancel, hourly settings; parsing to confirm with response samples) |
| App update check (launch, optional / forced prompt; shared with driver) | Done — needs `APP_STORE_ID` per flavor for iOS |
| Rate Driver (after a completed ride: stars, questions, tip, remarks, skip) | Done — response shapes to confirm |
| In-app web pages (static pages API) + full-screen image viewer | Done — URL from `GET /api/webview?status=`; only Terms/Privacy have an entry point so far |
| Profile screen | UI done (menu rows not wired to screens yet) |
| Chat (MQTT) | Done — same feature as the driver app: chat from Active Ride, Messages inbox from Profile, unread badge, images, `newMessage` push taps; needs broker values per flavor |
| Styled widgets (buttons, fields, app bars, dialogs) | Stubs — come with the design system |
| Auth service implementation | Pending — comes with the authentication feature |
| Realtime (MQTT) | Transport done (from the driver app); Active Ride follows the booking topic and the driver's live location. Chat pending (customer-fixes #25) |
| Firebase / push notifications | FCM done (Android + iOS, all flavors; staging uses the production files); iOS Push capability and APNs key done |
| Launcher icons / native splash | Done: logo on black (all flavors); Flutter splash matches |
| Release signing (Android) | Pending — release still uses the debug key |
