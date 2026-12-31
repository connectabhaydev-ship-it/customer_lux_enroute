# Decision log

Newest first. One entry per decision: what, why, date.

## 2026-12-31 — Text can grow up to 1.15 with the phone's font size
`AppFonts.maxTextScale` is raised from 1 to 1.15, so larger phone text applies up to 15%. The minimum stays 1 and bold text is still ignored. Replaces the scale lock in the 2026-12-16 entry below. Driver app follow-up: same token and comments.

## 2026-12-30 — Empty Personal Details fields open Edit Profile on that field
Developer request: an empty field looks active, and a tap opens Edit Profile with the keyboard on it (`ProfileField` as the route's `extra`). Email and phone need a code, so their change dialog opens instead, with its input focused.

## 2026-12-30 — Android staging/production ID back to `com.luxenroute.customer` for now
Developer request: it matches the Android app registered in Firebase (`com.cluxapp.app` has no client there, so the build had no matching `google-services.json`). Replaces the 2026-12-28 entry below until the Play Store release, which needs `com.cluxapp.app` (`TODO(play-store)`, steps in `environments.md`). iOS is unchanged. Open: Google sign-in needs an Android OAuth client for `com.luxenroute.customer`, and the backend's Apple callback must redirect to that package.

## 2026-12-28 — Change Password hidden for social sign-ins
A Google / Apple rider may have no current password, so the Profile tile is hidden. Decided locally: `UserEntity.socialProvider` is set at social login, stored with the session and kept through profile merges (`canChangePassword`). Gap: a rider who also has a password sees the tile only after an email sign-in. Open for the backend: a `hasPassword` flag, and whether `password/reset/mobile` works with no password set. Driver app: no social login, nothing to mirror.

## 2026-12-28 — Social login turned on
`AppConstants.socialLoginEnabled = true` (developer request): Google and Apple go live where configured. Apple on Android stays "Coming soon" until `APPLE_SERVICE_ID`/`APPLE_REDIRECT_URI` are set.

## 2026-12-28 — Android staging/production ID is `com.cluxapp.app`
Staging and production now use the live Play app's package `com.cluxapp.app`, which matches its Google OAuth client (like iOS `com.cluxapp.ios`). Dev stays `com.luxenroute.customer.dev`. `appFlavors` now sets a full `applicationId` per flavor; the namespace stays `com.luxenroute.customer`. Open: the staging/production `google-services.json` needs a `com.cluxapp.app` client, and the Android Maps key restriction needs the new package. Driver follow-up: check its live package (`com.luxdc.app`?).

## 2026-12-24 — driver-fixes.md removed
Developer request. Shared design changes are noted as a driver-app follow-up in their decision entry instead; old `#N` pointers were dropped.

## 2026-12-22 — Tipping hidden for now
Riders can't tip drivers for now (developer request). `AppConstants.tipsEnabled = false` hides the Rate Driver tip section, the failed-tip banner and Retry Tip on Trip Details. The code, keys and API stay in place (`TODO(tips)`). Paid tips from the API still show in the payment rows. Tip UI tests are skipped while the flag is off.

## 2026-12-21 — Chat button shows the driver's unread messages
The chat button on Active Ride and Trip Details is `PeerChatButton`, which owns its `PeerUnreadCubit`, so a screen gets the badge just by placing it (no per-screen setup). It shows the unread messages from the trip's driver (`GET /api/v1/chat/unreadCount?peerId=`, backend-confirmed; counts every trip with that driver). `PeerUnreadCubit` (HydratedCubit, one record for the last peer) calls the API only when the screen opens (not on resume or reconnect, developer request); after that each new message from the driver adds one without a call: an MQTT `chat` frame or a `newMessage` push (`senderId` = the driver), de-duplicated by `messageId` across both. Pushes are counted because a foreground push can arrive without the MQTT frame (seen on dev). Opening the chat pauses counting; closing it sets 0 locally, because the server's MQTT `read` is processed async. The badge is `ChatUnreadBadge(compact: true)`: a 16 dp circle (`AppSizes.countBadge`) so it doesn't cover the icon.

## 2026-12-21 — REST calls use /api/v1
Every path in `ApiEndpoints` is built from one prefix, `_api = '/api/v1'`, so a build never mixes `/api` and `/api/v1` (backend migration note; `API_BASE_URL` stays the host). v1 equals the current `/api` except the vehicle `subtitle` / `perks`, already integrated. Checked on dev that the paths outside the backend's v1 list (`version/check`, `webview`, `s3upload/image-upload-sync`) answer under v1 too. `estimatedFareBreakdown` on bookings is now parsed (`BookingFare.estimatedDetails`), not shown yet. Driver app follow-up: move its `ApiEndpoints` to the same prefix when its backend note arrives.

## 2026-12-18 — Hourly hours and miles come from the admin settings
The hour picker is built from `GET /api/settings/hourly`: min, then up by `hourGap`, while ≤ max. The fixed 2 / 3 / 4 list is gone. The call sends no `vehicleId`, because the form comes before a vehicle is chosen. Choose Vehicle filters by each vehicle's min / max hours instead. `hourGap` can be 0.5, so hours are `num` throughout, shown with a decimal pattern. `HourlySettingsCubit` (HydratedCubit) fetches at once when nothing is cached; otherwise it shows the cache and refreshes in the background on every 5th open (`AppConstants.hourlySettingsRefreshEvery`; developer request). `includedMiles` (booking, vehicle summary) is display only: shown on Trip Details and the vehicle info perks. Driver app follow-up: show the booking's `includedMiles` on hourly rides.

## 2026-12-16 — Forms come down evenly with the keyboard
`AppScaffold`'s space under a form (`keyboardGap`) was removed in one frame when the keyboard finished closing, so the form stalled, then snapped 64 px. It now shrinks with the keyboard's height (`AppSizes.keyboardGapFullAt`) and makes up for the covered home-indicator inset.

## 2026-12-16 — Scrolling a form keeps the keyboard open
The keyboard closed on finger down, so the screen resized mid-scroll and jumped. `OutsideTapUnfocus` (used by `CustomFormField` and `OtpField`) closes it only on a real tap outside, and form scroll views (`AppScaffold`, `AppDraggableSheet`, Retry Tip) no longer dismiss on drag. Search result lists (country picker, conversations) still do, to show more results.

## 2026-12-16 — Text size and weight locked, phone text settings ignored
`TextSettingsLock` (`lib/app/`) keeps the text scale at 1 and ignores the phone's bold text setting (developer request, for now), so layouts match the design on every phone. Trade-off: people who rely on larger or bold text don't get it; raise `AppFonts.maxTextScale` (e.g. 1.15) or drop `boldText: false` to allow it. It wraps all of `App`, because toasts sit above `MaterialApp`. Display size / zoom still follows the phone.

## 2026-12-16 — Cleanup: unused assets and dead code
No behaviour change. Unused SVGs (`arrow_1`, `phone`), tokens, getters, validators and ARB strings removed; `lock_1` → `change_password`, `profile_1` → `personal_details` (different artwork from `lock` / `profile`, so not merged). The splash logo is now precached. Kept though unused: API enum values and parsed fields, token scales, documented core contracts (storage, API service, theme/locale cubits). Four Appium keys that were never wired are removed (developer approved), and so are the packages `lottie` (no animation files) and `bloc` (`flutter_bloc` re-exports it). Driver app follow-up: the same unused tokens and helpers can go there.

## 2026-12-15 — iOS entry point set per flavor xcconfig
Each `ios/Flutter/<Mode>-<flavor>.xcconfig` sets `FLUTTER_TARGET = lib/main_<flavor>.dart`, so Product → Archive in Xcode works after any Flutter command. Without it Xcode used `lib/main.dart` from `Generated.xcconfig`, which doesn't exist. Same fix as the driver app.

## 2026-12-15 — No non-exempt encryption declared
`ITSAppUsesNonExemptEncryption` is `false` in `Info.plist`, so App Store Connect stops asking on every upload. The app uses only standard encryption (HTTPS, Keychain). Revisit if custom encryption is added. The driver app already has the key.

## 2026-12-15 — Staging uses the production IDs
One App Store app, so no new bundle ID: the shared test build is the `staging` flavor with the production IDs (iOS `com.cluxapp.ios`, Android `com.luxenroute.customer`) and a copy of the production Firebase files. `env/.env.staging` points at the dev server; `production` is kept for live values. TestFlight only. Follow-up: driver app staging still uses `.staging`; decide there.

## 2026-12-15 — Blank Google URL scheme removed
Social login is not in this release, and an empty scheme may be rejected on upload, so `CFBundleURLTypes` is out of `Info.plist`. Restore steps: `social-login-setup.md`.

## 2026-12-15 — Social login stays "Coming soon" behind one switch
`AppConstants.socialLoginEnabled` is `false`: both buttons show "Coming soon" on every platform and flavor (developer request). Set to `true`, each button signs in where its provider is configured (`isSocialAvailable`). Before that: the backend must verify the ID token. Driver app: no social login, nothing to mirror.

## 2026-12-15 — Ride-completed push opens Trip details
The receipt page is hidden, so tapping `rideCompletedPaymentSuccess` opens Trip details (it showed the receipt). The receipt screen and route stay, unused, until the more menu returns.

## 2026-12-15 — Profile header like the driver app, smaller menu rows
Developer request. `ProfileHeader` is pinned and shows the photo (56) with name and email beside it on the dark area, as the driver's Settings tab does; the centred photo band (`ProfileAvatarBand`) is gone. Menu rows are 56 tall instead of 64 (`AppSizes.menuIconBoxSm` 40, 24 glyph); `AppSizes.menuIcon` is removed.

## 2026-12-15 — Counter at the field's edge, slimmer payment cards
A field's character counter sits 2 px from the end edge (developer request). Every payment card row (Payment, Ride Summary, Retry Tip, Trip Details) is the shared `PaymentCardTile`: 40 logo box and compact padding, about 58 tall instead of 82.

## 2026-12-15 — Maps refit by themselves after 20 s
A map the user panned or zoomed fits its content again after `AppMotion.mapAutoRefitDelay` without a touch (every `AppMap` except pin pickers; `AppConstants.mapAutoRefit = false` turns it off). It only moves the camera over data already in memory: no route or API call. A touch restarts the wait; it stops while the app is hidden and starts again in full on return. The maps package doesn't say who moved the camera, so `AppMap` counts a move after a touch as the user's. Driver app: already done there, except that a camera stop or finger lift while hidden starts no wait here (`framesEnabled` check in `_scheduleAutoRefit`).

## 2026-12-15 — The line to the pickup goes once the driver is there
Within 100 m of the pickup (`TrackingConstants.reachedMeters`), by any road, the whole driver → pickup line is removed and stays gone (`RouteProgress.reached`, not cached). Before, a driver stopping over 50 m from the line left it on the map. Kept while the car is on the line with over 300 m still to drive (passing the pickup before a U-turn). No route call. Driver app: already done there.

## 2026-12-15 — A drawn route is never fetched again
Each route call is billed, so rerouting is gone: off the line the route stays as drawn, and it keeps vanishing once the car is back on it. A call that fails or finds no route is retried 3 times at most, 60 s apart (`TrackingConstants.maxRouteRetries`, `routeRetryDelay`); new ends or a reopened screen start a new count. Offline (`NoConnectionException`, from `connectionError`) uses up no retry. A changed pickup or drop-off fetches once (`RouteProgress.fetchedFor`), also while Trip Details is open (`TripRouteMap`; covered by Active Ride it waits and reads that screen's cached route), and an answer for the old ends is dropped. Another driver before the pickup also fetches their way there once (`RouteProgress.driverId`); the old driver's line goes at once. `GoogleMapsService.route` shares a call in progress, so two screens asking for the same route at once pay for one. Driver app: same no-refetch and retry rules already in its `RideRouteCubit`; sharing the call in its `GoogleMapsService` is a follow-up.

## 2026-12-15 — Past trips never call the route API
Completed / cancelled trips draw the cached pickup → drop-off route only when it was fetched for the trip's ends, else a straight line (`TripRouteState.pastRoute`). `RouteProgress.from` stores the pickup; it is null in older caches, which may hold a rerouted line, and then the line is joined to the pickup. Driver app: already done there (`RideRouteState.finishedRoute`).

## 2026-12-14 — Past trips in the server's order (QA M12)
The backend now lists `time=past` most recently finished first (completion or cancellation time), and any `sortBy` overrides that. The Past tab no longer sends `sortBy`/`sortOrder`; Upcoming keeps `updatedDate desc`. Live updates still put a just-finished trip on top, which matches. Driver app: done the same day.

## 2026-12-14 — Saved cards show their expiry (QA M9)
Card rows (Payment, Ride Summary picker) read "•••• 4242 · Exp 12/30" from the API's `expiryMonth`/`expiryYear` (`rowSubtitle`; number only when absent). A duplicate `POST /api/card` 400 ("This card is already saved…") already reaches the error toast as-is through `ApiErrorParser` (string `data`). Existing duplicates are deleted by the user in the app.

## 2026-12-14 — Overdue chip and automatic cancellation (QA M6)
Bookings now send `isOverdue` (still `scheduled` 15+ min after pickup). Trip cards and Trip Details show an "Overdue" `AppToneBadge` (warning tone) beside the status while the ride hasn't started (`TripEntity.showsOverdue`). The backend also cancels rides not started within 2 h of pickup (`cancelledBy: system`), so `CancelledBy.system` now reads "Cancelled automatically" and the API's reason row explains why. Driver app: done the same day.

## 2026-12-14 — Profile menu as cards
Profile rows follow the new design (cards, centred header). Disclaimer/terms/policy/help rows kept, though the design shows only five.

## 2026-12-14 — Signed-out dialog uses the design's illustration
The session-end dialog now matches the design: artwork via the new `AppDialog(illustration:)` (shown as-is, no badge), button "Log In Again". Text is generic ("You've Been Logged Out") instead of the design's "Logged In Elsewhere": a 401 can also be a plain expiry, so the app can't know another device was used.

## 2026-12-14 — Session end on 401: stop, cancel, explain
A login on another device kills this device's token; there's no backend event, so a 401 with a failed refresh is the signal. `UnauthorizedInterceptor` now runs `onSessionEnding` (MQTT disconnect) **before** `clearSession`, then `onSessionExpired`: `AuthTokenInterceptor.cancelInFlight()` cancels every authenticated request (they share a session `CancelToken`), and a signed-out dialog explains why, shown one frame later so the redirect to sign-in doesn't drop it. The failed request is rethrown as a cancel, so screens don't also toast. Driver app: done the same day; there `onSessionEnding` also stops location publishing.

## 2026-12-12 — Bloc observer logs types only (QA L12)
`AppBlocObserver` logged each full state. That dumped user data, and free text with line breaks (a trip note) split the entry into untagged lines that looked like stray debug prints. It now logs `Bloc: OldState → NewState` types only.

## 2026-12-12 — MQTT socket errors stay inside the realtime service (QA H4)
`mqtt_client` leaves some socket errors unhandled (a write to a dead socket fails `Socket.done`), so losing the network sent a `SocketException` to the bootstrap zone handler. `MqttRealtimeService` now creates each client in a guarded zone: those errors are logged (`MQTT`, warning) and handled as a lost connection with the usual backoff retry. The updates stream has an `onError`; a test injects a fake client.

## 2026-12-12 — QA medium fixes (status bar, profile photo, booking wait, sheet buttons)
`AppScaffold` always declares a status-bar style (`systemUiStyle`, default dark) and map screens declare dark, so a popped dark screen's style no longer sticks. Profile: only the title bar is pinned; the photo band scrolls under it (`ProfileAvatarBand`). Booking shows a blocking "Booking your ride…" overlay. `AppDraggableSheet` reports silent size changes too (controller, after the frame).

## 2026-12-12 — Connectivity alerts wait for a settled status
`InternetService` alerts only after the status holds for `AppConstants.connectivityAlertDelay` (2 s), and "back online" only after an offline alert, so the launch-time none → wifi flap shows no toast. "Back online" also needs a TCP connect to the API host (`apiBaseUrl`, `AppConstants.reachabilityTimeout`), because a network type doesn't guarantee internet access (connectivity_plus docs); no extra package. Driver app: same fix needed in its `internet_service.dart` (follow-up).

## 2026-12-12 — Dead and driver-only code removed
Removed `AppRole` / `AppConstants.appRole` and the driver `appType`s (`androidD` / `iosD`) from `AppVersionPlatform`: this app only sends `android` / `ios`. Also removed unused `ApiResponse<T>`, `PaginationModel`, `SvgUtils` (SVGs go through `UniversalImage`), the empty `DownloadService` stub, `UiUtils.enterFullScreen` / `exitFullScreen` / `runAfterFrame`, `CardUtils.formatExpiry`, `context.screenSize` / `screenHeight`, `AppConstants.defaultScrollPhysics` and 7 unused ARB strings. Driver app: keeps its own copies; nothing to mirror.

## 2026-12-12 — Social login on native SDKs
Google / Apple sign-in use `google_sign_in` and `sign_in_with_apple` (no Firebase) behind `BaseSocialAuthService`. A provider with empty env keys is off with a readable error. `social/login` has no response example: `isNewUser` is read from the body or `data`; a new rider adds a mobile (`SocialPhoneScreen`, `UR` code) and the call is repeated. `mobile` is sent as `+digits` like the other auth calls (doc says number). The API trusts the provider id without a token check: asked of the backend. Setup: `social-login-setup.md`. Driver app: no social login, nothing to mirror.

## 2026-12-12 — Map marker chips show the address
`AppMapMarker.detail` adds the address under the caption on every map (speech bubble with an arrow; border yellow, black for drop-off; lines from `AppConstants.mapLabelAddressMaxLines`); Home reverse-geocodes the current position via `BaseMapsService.addressAt`. `mapLabelMaxWidth` 160 → 150.
`AppConstants.showMapLabels` turns the chips off on every map.

## 2026-12-12 — `driverDetails` and the ratings are typed on the booking
`TripDriver` / `TripDriverModel` moved to the booking feature as `BookingDriver` / `BookingDriverModel`. `BookingEntity.driver` and `BookingRating.driver` use it instead of a raw map (null until a driver is assigned), and `TripEntity.driver` takes it as is. Likewise `TripRating` / `TripRatingModel` moved to the rating feature as `RideRating` / `RideRatingModel`, used for `ratingByUser` and `ratingByDriver` (null until rated; the latter is still never shown to the rider). The cached JSON is unchanged.

## 2026-12-11 — PDFs iOS refuses open in the web viewer
iOS in Lockdown Mode refuses every PDF in a WebView (WebKit error 102), so Terms/Privacy showed Retry forever. `AppWebViewScreen` now reloads such a PDF in `DocumentViewerEndpoints`, as Android does; other iPhones still load it directly. Done in both apps.

## 2026-12-11 — Static pages get their URL from the API
`features/static_pages` calls `GET /api/webview?status=` and opens the returned `url` (developer request; replaces loading the `/:status` redirect). The URL is cached per page and checked on every open, since a new file means new terms. A `url` without a scheme gets `https://`; an empty `data` shows the error with Retry. The pages are PDFs, which Android's WebView can't show, so there they open in Google's web viewer (`DocumentViewerEndpoints`, public files only); iOS loads them directly. A PDF package would avoid the third party but needs approval. Follow-up: mirror to the driver app.

## 2026-12-11 — Refreshed push tokens are sent; tapped pushes update screens
`FcmNotificationService` sends a refreshed FCM token with `PUT /api/users {deviceToken}` while signed in (login sends it otherwise); before, pushes could stop until the next login. Tapped pushes are also published on `pushes`, once each. From `customer-fixes.md` #28.

## 2026-12-11 — Buttons may grow with larger text
`AppSizes.buttonHeight` (52) is now a minimum: from about 1.7× text the label was cut off. At normal text sizes nothing changes. From `customer-fixes.md` #40; the driver app already has it.

## 2026-12-11 — Chat messages are capped at 1000 characters, rating feedback at 500
The composer had the common 200 limit, too short for a message (developer request; the API doc gives no limit, the developer confirmed the backend accepts both). It uses `AppConstants.chatMessageMaxLength`, with no counter so the pill keeps its height (`CustomFormField(showCounter: false)`). Rating feedback matches the booking note: 500 with a counter (`AppConstants.ratingFeedbackMaxLength`).

## 2026-12-11 — Dashboard tab app bars are 48 high
The 64 dp bar is sized for the back button, which tabs don't have, so Trip History and Profile looked too tall (developer request). `AppAppBar(centerTitle: true)` and `ProfileHeader` use `AppSizes.tabAppBarHeight` (24 title line + 12 above and below). Screens with a back button stay 64.

## 2026-12-11 — Field text uses a 20px line
Home's rotating hint was cropped: field text had the design's 100% line height (14px), but Poppins glyphs need 1.4, so any clip (rotating hint, ellipsis, scrolled text) cut them. `AppTextStyles.input` now has a 20px line and `AppSpacing.input` shrinks to match, so one-line fields stay 52. One-line captions that ellipsize (app bar subtitle, conversation preview, person header details) use the 140% line.

## 2026-12-11 — Larger text is one step smaller
The large text looked too big (developer request). Every size above Body drops one step in `AppTextStyles`: Heading 1 32 → 28, Heading 2 24 → 20, Large Text 18 → 16, button 16 → 14. Body (14) and captions (12) stay, for readability. Weights are unchanged. This overrides the stylesheet sizes and the earlier 16/500 button spec.

## 2026-12-11 — Skeletons fade out over the content
Content flashed when a shimmer ended: the package's cross-fade makes both sides half transparent midway, and lists cut to an entrance that starts blank. `SkeletonSwitcher` (`core/motion`, used by `skeletonize()`) shows the content at once and fades only the skeleton on top; an `EntranceAnimation` inside is skipped after a skeleton. Photos in `UniversalImage` do the same. Skeleton colours now follow the app theme, not the phone's dark mode.

## 2026-12-11 — Cancel / reject are red text links
On Trip Details (was a red button) and Active Ride (was a yellow link), Cancel now looks like the booking confirmation's: a red `AppTextLink` below the primary button, so it reads as low priority. Confirmation steps (dialogs, Cancel Ride screen) keep their buttons. Keys unchanged. Rule in `rules.md`.

## 2026-12-11 — Trip History: new and updated rides on top
Both tabs sort by `updatedDate` desc again (asked for; replaces the pickup-time sort from customer-fixes #24). Live MQTT updates also move the card to the top, so the order is the same before and after a refresh.

## 2026-12-11 — Trip History loads further pages on scroll
`TripHistoryCubit.loadMore(tab)` appends the next page; new upcoming trips get their booking topic like the rest. The offset is not plain `items.length`: trips added locally (new booking, ride just ended) don't count and bookings without a date do, so no ride is skipped. Only the first page is cached. Rides booked outside this app are still announced by push only (no per-user topic, see `docs/api/mqtt_backend.md`, Open).

## 2026-12-11 — Floating ride card on the dashboard
`OnTripCards` floats over all tabs for rides under way (`TripStatus.isUnderway`: driver on the way, arrived, on trip). `TripHistoryCubit` moved up to `DashboardShell`, shared with Trip History, so both show the same live trips. At dashboard start it fetches only when no trip is stored; stored trips follow their booking topics. The shell gives the card's height to the tabs as their bottom inset, so tabs use `AppScaffold(safeBottom: false)` and end their scroll view with `context.bottomInset`. The carousel moves on its own (asked for), except with reduced motion or a screen reader.

## 2026-12-11 — Unknown routes show "Page not found"
The router's `errorBuilder` shows `PageNotFoundScreen` instead of go_router's default error page. The session redirect skips unknown locations (`sessionRedirect`), otherwise a signed-out user would land on Welcome without an explanation. The button goes back, or through `/splash` (Home or Welcome by session) when there is no previous screen, labelled "Back to Home" or "Back to Welcome" to match. A notification tapped there goes home first, then opens: go_router can't push onto an error page.

## 2026-12-11 — Large assets are precached at app start
Same as the driver app: `bootstrap.dart` starts `UiUtils.precacheAssets(PrecacheAssets.paths)` right after binding init, unawaited, so decoding overlaps storage/Firebase/DI and launch isn't delayed. It no longer needs a `BuildContext`. Map markers are left out: the native map loads them itself, not through the image cache.

## 2026-12-11 — The camera-refit button shows the whole trip
The refit button now fits the route, pickup, drop-off and driver on every map. Before, `AppMap` fitted only the route line when there was one (a car or pin off the line could be cut off), and Active Ride zoomed onto the driver alone. `AppMap.fitPoints` is the one place that picks the points, so automatic fits use it too.

## 2026-12-11 — Detail row values use the free space
`AppDetailRow` capped its value at 40 % of the row, so a date and time wrapped beside a short label. The value now gets everything the label leaves free; 40 % is only its minimum beside a long label.

## 2026-12-11 — A moved map pin is redrawn, not moved
On the booking map the pickup pin stayed at its old place after a new pickup was chosen, although the right position was sent to the map plugin. `AppMap` now puts a pin's point in its marker id, so a move is a remove + add (adding always showed up). Gliding markers (the car) keep one id. The booking route is also cleared as soon as a place changes, so the camera fits the new places, then the new route.

## 2026-12-11 — Tighter text field sides
Text fields have 16 dp at the start/end instead of 24, requested by the developer. Content, `FieldIcon` and the `PhoneField` prefix share one token, `AppSpacing.inputHorizontal`.

## 2026-12-11 — Focused fields clear the keyboard
A focused field keeps at least 50 dp above the keyboard (`AppSpacing.keyboardGap`, 64). Flutter reveals only the cursor line + 20, so `CustomFormField` and `OtpField` set `scrollPadding` for the whole field, and a scrollable `AppScaffold` without a `bottomAction` adds the same room at its end while the keyboard is open. The chat composer stays docked on the keyboard.

## 2026-12-11 — Pickup needs an address
When the current location's address can't be looked up, the booking pickup stays empty (it used to be a place with a blank address, shown as "Current Location", which passed validation). Continue then shows the pickup error and Choose your Ride doesn't open.

## 2026-12-11 — No leading gap in a padded AppScaffold
`AppScaffold` already adds 16 dp under the app bar, so screens don't start their body with an `AppSpacing.vGap…` (removed from 14 screens). Only `padded: false` bodies and sheets add their own.

## 2026-12-10 — Checkbox rows have no touch-target slack
`AppCheckbox` dropped its 48 dp minimum height: the 12 dp of empty space above and below the 24 dp box made checkbox rows look far apart. The row is now as tall as its content and screens set the gaps with spacing tokens (booking request: 16 dp around and between the checkboxes, 24 dp before the Request button). Every checkbox has a label, so the whole row stays the tap target. Follow-up: driver app.

## 2026-12-10 — In-app web pages and image viewer
Static pages (Terms, Privacy, Copyright, Help, Refund, Disclaimer) load `GET /api/webview/:status` straight into `AppWebViewScreen` (`webview_flutter`); the API redirects to the page, so there's no fetch. `TERMS_URL` / `PRIVACY_URL` env keys removed: the backend is the single source. Pattern from the Zippiee driver app (`docs/architecture/webview-reference.md`) without its cleartext/ATS exceptions, user-agent override, URL polling or `setState`. Photos open in `ImageViewerScreen` (`InteractiveViewer` + `UniversalImage`), not a WebView, to keep the disk cache. Both routes are open signed in or out (`CommonRoutes.open`). Only Terms/Privacy have an entry point (sign-up); the other pages wait for a design. Follow-up: mirror to the driver app.

## 2026-12-10 — App update check (shared with the driver app)
`features/app_update` calls `GET /api/version/check` on every launch (not cached: a stale "force" would block an updated app; a failure means no prompt, so the app never blocks offline). `appType` comes from `AppConstants.appRole` (`AppRole.customer` here, `driver` in the driver app → `androidD` / `iosD`); the rest of the feature is identical in both apps. `AppUpdateGate` wraps the router content and waits until the app leaves the splash. Forced: `UpdateAvailableDialog(force: true)` (new `AppDialog.dismissible: false`) and it comes back after each store visit. The server's `message` replaces the design text when sent. Store links: Play from the package name, App Store from the new `APP_STORE_ID` env key (empty → error toast). The doc has no response example: flags are read from `data`, or from the body if unwrapped.

## 2026-12-10 — Live tracking: smooth car, shrinking route, one route call per leg
Active Ride shows one leg at a time (`TripStatus.routeLeg`): driver → pickup while assigned / en route, then pickup → drop-off from `driverArrived` (hourly: no route after the pickup). Each leg is fetched once and cached per trip (`TripRouteCubit`). Each MQTT fix cuts off the travelled part locally (`RouteProgress`). Matching only goes forward, first within 300 m ahead, so a loop or GPS noise never removes the route ahead. Off the route (> 50 m) the line stays (rerouting removed 2026-12-15). Only route changes are written to the cache, not progress. Fixes: invalid / `0,0` dropped (repository), moves under 5 m are jitter, heading falls back to the bearing between fixes, and a stopped car keeps its heading. `AppMap` glides at ~10 FPS, snaps jumps over 500 m, and no longer moves the camera when only the car moves. Thresholds: `TrackingConstants` (shared with the driver app). Follow-up: mirror to the driver app (its car comes from its own GPS, never the customer's location).

## 2026-12-10 — Rate Driver
Active Ride and Trip Details show "Rate your driver" while `TripEntity.canRateDriver` (completed, no `userRatingId`, not `isRatingSkippedByUser`). Rate Driver follows the driver app's Rate Rider (ported `AppRatingBar`, tip chips are the app's `AppChip`); Submit/Skip close back to the opener. The response's `data` is the updated booking: it is published on `BookingUpdatesUseCase`, which updates Trip Details and the Trip History list without a fetch (only a response without a booking re-reads it). Active Ride now shows the driver as a car (`AppMapMarkerType.driver`), not rotated yet (fixes carry no heading). Feedback-question chips are added because the API offers `customQuestions`, though the design doesn't show them. Questions come from `data.questionList[]` (every field parsed, sorted by `sortOrder`). Open: the profile's `ratingPendingBookingId` prompt isn't built.

## 2026-12-10 — Chat: messages lost in a disconnect are sent again
MQTT uses a clean session, so a frame published just before the connection drops is lost and stayed `sending` forever. `ChatCubit` tracks what is awaiting the broker's echo on the current connection. On reconnect it re-reads the newest page and republishes own `sending` messages the server doesn't have (same `messageId`). One older than that page can't be checked and becomes `failed` (manual retry), so the server never gets a duplicate.

## 2026-12-04 — Cancelled trip: payment outcome on Trip Details
`TripEntity` now carries the booking's cancellation time, reason, refund amount / %, fee % and `voidOriginalHold` (as `holdReleased`). Refund and fee-payment statuses show as tone badges (`AppDetailRow.valueTone`; tones live on `RefundStatus` / `TransactionStatus`). Banner: "Cancellation fee unpaid" (fee + `transactionStatus: failure`) or "Card hold released" (no fee, refunded or hold voided). Bank-delay wording is generic; no timeframe is documented.
Trip History opens Trip Details for a cancelled trip (not the Cancelled Ride view). Cancelled Ride now opens with the trip built from the cancel response (`CancelTripState.cancelledTrip`), shows the real fee ("A cancellation fee of $15 was charged." / "No cancellation charge") and has "View trip details".

## 2026-12-03 — Cancel returns the cancelled booking
`POST /api/booking/cancel` → `data` is the full booking (no example in the API doc; taken from a live response). Parsed with `BookingModel` into `CancelTripState.booking`. `cancelledBy` and breakdown `unit` stay strings (values not documented).

## 2026-12-03 — Every response field is parsed
Developer rule: models parse all fields, used or not (rule in `rules.md` → API integration). Done for vehicle summary (`VehicleOption`), fare estimate (`FareEstimate` + `FareBreakdownItem`, kept on the vehicle), cards (`PaymentMethodEntity`) and booking create (`BookingEntity` with `BookingFare` / `BookingPayment` / `BookingCancellation` / `BookingDispatch`). New enums from the API doc's value lists: `VehicleType`, `FareComponentType`, `DriverStatus`, `DispatchStatus`; `BookingStatus` gains `rescheduled`. Open (no values in the doc, kept as strings): vehicle/card `status`, `paymentStatus`, `transactionStatus(ForTip)`, `refundStatus`. Shapes not documented, kept as raw maps: `sourceDestHistory`, `extendedHoursHistory`, `couponDetails`. A booking's `expiryYear` is 2-digit (`"30"`) while a card's is 4-digit.

## 2026-12-03 — Cards: no list refetch after add or delete
`POST /api/card` returns the saved card in `data`, so Payment adds it to the list locally (`PaymentMethodsCubit.added`); delete removes it locally. `GET /api/card` runs only on open and as a fallback when the add response has no card. (Superseded below: every card field is now parsed.) Rule added: "No refetch after a change".

## 2026-12-03 — Java deprecation warnings shown in full
`android/build.gradle.kts` adds `-Xlint:deprecation` to every `JavaCompile` task, so runs list each deprecated API use rather than javac's "Recompile with -Xlint" note. It's in Gradle because Flutter run configs can't pass javac flags. The warnings come from plugin code, are informational, and don't fail the build. Driver app: mirror as a follow-up.

## 2026-12-02 — iOS permissions: Info.plist keys
iOS plugins build through Swift Package Manager, so `permission_handler` turns permissions on from the `NS*UsageDescription` keys in `Info.plist` (camera, photos, microphone, location). Add any new permission there (the Podfile macros fallback was removed 2026-12-10). After changing them, clear DerivedData.

## 2026-12-02 — Profile photo saves on its own
`ProfileRepository.updateProfilePhoto` uploads via `BaseFileUploadService`, then PUTs only `profilePic`. The cubit reports it on a separate `photoStatus`, so a photo change never pops the Edit Profile screen or clashes with Save Changes.

## 2026-12-02 — File upload is a core service

- `BaseFileUploadService.uploadImage(path)` → URL (`core/services/file_upload_service/`, `S3FileUploadService`, lazy singleton) so any feature can upload without its own data source.
- Uses the fast `POST /api/s3upload/image-upload` (multipart field `image`, public): the URL comes back before the S3 upload finishes and can 404 briefly, or for good if the upload fails. Switch `ApiEndpoints.imageUpload` to `image-upload-sync` if that bites.
- The body is sent as `text/plain`, so the service decodes a string body itself.

## 2026-12-02 — Sign-up: availability → OTP by mobile → register

- Submit: `POST /api/users/verify` `{email, mobile}` (400 with the reason if taken), then `POST /api/otp/create` type `UR` (`AuthRepository.requestSignUpOtp`). The verify screen gets the form through `VerifyOtpArgs.signUp`; after `/api/otp/verify` it calls `POST /api/users` with the `otpToken`, which starts the session.
- Register returns the token in the `Authorization` header like login (shared parsing; no token is an error). `VerifyOtpState.otpToken` is kept so a failed register retries without re-verifying the used code.
- Removed the placeholder `verifyEmail` endpoint; `verifyResetOtp` is now `verifyOtp` (all purposes).

## 2026-12-02 — Forgot password uses the OTP APIs by mobile

- As in the collection: send code `POST /api/otp/create` `{mobile, type: "FP"}`, verify `POST /api/otp/verify` `{mobile, otp, type}` (`data.token` is the `otpToken`), reset `POST /api/auth/password/reset/mobile` `{mobile, newPassword, otpToken}`. `otp` and `otpToken` are sent as numbers. `OtpPurpose.apiCode` holds the customer types `UR`, `UU`, `FP` (the driver app uses `DR` / `DU` / `DFP`).
- Every `mobile` sent to the API starts with `+`: the phone field takes digits only (country code included) and request models use `String.toApiMobile` (`AppStrings.phonePlus`).
- The forgot-password screen asks for a phone number. `VerifyOtpArgs.recipient` holds the number, and the OTP params/events carry `mobile`.
- Kept inside `auth` (no separate `otp` feature yet). `AppConstants.otpLength` is 4. Resend for every purpose hits `/api/otp/create`. Sign-up uses the same flow by mobile (entry above).

## 2026-12-02 — Login token comes from the `Authorization` response header

- `POST /api/auth/login` returns the user in `data` and the raw JWT in the `Authorization` response header. The app sends it back as `Authorization: <token>`, with no `Bearer` prefix, which is what the backend expects. `ApiService.postWithHeadersApiService` returns the body together with the headers (`ApiRawResponse`).
- There is no refresh endpoint, so the stored refresh token is empty, `refreshToken()` returns false, and a 401 signs the user out. `deviceToken` is a TODO.
- `version` comes from the new `BaseAppInfoService` (`package_info_plus`, approved by the developer). It is read once at startup (`registerSingletonAsync`) and shown in the startup report.
- Follow-up (driver app): send the raw token the same way, and add `postWithHeadersApiService` and `BaseAppInfoService`.

## 2026-12-02 — `PressableContainer` drops the press when its route is covered

- A tap that pushed a screen left the press animation paused (covered routes mute their tickers), so it replayed on coming back. The press now resets instantly once the route isn't current, and the tap handler no longer awaits a cancellable animation.
- Follow-up (driver app): same fix in its `PressableContainer`.

## 2026-12-02 — App enums in `core/enums`

- App enums (`TripStatus`, `TripHistoryTab`, `OtpPurpose`, `OtpChannel`) moved to `core/enums/`; each enum's UI text/tone/colour extension lives in the enum's own file (developer's call), so `core/enums` imports Flutter and l10n. `ApiStatus` stays in `core/network` (developer's call); widget-variant and token enums stay with their owner.
- Follow-up (driver app): same rule and `enums_location_test.dart`.




## 2026-12-01 — Dashboard tabs

- `StatefulShellRoute.indexedStack` keeps tabs alive; the tab index comes from go_router, so no Cubit.
- Logout moved Home → Profile (`home_home_logoutButton` → `profile_profile_logoutButton`, approved).
- Removed `core/services/navigation_service/navigation_args/` (empty barrel; args live in `features/<f>/presentation/args/`) and the `bottom_nav_bar_wrapper.dart` stub (replaced by `DashboardShell`).
- Follow-up (driver app): its own tab shell when its design arrives.

## 2026-12-01 — Bottom nav bar (`feature/2026-12-01-dashboard-bottom-nav`)

- **Height 88, not 90.** The design's 90 includes the iOS home-indicator area and is off the 4px grid. The bar is `max(88, bottom inset + 64)` tall: 88 with no inset, and it grows only when the inset would squeeze the tabs.
- **No home-indicator handle.** The black handle in the design is the iOS system indicator, not part of the bar.
- **Top border via a non-uniform `Border`** (top/left/right, same colour) with `AppRadius.navigationBar`; Flutter paints it because the visible colours are uniform.
- **Icons go through `UniversalImage`** (tinted with `color:`). The first version called the generated `.svg()` directly, which breaks the images rule.

## 2026-12-01 — Mute API switch in env
- `MUTE_API` (`true`/`false`) in `env/.env.<flavor>` replaces the hard-coded `_muteApiSwitch` in `EnvironmentConfig`. `muteApi` is still forced off in production. Change the env file and rebuild (envied values are compiled in).
- Driver app follow-up: mirror the key if it gets mock data sources.
## 2026-12-01 — Temporary API mute for screen testing
- `EnvironmentConfig.muteApi` (`MUTE_API` in `env/.env.<flavor>`, see the entry above) makes features use offline mock data sources, so every screen can be tested without a backend. It is always off in production, and startup logs a warning while it's on.
- Auth: `AuthMockRemoteDataSource` implements `AuthRemoteDataSource` (swapped in `inject_auth.dart`). Every call succeeds after `AppMotion.slower`, any email/password/OTP is accepted, and login/verify return a fake session, so routing works end to end.
- New features with an API follow the same pattern: a `<Feature>MockRemoteDataSource`, chosen in `inject_<feature>.dart` by `muteApi`.
- **Follow-up:** set `MUTE_API=false` once the backend is ready.

## 2026-12-01 — Themed interactive toast
- `ToastAlertService` now shows the app's own `AppToast` (`core/widgets/status/`) through `toastification.showCustom` instead of the package's built-in styles (replaces the 2026-12-01 port note that used its type styles).
- Look (updated 2026-12-02): full-width card (`ToastificationConfig.itemWidth: double.infinity`, `AppSpacing.hMd` side margin) tinted with the tone colour (`AppOpacity.toneContainer` fill over `surface`, `AppOpacity.toneBorder` hairline border), bold title in `onSurface`, message in `onSurfaceVariant` (2 lines max each), a quiet 12 dp ✕ (`onSurfaceVariant` at medium emphasis, 24 dp tap area) pinned to the top end, level with the title, `AppRadius.rMd`, level-3 shadow, top-centre, one toast at a time. The countdown still runs (hold to pause) but has no bar.
- Interactive: swipe sideways or ✕ to dismiss; press and hold pauses the countdown (a `Listener` on pointer down/up, so no tap handler is added); closes itself at the end. The countdown is an `AnimationController` in `AppToast`, so no package timer is set; a swipe dismisses without the package's exit animation (the card is already gone).
- No type icons: none are provided. The tone dot carries the meaning. If icons are wanted, they need to be supplied as assets.

## 2026-12-01 — Field errors in red
- Updated 2026-12-01: text field error outline (normal and focused) and error message are red (`colorScheme.error`), matching the OTP boxes' error state (border, message). Yellow (`colorScheme.tertiary`) is only the focus outline.

## 2026-12-01 — Neumorphic circle button
- `AppCircleButton` (back, dialog ✕) is 44 dp and gets its raised look from `flutter_neumorphism_ui` (`FlutterNeumorphism`), added at the developer's request.
- Review of the package: it defaults to 16 px padding (would shrink the icon), a hard-coded colour (`0xFFE8EDF2`) and a raw `GestureDetector` for taps. We pass `padding: EdgeInsets.zero`, theme colours (surface; shadow at `AppOpacity.dragged`) and depth `AppElevation.level4`, and never pass `onTap`: taps stay on `PressableContainer`.
- The design's faint gradient and white rim stay as the inner decoration (the package paints a solid colour only).

## 2026-12-01 — Text field default style

- Pill fields, 52 high (`AppSizes.inputHeight`), 1px border, content padding `AppSpacing.input` (16 start/end since 2026-12-11, was 24; top/bottom = (52 − 14 text line) / 2 = 19, so the field box itself is exactly 52), set once in `CustomInputDecorationTheme`. (An earlier `constraints: minHeight 52` only padded the whole decorator: the box stayed 48 and the extra went below it.) `CustomFormField` / `AppSelectField` no longer override it. The design's `padding-right: 158` is Figma filler for the hint width, not real padding, so the end padding matches the start.
- Enabled border is the light outline (`outlineVariant`); only the focused border is the accent yellow (`colors.tertiary`, `AppSizes.focusOutline`). The cursor/selection colours are yellow via `textSelectionTheme`. Error borders are unchanged.
- Field text and hint use `AppTextStyles.input` (14 / 500, 20px line since 2026-12-11). Leading and trailing icons are `FieldIcon` (20px `AppSizes.fieldIcon`, 16 from the edge since 2026-12-11, 8 gap = the design's `gap`); `CustomFormField.prefixIcon` is an asset path; `suffixIcon` is a `FieldIcon` (with `onTap` for the password eye, so its padding is tappable too).
- Field icons all go through `FieldIcon(path)`, which draws the asset in a fixed 20×20 box (`BoxFit.scaleDown`, so each asset keeps its designed size; the box sets the size because the SVG renderer derives width from height and wide assets overflowed) in `onSurfaceVariant` grey, so leading and trailing icons always match. The provided `phone`, `lock`, `eye_slash`, `arrow_down` and `person` SVGs had a baked-in 50% fill/stroke opacity that made them lighter than `email`/`eye` under the same tint; it was removed so the tint alone sets the colour (the avatar placeholder uses the same grey).

## 2026-12-01 — Welcome matches the design; button text and icons

- **Welcome intro:** the provided `welcome_intro.svg` (title, subtitle and illustration in one image) replaces the text title and subtitle, matching the design exactly ("planned" yellow, "ahead" black). It has a screen-reader label built from the existing ARB strings, so it stays accessible and translatable for screen readers.
- **Button text:** `AppTextStyles.button`, 14/500 since 2026-12-11 (was 16/500, developer spec; the stylesheet had no button style). **Button icon:** 20 dp (`AppSizes.iconSm`).
- **Auth logo:** the provided `auth_form_logo.png` (402 × 255, 3x of 134 × 85; dark text for white screens), height 84 (`AppSizes.authLogo`).

## 2026-12-01 — Auth screens and routing

- **Screens are built only from shared components**, plus a DRY `AuthFormLayout` (back, logo, header, scrollable form). One common `VerifyOtpScreen` for sign-up and reset.
- **Router:** features expose their routes and the router composes them. The session drives redirects (`authState` + `authRedirect`). Login and email verification never navigate themselves; starting the session triggers the redirect to Home.
- **Splash:** `/splash` forwards immediately, because the native splash already covers start-up.
- **Home is a placeholder** (title + Logout via `LogoutCubit`, marked `cache: off`) until the Home feature exists.
- **Apple / Google:** buttons show "coming soon" until the sign-in packages are approved. Terms/Privacy open the env URLs via `UrlLauncherUtils.open`.

## 2026-12-01 — Auth domain + data, AuthService

- **Session:** `AuthService` (in the feature, `data/services/`) holds it in memory and persists it in **secure** storage (`KeyConstants.authSession`). It exposes `authState` (`ValueListenable<bool>`, added to `BaseAuthService`) so the router can redirect; the service never imports screens.
- **Refresh:** `refreshToken()` posts to `ApiEndpoints.refreshToken` with a **bare Dio** (not `ApiService`). `UnauthorizedInterceptor` retries on success and signs out on failure.
- **Logout:** a best-effort server call, then always `clearSession()` → `storageService.clearUserData()`.
- **DI:** `injectAuth()` registers `AuthService` and aliases it as `BaseAuthService`, which turns on Bearer tokens. The class-shape test now also allows service construction in `lib/features/*/inject_*.dart`.
- **Structure:** checked against pcs's auth **file layout** only (no code copied): one file per param and per request model, and blocs one folder per flow. Unlike pcs, `AuthService` lives in the feature, not `core/`, so core never imports features.
- **Endpoints** are placeholders (no backend yet), and responses accept `{data: {...}}` or a flat body.

## 2026-12-01 — App icon and native splash

- **Icon** (`flutter_launcher_icons.yaml`, all flavors): generated from `assets/ic_launcher/launcher_icon.png` **as-is**, per the package docs.
  - Android: legacy icons only. No adaptive icon, because the tool's adaptive mode adds an inset and a separate background layer, which changed the artwork. The earlier adaptive files were deleted.
  - iOS: `remove_alpha_ios` is kept, since the App Store rejects icons with transparency. The transparent corners are filled with the icon's own `#000000`; iOS masks the corners, so nothing visible changes.
- **Native splash** (`flutter_native_splash.yaml`): the launcher icon centred on `#000000`. That's the icon artwork's own black, so no square edge shows; it's the token `AppColors.splashBackground`. The splash was first made with `app_logo.png` on `#0F0F0F`, and changed to the launcher icon at the developer's request.
  - Android 12+ crops the splash icon to a circle, so it uses `assets/splash/android12_logo.png` (the launcher icon padded to 1386 px; not bundled).
  - The Flutter `SplashScreen` draws the same icon at `AppSizes.splashLogo` (231 dp = 924 px @4x) on `AppColors.splashBackground`, so the hand-over is seamless. Status bar icons are light.
- **Generator issues, reviewed before committing:**
  - `flutter_launcher_icons` 0.14.4 replaced `ASSETCATALOG_COMPILER_GENERATE_SWIFT_ASSET_SYMBOL_EXTENSIONS = YES` with `AppIcon` in `project.pbxproj`. That's a tool bug; the file was reverted, since the AppIcon name was already correct.
  - `flutter_native_splash` reformatted the whole `Info.plist` just to add `UIStatusBarHidden = false`, which is the iOS default. Reverted.
  - **When re-running either tool, revert those two files.**
- **Splash widget key:** `splash_splash_appNameText` now sits on the logo's semantics (it's read as the app name). The value is unchanged, so no QA key was renamed.

## 2026-12-01 — Trip status colours

- The design's blue for "Driver assigned" isn't in the palette. The developer chose **gray (`AppTone.neutral`) for assigned and yellow (`AppTone.warning`) for pending**. No new colour token was added.

## 2026-12-01 — Logo, edit icon, backend images

- **Logo:** the transparent launcher icon is the Lux Enroute logo, so it was moved and renamed to `assets/images/app_logo.png` (`Assets.images.appLogo`). The launcher icon stays in `ic_launcher/`.
- **Edit icon:** `profile_image_edit.svg` (provided) powers `AppAvatar`'s edit badge.
- **Car images and bank/card logos come from the backend.** Show them with `UniversalImage.network(url)`, never as bundled assets.

## 2026-12-01 — No hard-coded text (rule + test)

- **All UI text comes from ARB** (`context.l10n` / `appL10n`), so every string is translatable and reviewable in one file. `AppStrings` holds only non-translatable symbols.
- **`no_hardcoded_text_test.dart`** matches string literals that start with a word in `Text`/`TextSpan`/`SelectableText` and in user-facing named parameters, across lines. Pure interpolation (`'${a} (${b})'`) and symbols are allowed.
- **Fixed:** the splash placeholder `'${appName} (${flavor})'` became `Text(config.appName)`, since the flavor banner already shows the environment.

## 2026-12-01 — `AppCircleButton` + `AppDialog`, dialog service contract changed

- **`AppCircleButton`** is the generic round button, so close and back share one look (design: the ✕ in the dialog corner). The presets carry the shared widget keys.
- **`AppDialog`** covers all three designs: destructive (Cancel Ride, Logout) and neutral (Delete Account), ringed or plain badge, optional red text action. The badge tints are the tone colour at `AppOpacity.dragged` / `disabledContent`, so no new colours.
- **`BaseDialogService`:** the stub's `showSuccessAlert` / `showErrorAlert` were replaced by `confirm()` → `Future<bool>`, since every design is a confirmation and toasts already cover success/error feedback. `AppDialogService` shows `AppDialog` on the global navigator and returns `false` when none is mounted.
- **Bug fixed in review:** `.back()` would have been announced as "Close".

## 2026-12-01 — `OtpField` without `pinput`

- **pcs used `pinput`; ours is built on Flutter's `TextField`,** under the no-new-packages rule. One invisible field drives the drawn boxes, so keyboard, paste, backspace and SMS autofill stay native.
- **Reviewed from pcs and fixed:**
  - the length was hard-coded to 6 (now `AppConstants.otpLength`);
  - sizes and border width were raw numbers (now tokens: `AppSizes.otpBoxHeight`, `AppRadius.otpBox`);
  - the active colour was primary at 20 % (now the design's yellow `tertiary`).
- **Bugs fixed in our own first draft:**
  - `focusNode` is now required, since the highlight needs it;
  - validation reads `controller.text`, not FormField's stale copy;
  - a tap keeps the caret at the end, so digits are never inserted mid-code.
- **Not built yet:** the "Resend code in 00:00" timer, which comes as its own component.

## 2026-12-01 — Text fields: `CustomFormField`, `EmailField`, `PasswordField`

- **Design:** pill fields with a light outline. Following the token rule, `AppRadius.input` was remapped to `rFull` and the theme's enabled border set to `outlineVariant`, so no call site changes.
- **The label and the text use Body (14/400),** since the stylesheet has no separate label style.
- **From pcs:** the `nextFocusNode` pattern, reviewed before adopting. pcs owned focus inside the field; here the screen owns and disposes the nodes.
- **Password visibility** uses a `ValueNotifier` (no `setState`) and is disposed. The toggle is a `PressableContainer` with a widget key and screen-reader label.
- **Strings** are in the ARB file (`kEmailAddress`, `kEnterYourEmail`, `kPassword`, `kEnterYourPassword`, `kShowPassword`, `kHidePassword`).
- **"Forgot password?" link:** not built yet; it comes with the text-link component.
- **New rule:** code from elsewhere is reviewed for bugs before it's added.

## 2026-12-01 — One loader: `AppLoadingIndicator`

- **Fills the existing stub:** a Material circular indicator with size tokens (16/24/48), a 2 dp stroke, and the theme's primary colour by default; `.page()` centres it.
- **Every loading state uses it.** `AppButton` was switched over, and `single_loader_test.dart` bans raw progress indicators elsewhere.

## 2026-12-01 — `AppButton` (components design, branch `feature/2026-12-01-components-design`)

- **Built from the three designs:** primary (black), destructive (red) and secondary (light gray + border, used for social buttons with an icon). All pills, 56 dp tall, labelled in Large Text 18/500.
- **A custom widget on `PressableContainer`,** not themed Material buttons, so every button has the same press-scale feedback as other tappables.
- **The border colour isn't in the palette,** so it uses the theme's `outlineVariant` (black at 12 %).
- **Loading** cross-fades to a spinner through `AppAnimatedSwitcher`. **Disabled** is dimmed to 38 %.
- **Screen readers** read it as one button via `MergeSemantics`.
- **Not built yet:** the "OR" / "or continue with" dividers and the "Sign Up" text link, which come in later components.

## 2026-12-01 — Build scripts, flavor banner, startup report, focus-node rule

- **`tool/run.sh` and `tool/build_flavor.sh`** (+ `flavor_common.sh`) are ported from the Zippiee driver app. They accept short flavor names (`dev`/`prod`), check the env file (it exists, `FLAVOR` matches, `API_BASE_URL` isn't the placeholder) without printing values, and run `build_runner` first, because `envied` bakes values in at codegen time and a stale build would ship old env values. Extra args pass through to Flutter. Zippiee's iOS env scripts weren't needed: our scheme pre-action already writes `DartDefines.xcconfig`.
- **Flavor banner:** Flutter's `Banner`, DEV or STAGING, yellow (`tertiary`) at the bottom-right for both (the developer's choice). Production shows nothing. Flutter's DEBUG ribbon is off, since it occupied the same corner. Widget key `common_shared_flavorBanner`.
- **Startup report:** `ServiceLocator.logStatus()` (see clean-architecture → Logging). The lazy-instance check is wrapped, because GetIt throws for services registered eagerly.
- **Focus nodes and controllers:** owned by the screen's `State`, passed down, always disposed. `disposables_test.dart` enforces this.
- **Orientation:** nothing is added (no lock, no rule), at the developer's request.
- **pcs reference location:** `~/Documents/Personal/pcs`, used only when asked (docs/project/rules.md → Reference projects).

## 2026-12-01 — Storage behind a contract: `BaseStorageService` + `HiveStorageService`

- Same structure as the alert service: `core/services/storage_service/` holds the `BaseStorageService` contract (`abstract interface class`), the `HiveStorageService` implementation and the barrel.
- DI registers `BaseStorageService` → `HiveStorageService().init()`, and the `storageService` shortcut is typed as the contract. Callers never depend on Hive, so the backend can change in one place, and tests or features can use a fake.
- The API is unchanged. Tests moved to `test/core/services/hive_storage_service_test.dart`.

## 2026-12-01 — Offline-first with HydratedBloc, Hive storage, built-in animations

- **Offline-first through HydratedBloc, with no local database and no response-cache layer.** Each feature bloc persists its data and restores it synchronously when created, so screens show the last data on the first frame, then refresh. This is faster and simpler than a network-level cache: no extra layer, and it's already a dependency. A file/Hive response-cache interceptor was designed but dropped in favour of this.
- **Two HydratedBloc storages.** The cache (default, feature blocs) is cleared on logout via `StorageService.clearUserData()`. Preferences (theme, locale) are kept. Without the split, a logout would also reset the user's theme and language.
- **Hive replaces `shared_preferences`** (`hive_ce`, the maintained community edition; it's already used by `hydrated_bloc`). Plain `Hive.init(path)`, so no `hive_ce_flutter`. Tokens stay in `flutter_secure_storage`.
- **Storage location moved to the app-support directory** (Hive in `hive/`, caches in `hydrated_cache/` and `hydrated_preferences/`). On iOS, Documents can show in the Files app.
- **Animations: Flutter built-ins only**, at the developer's request. Page transitions come from `ThemeData.pageTransitionsTheme` (fade-forwards on Android, Cupertino on iOS). `core/motion/` adds `EntranceAnimation` and `AppAnimatedSwitcher`. New `AppMotion` tokens: `toastDuration`, `entranceSlide`, `staggerInterval`, `maxStaggeredItems`, `stagger(i)`.
- **Removed again:** `animations`, `flutter_animate`, `cached_network_image` and `flutter_cache_manager` (which pulled in `sqflite`). Network images rely on Flutter's in-memory cache.
- **New rule: no new packages without the developer's approval.**
- **Enforced:**
  - `offline_first_test.dart`: feature blocs are `Hydrated*` or carry `// cache: off — reason`;
  - `no_raw_values_test.dart` (formerly `no_raw_spacing_test`): also bans raw `Duration(...)`. The toast's raw 3 s became `AppMotion.toastDuration`.
- **Follow-up (driver app):** same storage, caching and animation setup.

## 2026-12-01 — All widget keys in one folder: `lib/core/widget_keys/`

- Keys had been spread over `core/constants/`, each feature's `presentation/`, and an `app/` barrel, which was hard to find and looked inconsistent. Now **one folder** holds them all:
  - one file per feature (`<feature>_widget_keys.dart` → `<Feature>WidgetKeys`);
  - `common_widget_keys.dart`;
  - the barrel `widget_keys.dart`.
- Keys are plain constants and never import features, so they can live in `core/` without breaking the core→features rule. The `app/` barrel was removed.
- The generator scans only this folder. The rules test also checks that each file name matches a `lib/features/` folder (or `common`) and is exported from the barrel.
- Key values unchanged.

## 2026-12-01 — Widget key classes renamed to `…WidgetKeys`

- `CommonKeys` → `CommonWidgetKeys` (`common_widget_keys.dart`), `<Feature>Keys` → `<Feature>WidgetKeys` (`<f>_widget_keys.dart`), and `app/app_keys.dart` → `app/app_widget_keys.dart`. A bare "keys" name didn't say these are widget/`ValueKey`s, as opposed to storage keys (`KeyConstants`) or navigator `GlobalKey`s.
- **Key values are unchanged** (`common_…`, `splash_splash_page`), so QA's Appium tests and the mapping are unaffected.
- The generator now discovers `*_widget_keys.dart` / `\w+WidgetKeys`. The rules test is `test/architecture/widget_keys_rules_test.dart`.

## 2026-12-01 — Widget keys split per feature, collected in one place

- **`AppTestKeys` (single file) became `CommonKeys` + one `<Feature>Keys` per feature** (`features/<f>/presentation/<f>_keys.dart`). The `…Keys` suffix is the common naming and can't be confused with navigator `GlobalKey`s. Each feature owns its keys, there are no merge conflicts in one 1,000+ line file, and the keys stay `const`-usable. A nested facade like `AppKeys.auth.x` was rejected: Dart has no nested static classes, so it would need instance getters, which aren't `const`.
- **Still one place.**
  - Developers: `lib/app/app_keys.dart` re-exports every keys class (it's in `app/` because `core/` must not import features).
  - QA: the generator discovers every keys class and writes one md/xlsx, so nothing is merged by hand.
- **New checks in `test/architecture/widget_keys_test.dart`:**
  - each class uses only its own prefix;
  - every keys class is exported from `app_keys.dart`;
  - there are no inline `Key('…')` keys;
  - the QA mapping lists exactly the declared keys, so a missed regeneration fails the tests.
- The naming, file format, dating and approval rules are unchanged from the Zippiee driver app.

## 2026-12-01 — Appium widget keys, same system as the Zippiee driver app

- **Copied the driver app's approach as-is:**
  - a central `AppTestKeys` file with `<feature>_<screen>_<element><Type>` names;
  - `// ══ Feature` / `// ── Screen` headers and an `Element | Widget | Action` doc line per key;
  - dated additions after the first rollout, and approval needed for removals or renames;
  - a uniqueness and naming test;
  - `tool/generate_key_mapping.py`, which builds the QA mapping (`docs/appium_keys_mapping.md` + `.xlsx`).

  Reasons: QA already knows this system, and the Appium tooling (Flutter integration driver, key lookups) carries over.
- **Changes from the driver app:**
  - first rollout date 2026-12-01;
  - no chat-kit key file;
  - removed the "How to use" bullets for back-button and OTP keys that don't exist here yet;
  - `AppTestKeys` follows our class-shape rule (`@immutable`, `const AppTestKeys._()`);
  - added a `keys are wired` widget test per screen, so a key can't be declared but left unused.
- **Seeded** with the splash screen (page root + app-name text).
- **Follow-up (Lux Enroute driver app):** same keys file, test and generator.

## 2026-12-01 — All custom taps go through PressableContainer

- **Rule:** custom tappable items are wrapped in `PressableContainer`. `InkWell` / `InkResponse` and tap `GestureDetector`s are banned outside it. This gives one consistent press effect across the app, and accessibility and feedback are handled in one place.
- **`PressableContainer` extended** (not replaced): `onLongPress`, `Semantics(button: true)` + `semanticLabel`, `Feedback.forTap/forLongPress` (matching Material buttons), and `AppMotion.instant` instead of a raw 100 ms.
- `UniversalImage.onTap` now uses it.
- Material buttons are exempt; they already have themed press feedback.
- **Enforced by `test/architecture/pressable_taps_test.dart`** (paren-matched, so multi-line constructors are caught; drag/pan `GestureDetector`s are allowed). Widget tests cover tap, long-press, press scale, semantics and the disabled state.
- **Follow-up (driver app):** same rule and test.

## 2026-12-01 — Class shape: abstract final, DI singletons, @immutable

- **Static-only classes are `@immutable abstract final` with a private `const ClassName._();`.** The private constructor is technically redundant with `abstract final`, but it states the intent explicitly and suppresses the implicit default constructor (pcs convention). It was added to all 35 classes. They can't be instantiated or subclassed, and access is uniform (`AppSpacing.md`). The audit found everything already compliant except the `UrlLauncherUtils` stub.
- **Singletons via GetIt, not hand-rolled.** Services, interceptors, data sources, repositories and use cases are lazy singletons registered in DI. Reasons: one shared instance, lazy creation, and they can still be swapped for fakes in tests (a `static instance` can't). `AppLogger` and `EnvironmentConfig` are the static exceptions, because they're needed before DI.
- **Blocs stay factories.** A singleton bloc would leak state between screens.
- **On performance:** static or singleton access is not measurably faster than an instance call. The gains are no duplicate instances, less allocation, and one obvious place each object comes from.
- **`@immutable`** on every value class and static holder, so the analyzer's `must_be_immutable` check guarantees `final` fields. `package:meta` was added as a direct dependency, because the domain layer must stay pure Dart.
- **Enforced by `test/architecture/class_shape_test.dart`.**
- **Follow-up (driver app):** same rules and test.

## 2026-12-01 — Spacing tokens only, and "reuse first"

- **Removed the `num` space extension** (`16.height` / `16.width`). Its whole purpose was raw numbers. Gaps are `AppSpacing.vGapMd` / `hGapMd`.
- **`PaddingX`:** `paddingAll(double)`, `paddingSymmetric` and `paddingOnly` were replaced by `withPadding(EdgeInsetsGeometry)`, so callers pass token insets (`AppSpacing.allMd`).
- **`test/architecture/no_raw_spacing_test.dart`** fails on numeric literals in `SizedBox(height/width)` and `EdgeInsets.*(…)` outside the token files. It matches across lines, because `dart format` splits these constructors. Added `findForbiddenUsagesMultiline` to `test/support/source_rules.dart`.
- **"Reuse first" rule (docs/project/rules.md):** before creating anything or using a raw value, search for an existing implementation. Use it, or extend it, before creating something new in the shared place. This prevents duplicate helpers and raw values creeping in.
- **Follow-up (driver app):** same rules and tests.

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
- **AGP 9.3.1 + Gradle 9.8.1** (template had 9.1.0 / 9.3.1). AGP 9.1 doesn't officially support SDK 37; 9.2.1 needs Gradle ≥ 9.4.1.
- **iOS uses Swift Package Manager** (Flutter 3.47 default), so there is no Podfile (CocoaPods fully removed 2026-12-10).
- **iOS env pre-action is merged into the scheme's existing `<PreActions>`**. A second `<PreActions>` block is silently ignored by Xcode, so `DartDefines.xcconfig` was never written.
- **`flutter_gen` output** is `lib/generated/assets.gen.dart` (current flutter_gen naming; the template said `assets.dart`).
- **Firebase deferred** until a Firebase project exists per flavor. _(Superseded 2026-12-03: push notifications.)_

- **2026-12-02 — Own blocking loader.** `AppLoadingOverlay` / `AppLoadingOverlayListener` (`core/widgets/dialogs/`) replace the unused `loading_overlay` package (removed): themed, blurs, blocks the back button, no dependency.

- **2026-12-02 — Per-field password toggle keys.** `PasswordField.toggleKey` (default `common_passwordField_visibilityToggle`). Screens with several password fields (reset password, change password) pass a per-field key so each eye toggle is unique for Appium.

- **2026-12-02 — Card add / view / edit.** One `CardDetailsScreen(card:, editing:)` under `/profile/payment` (`add`, `card`, `card/edit`); the saved card travels as go_router `extra` (no card → add mode). A saved card shows only its masked number (full number and CVV are never returned), so the number is editable only when adding. Network detection uses `credit_card_type_detector` behind `CardUtils` (empty input returns every network there, so it's normalised to null); validators check the network's lengths, Luhn and its CVV size. `GroupedDigitsFormatter` formats card number and expiry. Card logos are a `TODO(icon)`.

- **2026-12-02 — Screen logging.** `RouteLogger.attach(router)` listens to the go_router delegate and logs each new location (tag `Route`, debug builds only). A `NavigatorObserver` was not used: it misses `StatefulShellRoute` tab switches. Follow-up: mirror in the driver app.

- **2026-12-02 — Trip History cards.** One `TripHistoryCubit` (HydratedCubit) holds both lists, so Upcoming ↔ Past never refetches; it starts empty until the trips API exists. Status tones follow the new design: pending = gray (`neutral`), assigned = new `AppTone.info`, which renders gray until a blue is added to the stylesheet (`TODO(color)`).

- **2026-12-02 — Tooltips on icon-only taps.** `PressableContainer` takes `tooltip:` (a `Tooltip` with `excludeFromSemantics`, the text doubling as the screen-reader label). Wired into `AppCircleButton` (back / close / custom), `AppBottomNavBar` tabs, `FieldIcon`, the avatar edit badge and the card delete icon. Rule in `rules.md` → Tooltips. Follow-up: mirror in the driver app.

- **2026-12-02 — Home text animations.** Greeting uses `TypewriterText` (types once; the kept-alive tab means it plays when the dashboard opens, not on tab switches). The drop-off entry is an `AnimatedHintField` (read-only `CustomFormField` with a `VerticalTextCycler` hint; tap will open the drop-off search screen), a deliberate exception to "no endless loops": it pauses when its tab is offstage (muted `TickerMode`) and stays on the first text with reduce motion. `CustomFormField` gained a `hint` widget slot; `AppTile` gained `minHeight` (72 on Home). Follow-up: mirror the motion widgets in the driver app.

- **2026-12-02 — Where to? booking form.** A separate `booking` feature screen opened from the Home drop-off field (Home keeps its greeting and saved places). UI only for now: hours, date/time pickers and Continue are TODOs.

- **2026-12-02 — Draggable sheet + shared handle.** The Where to? form sits in a `DraggableScrollableSheet` (peek 0.3 · rest 0.7 · full 1, snapping). The sheet handle is now black 134 × 4 (design) in the bottom-sheet theme, shared by `AppSheetHandle` and modal sheets.

- **2026-12-02 — Choose location: page, not sheet.** Picking places is a full page (keyboard + list need the height; a sheet over the Where to? sheet is cramped). "Choose on map" is a full-screen map with a fixed centre pin (drag the map, not the pin), the Uber/Rapido pattern. Recent destinations reuse the Home `SavedPlaceEntity` and debug fakes until a places API exists (`TODO(places)`: move places into their own feature then).

- **2026-12-02 — Maps and location are services.** `google_maps_flutter` + `location` approved. `BaseLocationService` (device position, permission + settings dialog via `PermissionService`) and `BaseMapsService` (`GoogleMapsService`: Geocoding, Places API (New), Routes API) are GetIt singletons; widgets use `AppMap` only, with our `GeoPoint`/`PlaceAddress` types. Google calls go through a second `ApiService` (`instanceName: googleMapsApi`) without the auth/401 interceptors, so our token never reaches Google; `LoggingInterceptor` masks `X-Goog-Api-Key` and the `key` query param. New Places/Routes APIs chosen because the legacy Places/Directions APIs can't be enabled on new projects. Follow-up: mirror the services in the driver app; Home now uses `AppMap` (current location, `HomeCubit.locate`); the trip-details map is still a placeholder.

- **2026-12-02 — Booking places flow (Rapido-style).** Where to? map only displays pickup/drop-off pins and the route (pickup defaults to the current location). Choose Locations returns as soon as the needed places are chosen (no Continue), and its `booking_chooseLocation_continueButton` / `chooseOnMapTile` keys (added the same day, never released) became `mapButton`; Choose on map's confirm key now backs "Select Pickup / Select Drop". Recent destinations are `PlaceAddress` debug fakes until the API exists.
- **2026-12-02 — One Maps key per platform.** `GOOGLE_MAPS_API_KEY_ANDROID` (Gradle manifest placeholder) and `GOOGLE_MAPS_API_KEY_IOS` (`NATIVE_KEYS` → Info.plist), so each can be restricted to its app in Google Cloud. `EnvironmentConfig.googleMapsApiKey` returns the running platform's key for the web APIs.
- **2026-12-02 — Route guards use `requireExtra<T>`.** go_router also runs a parent route's `redirect` when a child opens, passing the child's `extra`, so a plain `state.extra is T` guard on a parent rejected its children (Book Now → confirmation was redirected). `requireExtra<T>(fallback)` (`router.dart`) checks only when the route itself is the destination. Follow-up: mirror in the driver app if it has extra-based guards.
- **2026-12-02 — Own calendar widget (`AppCalendar`).** Flutter's `CalendarDatePicker` can't show the design's Mon-first full weekday names, the neighbouring months' days or the centred ‹ month › header, so the inline calendar is a small built-in-widgets grid in `core/widgets/calendar` (no package). Follow-up: mirror in the driver app when it needs a calendar.
- **2026-12-02 — Booking reuses the trip Cancel Ride page.** Cancel Ride on the booking confirmation opens trip history's `CancelTripScreen` under a booking route, so there is one cancel page. The booking is mapped to a `TripEntity` until the booking API returns a real trip; until then the id is empty and the duration shows 0 min.
- **2026-12-02 — Reset password toast.** `POST /api/auth/password/reset/mobile` (`mobile` with `+`, `newPassword`, numeric `otpToken` from the `FP` verify). Its toast shows the server's message, or `kPasswordResetDone` when the server says only "Success" (`NetworkConstants.genericSuccessMessage`). Follow-up: mirror for the driver's `/api/auth/driver/password/reset/mobile`.
- **2026-12-02 — Phone country picker.** `PhoneField` shows a flag (emoji from the ISO code, no assets for 245 countries) · dial code ⌄ prefix; data in `CountryPhones` (ported from the Zippiee driver app). Default US; production is locked to it (`EnvironmentConfig.canChangePhoneCountry`). Validation uses the list's lengths and leading digits instead of adding `phone_numbers_parser`. Screens send `+<dial><national>`. Follow-up: mirror in the driver app.
- **2026-12-02 — Get profile API.** `GET /api/users/profile` returns the login-shaped user. Offline-first with **one user record**: the response is merged into the secure session user (`UserEntity.mergedWith`: non-empty new values win, so login and profile data combine), via `AuthRepository.updateCurrentUser`. No call when the Profile tab opens: `DashboardShell` provides `ProfileCubit` and, at dashboard start (also after a restart), fetches only when no user is stored (silent, no toast); pull to refresh re-fetches (alert on failure). `ProfileCubit` is `cache: off` because the session already persists the user. The repository try/catch moved to `core/network/utils/guard_call.dart` (`guardCall`), shared by auth and profile. Follow-up: mirror for the driver's `/api/driver/profile`.
- **2026-12-02 — No mock or fake data.** The app runs on real API data only: the auth/profile mock data sources, the `MUTE_API` env key and the debug fake datasets (saved places, trips, recent destinations, vehicles) are removed. Screens without an API yet show their empty state. Fixtures live only in `test/support/`.
- **2026-12-02 — Update profile API.** `PUT /api/users` sends `firstName` (+ the current `profilePic`); the API doesn't accept email/mobile, so those edits aren't sent yet (TODO). Postman has no response example, so the response user is merged when present, otherwise the sent values are merged into the session (`updateCurrentUser`), with no re-fetch. Screens on the root navigator re-read the stored user on return (`ProfileCubit.syncFromSession`). The envelope-message helpers moved from the auth data source to `core/network/utils/api_message.dart` (`ApiMessage.of` / `.readable`). `receiveFcms` isn't sent; confirm the PUT is partial. Follow-up: mirror for the driver's `PUT /api/driver`.
- **2026-12-02 — Locked fields are greyed out.** `CustomFormField` (and the fields built on it) gets a grey fill (`onSurface` at `AppOpacity.disabledContainer`) when `readOnly` or not `enabled`; text stays full colour (fading the whole field looked washed out). Tap-through fields that open a picker/search pass `greyOutWhenLocked: false` (`AnimatedHintField`, booking pickup / drop-off). Follow-up: mirror in the driver app.
- **2026-12-02 — Change email / phone follows the API, not "verify current first".** _(Email part superseded below.)_ `UU` codes can only go to an unregistered number and email has no OTP, so (approved by the developer) phone = enter new number → `UU` code to it → verify → `PUT /api/users {mobile, otpToken}`; email = enter new email → `PUT {email}`. `UpdateProfileParams` is now partial (only non-null fields are sent; `otpToken` as a number). Follow-up: mirror for the driver (`DU`, `PUT /api/driver`).
- **2026-12-02 — Change email / phone in a dialog, not a sheet.** `ChangeContactDialog` uses `AppDialogFrame`, the shell extracted from `AppDialog` (✕, badge, title, message + custom content); logic unchanged. Root key renamed to `profile_changeContact_dialog` (approved). Follow-up: mirror `AppDialogFrame` in the driver app.
- **2026-12-02 — Email change is verified by OTP too.** `/api/otp/create` and `/verify` accept `email` instead of `mobile` (`ResendOtpParams` / `VerifyOtpParams` take one of them; body built once in `OtpTargetJson`). Email now follows the phone flow: `UU` code to the new email → verify → `PUT /api/users {email, otpToken}`. Key `profile_changeContact_saveButton` removed (unreleased, same day); the Send Code key covers both. Follow-up: mirror for the driver (`DU`).
- **2026-12-02 — Contact change checks availability first, like sign-up.** Before sending the `UU` code, `requestContactChangeOtp` calls `POST /api/users/verify` with only the field being changed (`UserAvailabilityParams`, email or mobile); a taken value shows the server reason and no code is sent. Resend skips the check (already passed). Open: confirm the endpoint accepts a single field (Postman only shows both). Follow-up: mirror for the driver (`/api/driver/verify`).
- **2026-12-02 — Change password API.** `POST /api/auth/password/change {oldPassword, newPassword}` lives in the auth layers (`AuthUseCase.changePassword`, like reset password); the screen uses `ChangePasswordCubit` (profile, `cache: off`). Success toasts the server message (else `kPasswordChanged`) and pops; the session stays signed in (Postman shows no response example; confirm the token isn't revoked). Follow-up: mirror for the driver (`/api/auth/driver/password/change`).
- **2026-12-02 — Delete account API.** `PUT /api/users/delete/my/account` (no body) lives in the auth layers (`AuthUseCase.deleteAccount`); the local session is cleared only after the call succeeds, so a failure keeps the rider signed in. Profile uses `DeleteAccountCubit` (`cache: off`) after the existing confirm dialog; success toasts the server message (else `kAccountDeleted`) and the router shows Welcome. Postman shows no response example. Follow-up: mirror for the driver (`PUT /api/driver/delete/my/account`).
- **2026-12-02 — Cards API (Stripe).** `GET/POST /api/card`, `POST /api/card/default`, `DELETE /api/card/{id}` in the profile feature (`CardRepository`/`CardUseCase`). `flutter_stripe` added (approved): `BaseCardTokenService` → `StripeCardTokenService` tokenizes the typed card via `dangerouslyUpdateCardDetails` + `createToken`, so the API only gets `cardToken` + the safe details Stripe reports (`maskedCard` as `**** **** **** 1234`, scheme, funding, expiry). The list has no bank name, so the tile title is the card scheme (approved). Cards are not cached (`cache: off`, sensitive). Open: no response examples in Postman (list shape read from the description: `data.cardList[]`); `isDefault` isn't sent on add (server decides); Edit Card can't save (no update endpoint); set-default has no UI; card-network logos are TODO(icon). Follow-up: mirror in the driver app if it saves cards.
- **2026-12-03 — Push notifications (FCM).** Merged from the Zippiee driver service and a reference snippet; fixed on the way: `Map.toString()` payloads (now JSON, parsed back by `PushNotificationModel`), the full token being logged in every build (debug builds only now, see below), a settings dialog on every launch when denied (now only logged), `print`/`debugPrint` → `AppLogger`, `shared_preferences` → `BaseStorageService`, and a hand-rolled singleton → GetIt. Taken from Zippiee: one Android channel per kind (`NotificationChannelKind`, names in ARB, id suffix bumped to change importance), data-only pushes shown by the background handler, dedupe of repeated foreground messages, the APNs-token wait on iOS, and route handling (a pure `resolveNotificationRoute` with a sealed route type; readiness ready / wait / drop; no re-navigation to the current screen). Stale local-notification launches on cold start are skipped by saving the handled id. Permission is asked when the dashboard opens (`DashboardShell`), not at startup: `init()` asks for none, and before sign-in the dialog has no context. Foreground: Android shows a local notification, iOS the system banner. A tap with a `bookingId` opens Trip history (Trip details needs the whole trip); anything else stays put; a tap while signed out is dropped. Firebase is configured per flavor by native files (no `firebase_options.dart`); a missing file only turns push off. `deviceToken` comes from `getToken()`, kept despite its deprecation: its replacement `register()`/`onRegistered` returns the Firebase Installation ID, not the registration token the API expects. Open: iOS plist, Push capability and APNs key; staging/production configs; the backend's `type` values and payload keys (read as `notificationId`, `bookingId`, `type`, `title`, `message` from the notification list API); no endpoint for refreshed tokens (sent on login / sign-up only); a monochrome notification icon (TODO(icon)). Follow-up: mirror in the driver app.
- **2026-12-03 — FCM token in debug logs.** The token is logged in debug builds only (`kDebugMode`, and the console logger is off in release) so pushes can be tested from the Firebase console. It's fetched once permission is granted on the dashboard, and logged again on refresh.
- **2026-12-03 — Channels and app badge.** Ride pushes (`bookings`) pop up; `general` (the default channel, used when a push names none) goes quietly to the tray. The icon badge follows Zippiee: `app_badge_plus` (approved) behind `BaseAppBadgeService`, showing the server unread count only. Android channels have `showBadge: false`, and iOS pushes in the foreground and local notifications leave the badge alone. Channel ids are now `bookings_v2` / `general_v2`, because Android keeps a channel's settings once it exists (dev devices that had the brief `general_v2` must reinstall). The badge is cleared on logout. Open: the unread-count endpoint is admin-only, so nothing syncs the badge yet (TODO in `DashboardShell`). What the backend must send: `docs/api/push_notifications_backend.md`. Follow-up: mirror in the driver app.

- **2026-12-03 — Push model from a real backend push.** The first real push (`driverArrived`) sends `title`/`body` (not `message`), camelCase `type`, `driverName`, `ticketId`, `receiverId`, `click_action`, and **no `notificationId`** (the FCM message id stands in for dedupe). `PushNotificationModel` now reads `type` as `PushNotificationType` (`driverArrived`, else `other`; snake_case accepted), plus `driverName` and `ticketId`; everything else stays in `data`. The channel enum's `name(l10n)` was renamed `label(l10n)`: it hid `Enum.name`, so logs printed a closure. Open: the backend's full `type` list and `notificationId` in the push.
- **2026-12-03 — Default card and card row actions.** Every new card is created with `isDefault: true` (adding a card means the rider wants it as primary), so no `POST /api/card/default` call follows; the list marks it default locally. Deleting the default card first makes the first remaining card the default (silently), then deletes it: the server refuses to delete the default (`400`, "set another card as default first") and has no unset-default call. The only remaining card is deleted directly; the backend handles it. Card rows show a small tinted "Default" badge next to the title (not trailing, so the number and holder keep the width) (`AppToneBadge`, yellow warning tint with dark text) and a trailing ⋮ (long press too) that opens `AppDialog.choose` with a yellow `AppDialogTone.accent` badge (Set as default / Remove card; the default card goes straight to the remove confirm). The tile also shows funding (credit/debit), holder name and expiry (red once expired). Key `profile_payment_cardDeleteButton_<id>` kept, now on the dialog's Remove button; `profile_payment_cardMoreButton_<id>` removed, then restored the same day for the ⋮ in the updated design.
- **2026-12-03 — Readable 401 messages.** The server's 401 text is technical ("Access denied. No authorization token provided"). A 401 from a protected endpoint now maps to `kSessionExpired` in `DioApiService`, and the session-expired toast always uses it too. Endpoints in `ApiEndpoints.public` (login, OTP, sign-up, reset, upload) keep the server message, since their 401 can be a real answer (e.g. wrong password). Follow-up: mirror in the driver app.
- **2026-12-03 — Set-default sets or clears.** `POST /api/card/default` now sends `{cardId, isDefault}` (the backend accepts `false` to unset); the Postman doc still lists only `cardId`. Delete of the default card: with other cards, the first remaining one becomes default (silently), then `DELETE`; the only card is deleted directly (backend handles it).
- **2026-12-03 — Permissions.** The dashboard asks for location, then notifications, one after another (`DashboardShell._requestPermissions`); `BaseLocationService.requestPermission` shares one open request with the Home map so system dialogs never stack. The image picker asks for the camera (and photos on iOS) before opening; when not granted (denied or permanently denied) it shows the themed `AppDialog` "Permission Required → Open Settings" (`PermissionService` now uses `BaseDialogService`, whose icon is optional). Android's gallery is the system photo picker, so no `READ_MEDIA_IMAGES` (Play restricts it); `CAMERA` added to the manifest. Location shows the settings dialog only when permanently denied; notifications never do. Follow-up: mirror in the driver app.
- **2026-12-03 — Back from Settings re-checks.** `PermissionService.showOpenSettingsDialog` opens the app settings and waits for `AppLifecycleListener.onShow` (a real hide → show), then returns true so the caller re-checks; location then reads the position without another tap. No app-wide on-resume check: the status bar / control centre only makes the app inactive, so it never triggers. Map focus button icon is a stand-in (`location_pin.svg`) until provided.
- **2026-12-03 — Only our markers on maps.** `AppMap` never shows Google's blue my-location dot (`showMyLocation` removed); the customer's position is shown with our own `AppMapMarkerType.location` pin.
- **2026-12-03 — One shared current location.** `BaseLocationService.lastKnownLocation()` returns the last position read this session (in memory, e.g. by Home), reading the device only when there is none. Booking's pickup and Choose on map use it; Home's focus button still reads fresh and updates it. The pickup field hint shows `kFetchingLocation` while it fills. Follow-up: mirror in the driver app.

- **2026-12-03 — Booking sheet fits its content.** The Booking request `DraggableScrollableSheet` is capped at its measured content height (`MeasureSize`), so dragging up never shows empty space. Checkbox gaps use `sm` on both sides because each row already carries 48 dp touch-target slack.
- **2026-12-03 — Booking map opens in place.** The Booking map starts on `BaseLocationService.cachedLocation` (sync, the position Home read) instead of the default city, and `AppMap`'s first fit uses `moveCamera` (no fly-in); later changes still animate. `GoogleMapsService.addressAt` memoises the last point, so reopening Booking doesn't geocode the same pickup again.
- **2026-12-03 — 2-hour minimum before a scheduled ride.** Pickup slots start at least `AppConstants.pickupMinLeadTime` (2 h) from now; when none are left today, the calendar starts tomorrow. Client-side only; the API doc doesn't say whether the server also checks it.
- **2026-12-03 — Booking API.** `booking` owns every `/api/booking` + `/api/vehicle/summary` call (`BookingRemoteDataSource` → `BookingRepository` → `BookingUseCase`); trip_history's `CancelTripCubit` reuses `BookingUseCase` for the cancel preview + cancel. Parsing follows the Postman doc and the Cards & Bookings guide; response samples still missing for create and cancel preview (time range confirmed: values are strings, read with `JsonUtils.toNum`), so `VehicleOptionModel` / `BookingModel` read the likely keys (`TODO(booking)`) until samples arrive.
- **2026-12-03 — Booking happens on Ride Summary.** Choose your Ride only picks the vehicle (button "Continue", key `booking_chooseVehicle_bookNowButton` kept). Ride Summary lists the cards (`CardUseCase.getCards`, never cached), selects the default, and Continue books on the selected card; no card → error toast. A booking returned as `cancelled` means the card hold failed → error toast, no confirmation. Coupons / referral aren't offered yet (`useReferralCode: false`, no `couponCode`).
- **2026-12-03 — Booking form rules.** Hourly offers 2 / 3 / 4 hours (`AppConstants.bookingHourOptions`, `AppOptionSheet`) and warns that ending early doesn't lower the price. Continue validates places, hours, date & time and, for an airport pickup, terminal + flight number (required only, no format check — 2026-12-10). Meet & Greet is sent only with an airport pickup. Vehicles that don't offer the ride type (`mode`) or need more than the booked hours (`minBookingHours`) are hidden. Fares are USD (`AppConstants.currencyCode`; the API sends none).
- **2026-12-03 — Pickup window from the server, cached.** `PickupDateTimeCubit` (`HydratedCubit`, stores only the window, never the rider's choice) limits days and slots with `GET /api/booking/valid/time/range`. Fetched once, when nothing is stored; afterwards read from the cache (the server still validates the time on booking; logout clears it). Until then 2 h / 60 days (`pickupMinLeadTime` / `pickupMaxLeadTime`); a pick made before the window arrives is kept if still valid.
- **2026-12-03 — Follow-up (driver app).** Mirror the shared core additions: `AppOptionSheet`, `AppSelectField.autovalidateMode`, `BookingStatus`, `EnumUtils`-based parsing.
- **2026-12-03 — Fares come from the estimate API.** `/api/vehicle/summary` returns pricing rules, not a fare (sample), so Choose your Ride calls `calculate/estimated/amount` per vehicle in parallel (`data.estimates.amount`); a failed estimate shows "--". `VehicleOption.fare` is null until estimated.
- **2026-12-03 — Ride Summary customer name.** Prefilled with the rider's name; the create API has no passenger-name field, so it's sent as `meetAndGreetUserName` (only with Meet & Greet). Notes go as `note` (max 500). "Edit" focuses the field. Duration / distance are hidden on the vehicle row until wired; estimated time and distance will come from the Google Maps APIs (Directions / Distance Matrix), not the backend.
- **2026-12-03 — Choose your Ride is offline-first.** `ChooseVehicleCubit` is a `HydratedCubit` caching the full vehicle catalogue (API keys, no fares / status / selection). On open the cached vehicles for the trip show at once (filtered by `VehicleOption.offers`), the summary refreshes silently over them (failure → toast, data kept; loader only with no cache), and only vehicles not yet estimated get a fare call. Fares are per trip, so never cached.
- **2026-12-03 — Two sheet handles.** The design's 134 × 4 handle belongs to draggable map sheets (`AppDraggableSheet`); modal sheets (`AppOptionSheet`, country picker) use the Material 3 handle (32 × 4) from the theme. `AppDraggableSheet` keeps its `snapSizes` list identical until the value changes, because the sheet re-snaps on every new list and jumped while its content resized. Follow-up (driver app): mirror `AppDraggableSheet` and the handle tokens.
- **2026-12-03 — Ride Summary shows Where to? read-only.** Hours, terminal, flight number, Meet & Greet and booster seat are `AppDetailRow` lines in the trip card (only those that apply), booked straight from the draft; change them on Where to?. Customer name is locked (grey) until its "Edit" unlocks and focuses it; notes are editable from the start.
- **2026-12-03 — No refocus after a pop.** `FocusResetObserver` (root router + each shell branch) unfocuses on every push, which clears the screen's remembered focus, so a text field doesn't refocus (keyboard reopening) when the pushed page pops. Follow-up: mirror in the driver app.
- **2026-12-03 — Trip History from the booking list.** `GET /api/booking` (Upcoming = `presentAndFuture`, Past = `past`) is parsed into `BookingEntity` and shown as `TripEntity` (`TripModel.fromBooking`); the cache keeps only the `TripEntity` view, to stay small. Confirmed by sample responses: times are seconds (`estimatedTimeTaken`), distances miles (shown in km via `AppConstants.kmPerMile`), `userDetails` → `BookingRider`, `dispatchStatus` can be `exhausted`. Still undocumented (empty in the samples, kept as raw maps): `driverDetails`, `ratingByDriver`, `ratingByUser`. Mapping: a `rescheduled` booking shows as Cancelled, enRoute / arrived / onTrip as Driver assigned, a scheduled one as Driver assigned once `isDriverAllocated` or `driverStatus: accept`. Bookings change on the server, so the lists refresh silently once per opening of the tab.
- **2026-12-03 — Cancellation preview.** Cancel Ride (from trip details and booking confirmation) loads `GET /api/booking/cancel?bookingId=` and shows its `message` under the title (skeleton while loading, own wording on failure). All five preview fields are parsed. No response sample: read from `data`, else the envelope; the envelope's readable message is the fallback when the preview has none.
- **2026-12-03 — Trip maps.** Trip details and Cancel Ride show `AppMap` with the booking map's pins (pickup ring + drop-off dot + route; the location pin when only one end is known), points from the booking's `sourceLocation` / `destLocation`. The route is fetched once per trip and cached (`TripRouteCubit`, id = trip id). `AppMapMarker.label` adds a small chip above the marker, always shown: drawn as its own marker image (`MapLabelBitmap`), because Google info windows open one at a time and only on tap. Booking and trip maps label "PICKUP" / "DROP-OFF"; Home labels "Current Location". Past trips (completed / cancelled) skip the route API and draw a straight pickup → drop-off line; only upcoming trips fetch the driving route.
- **2026-12-03 — Recent drop-offs stored locally.** A held booking (not `cancelled`) saves its drop-off via `BookingLocalDataSource`; Choose Locations shows them as recent destinations (newest first, deduped by place id or label + point, max `AppConstants.recentDropOffsLimit`). Kept in secure storage (`KeyConstants.recentDropOffs`): places are private, and secure storage is cleared on logout. Replaces the planned places-API recents until such an API exists.
- **2026-12-03 — Remove a recent drop-off.** Long-press on a recent destination opens the Remove dialog (same as Remove Card); confirming removes it on screen and from storage, with an "Address removed" toast.
- **2026-12-03 — Booking pushes update one booking, never a list.** Foreground pushes (`BaseNotificationService.pushes`) of a ride type (`PushNotificationType.isBookingUpdate`) make `BookingUpdatesRepository` fetch that booking alone (`GET /api/booking?bookingId=`), and only while a screen listens (Trip history, Trip details / receipt / cancelled via `TripScope`, Booking confirmation); every listener updates from the one response. Fetches for the same id share one call; a push during a fetch adds one follow-up (the running one may predate it). Taps open the screen by `?tripId=`, which loads once (cached per trip). Untapped background pushes cost nothing: the cold-launch silent refresh covers them. Enroute / arrived / onTrip now have their own `TripStatus` (no cancel once on trip). The push spec gives no per-type payload beyond `driverArrived`, so numeric strings (`freeWaitingMins`, `extendedHours`, `amount`, epoch `waitingTimeStartAt`) are parsed but not shown yet.
- **2026-12-03 — Trip History mapping update.** Supersedes "enRoute / arrived / onTrip as Driver assigned" in the Trip History entry above.
- **2026-12-03 — Recent destinations on Home.** Home shows the same list (shared `RecentDestinations`, address on one line via `AppTile.subtitleMaxLines`). It follows `BookingLocalDataSource.recentDropOffChanges`, so a booking or removal updates the live Home tab without refetching; not part of Home's HydratedBloc cache (already stored locally). Tapping a Home recent opens Where to? with it as the drop-off (optional `BookingRequestArgs` extra); `BookingRequestCubit.start` sets it, then the current-location pickup, which loads the route and polyline.
- **2026-12-04 — Cancelled ride moves to Past locally.** A successful cancel publishes the returned booking on `BookingUpdatesUseCase.publish` (no fetch); Trip History drops it from Upcoming and puts it at the top of Past, with no list reload.
- **2026-12-04 — No booking without a fare.** On Choose your Ride, Continue is disabled while the selected vehicle's fare is estimating; if its estimate failed, Continue shows `kFareUnavailable` (cleared first so it repeats on every tap) and estimates that vehicle again (`ChooseVehicleCubit.fareUnavailable`).
- **2026-12-04 — Fare estimate: itemised `fareBreakdown`.** `calculate/estimated/amount` now also sends `estimates.fareBreakdown` (server-labelled `charges[]` with notes, `discounts[]`, subtotal, total); parsed into `FareDetails` and shown on Ride Summary (subtotal only when there are discounts). Not in the Postman doc yet: `discounts[]` items are assumed to have the `charges[]` shape and are shown negative. Responses without it fall back to `amountBreakdown`.
- **2026-12-04 — New booking added to Upcoming locally.** A confirmed booking (Ride Summary) publishes the create response on `BookingUpdatesUseCase.publish`; a live Trip History adds it at the top of Upcoming with no list reload. If the tab was never opened, its first-open load fetches it.
- **2026-12-04 — Trip History pull to refresh is per tab.** Pulling on Upcoming fetches only `presentAndFuture`, on Past only `past` (`TripHistoryCubit.refresh(tab)`); first open still loads both. A tab already loading is not fetched again.
- **2026-12-04 — Press aborted when a screen opens on top.** `PressableContainer` drops an unfinished press as soon as its route is covered (route `secondaryAnimation`) or its tickers are muted (a shell tab under a root route), so it never finishes or replays on coming back. Mirrored in both apps.
- **2026-12-04 — Trip Details shows the full ride summary.** `GET /api/booking` now sends the same `fareBreakdown` object as the estimate; parsed into `BookingFare.details` (plus `trip.isActual`) and carried on `TripEntity` with the booking code, hours, airport/meet & greet/booster extras, note and card. Fare lines come from `FareBreakdownMixin` (on `FareEstimate` and `TripEntity`), rendered by the shared `FareBreakdownCard`; without `fareBreakdown` the `amountBreakdown` lines show (charged ones on a completed ride). Not in the Postman doc yet.
- **2026-12-04 — Booking payment, refund and cancel statuses are enums.** Values confirmed by the backend (not in the Postman doc): `PaymentStatus` (`captureSuccessfull` → `captured`; missing on old bookings), `TransactionStatus`, `TipStatus` (adds `notPaid`), `RefundStatus` (`failed` → `feeCharged`: a cancellation fee, not an error) and `CancelledBy` (`""` → null). Unknown or missing values parse to null. Shown on Trip Details (`TripPaymentDetails`) only where they mean something: upcoming → card hold; completed → fare payment and tip (hidden while pending); cancelled → who cancelled (under the status), refund, and with a fee whether it was collected. The fee's amount is the server's `cancellationCharges` fare line (key `tripHistory_tripDetails_cancellationChargesRow`); with a fee the Refund chip reads "Partial refund" when `refundAmount` > 0, else "No refund" ("Cancellation fee charged" there repeated the fee). `paymentStatus` isn't shown on finished trips (it stays `hold` after a no-fee cancel). No design yet: plain `AppDetailRow`s, no colour for failures.
- **2026-12-04 — Trip History is sorted latest updated first.** `GET /api/booking` takes optional `sortBy` (`updatedDate`/`createdDate`/`scheduledDate` → `BookingSortBy`) and `sortOrder` (`desc` default/`asc` → `SortOrder`); without `sortBy` the server's old order is kept. Both tabs send `sortBy=updatedDate&sortOrder=desc` (`TripHistoryTab.sortBy`). A live update moves the trip to index 0 of its tab to match. New `updatedAt` booking field (ISO UTC, e.g. `2026-12-04T07:35:48.048Z`, confirmed by the backend) parsed into `BookingEntity.updatedAt` as local time. Sort params not in the Postman doc yet.
- **2026-12-04 — Cancel response carries the fare.** `POST /api/booking/cancel` returns the booking with `fareBreakdown` (added by the backend 2026-12-04, sample confirmed). For a cancelled booking it is the cancellation bill: one `cancellationCharges` line (`percentage` of `bookingAmount`, both now parsed) and `total` = the fee, so Trip Details shows it as is. (Superseded below: `fareBreakdown` is the ride's fare again; the fee is `cancellationBreakdown`.)
- **2026-12-04 — No "Refund amount" row for a fee-free cancellation.** The fare was only held, never charged, so the "Card hold released" banner and "Full refund" badge cover it; the amount row shows only when a cancellation fee was charged (partial refund).
- **2026-12-04 — Cancelled trip: fare and fee shown apart.** On Trip Details a cancelled trip shows the ride's `fareBreakdown` under "Fare Breakdown" (as on Ride Summary and upcoming trips) and the fee in its own "Cancellation Charges" section (`TripCancellationCharges`). Backend change (2026-12-04, not in the Postman doc yet): `fareBreakdown` stays the original fare on a cancelled booking; the fee is a new `cancellationBreakdown` object (`label`, `amount`, `percentage`, `bookingAmount`, `refundAmount`, `cancelledBy`, `cancelledAt` epoch s, `reason`; null when not cancelled; `amount` + `refundAmount` = `bookingAmount`; `amount` 0 = free). Parsed into `CancellationBreakdown` (`BookingCancellation.breakdown` → `TripEntity.cancellationBreakdown`). The charged amount shown on Trip Details and Cancelled Ride is `cancellationBreakdown.amount`, never `fareBreakdown.total`. `cancellationCharges` / `cancellationChargesPercentage` are still parsed on the booking but no longer shown (the percentage was wrong for hourly bookings).
- **2026-12-04 — Refund rows read `cancellationBreakdown`.** The booking's own `refundPercentage` was wrong for late hourly cancellations and `refundAmount` was 0 for admin/automatic ones; the backend fixed new cancellations but old bookings keep the wrong values. Payment's refund rows use `cancellationBreakdown.refundAmount` / `.refundPercentage` (new field; `percentage` + `refundPercentage` = 100), falling back to the booking fields only for a trip cached before the bill existed (`TripEntity.refundedAmount` / `refundedPercentage`). The cancel preview (`GET /api/booking/cancel`) keeps its own fields; the backend now calculates its percentages from the amounts. The repo's Postman collection doesn't include `cancellationBreakdown` yet.
- **2026-12-09 — Gradle daemon: Adoptium JDK 25.** `android/gradle/gradle-daemon-jvm.properties` asks for `toolchainVersion=25` + `toolchainVendor=ADOPTIUM` (Gradle downloads it if missing). JDK 25 because AGP 9.3 lint needs JDK 21+ (`List.removeLast`); Adoptium because without a vendor Gradle reused a daemon started on the editor's bundled JRE 25, which has no `jlink` (`androidJdkImage` failed). Same file in the driver app.
- **2026-12-09 — Driver-app fixes applied.** Items from `docs/project/customer-fixes.md` (copied from the driver app) applied here: `AppSystemUi` edge to edge, auth `requireExtra`, session shape check, resend toasts, `NotificationNavigator(isSignedIn)`, `AvatarEditBadge`, `JsonUtils` in `VehicleOptionModel`, `unfocus` via `FocusManager`, `AppScaffold` vertical padding, `CurrencyUtils` default code, `AppChip` sizing, auth app bar only when it can pop, `RouteStops` divider gap, Trip History sort by `scheduledDate`, env codegen in `flavor_common.sh`, and the new rules. Open items stay in that file.
- **2026-12-09 — Network images cached on disk.** `cached_network_image` added (approved; brings `flutter_cache_manager`, `sqflite`); `UniversalImage` renders raster URLs with `CachedNetworkImage`, as the driver app does. Network SVGs are not disk-cached.
- **2026-12-09 — Customer Active Ride.** Copied from the driver app's Active Ride, minus the step button (only the driver moves a ride on) and the live tracking cubit: the driver's position is `driverDetails.currentLocation` from the booking, refreshed by the existing trip pushes (`TripScope`); live MQTT location is a follow-up. Opened from "Go to Ride" on Trip Details (`push`, so Back returns there) while `TripStatus.isLive` (driver assigned → on trip). `driverDetails` (undocumented in the Postman collection; shape taken from the driver app) is parsed into `TripDriver`; `creationDate` becomes `TripEntity.createdAt` (Booked On). The re-center button focuses the driver when known, else fits the route.
- **2026-12-09 — `AppSectionCard` and `AppPersonHeader` in core.** `AppSectionCard` (ported from the driver app) replaces the identical feature widget `TripSection`. The driver app's `RideRiderHeader` became the generic `AppPersonHeader` (name, details line, rating, actions); avatar uses `avatarLg` (design 51 → nearest token). `star` and `call` icons copied from the driver app's assets (developer-provided there); with them came the driver's `AppTone.inverse` (black rating pill), `AppToneBadge.leading` and `AppSizes.iconXxs`. Follow-up: the driver app can swap `RideRiderHeader` for `AppPersonHeader` and add the `details` line.
- **2026-12-09 — Realtime (MQTT) and live ride tracking.** The driver app's transport copied as is (`mqtt_client` approved with the request; `MQTT_*` env keys; `BaseAuthService.userId`; `InternetService.onNetworkChanged`), minus its location publisher and retained publishing (`clearRetained`, `publish(retain:)`: only the driver publishes retained); its resume log printed `inMinutes` of a 20 s constant ("0+ min"), fixed in both apps. Per the backend guide (`docs/api/mqtt_backend.md`): `TripDetailsCubit` follows `lux/{env}/booking/{id}` while the trip is upcoming and applies status and destination locally with no call; a new driver (`driverId` ≠ the trip's) or the end of the ride fetches the trip once (driver details, final fare). Pushes still refetch as before, since the booking topic isn't deployed yet. Active Ride follows `lux/{env}/driverLocation/{driverId}` while `TripStatus.isLive` (`DriverLocationCubit`, `cache: off`: the retained fix arrives on subscribe), falling back to `driverDetails.currentLocation`. Like the driver app, the camera refits on each fix. Open: a car marker turned to the heading and animated (`TODO(icon)`, needs an asset), "Updated 2 min ago" for fixes over 30 s old (no design), chat (#25).
- **2026-12-09 — Ride updates: MQTT first, pushes and Active Ride polling as fallback.** Trip Details and every upcoming card in Trip History follow `lux/{env}/booking/{id}` and apply status and destination locally (`TripModel.applyLive`). A new driver or the end of the ride still fetches the booking once (`TripModel.needsFetch`), and screens asking at the same time share that one fetch. A booking push is skipped while that booking is followed on a connected broker (`RideTrackingRealtimeDataSource.isLive`); with MQTT down it fetches as before. Active Ride alone polls `GET` the booking every `RealtimeConstants.offlinePollInterval` (10 s) while `TripStatus.isUnderway` (en route → on trip), the app is in the foreground and the booking isn't live on MQTT, because the app can't tell whether pushes arrive. Replaces "pushes still refetch" above; it relies on the server publishing the booking topic.
- **2026-12-10 — Chat ported from the driver app (customer-fixes #25).** `features/chat/` and its core pieces (`RoutePaths`, `IdUtils`, `ImageUtils`, `AppSoftCircle`, chat enums, `ChatWidgetKeys`, chat tokens, `AppAppBar.subtitle`, `CustomFormField.fillColor`, `waitForStorage` uploads, `ChatNotificationRoute` + `setOpenConversation`) copied unchanged; only `ChatConfig` is `user` / `driverId`. Entry points: a chat button on Active Ride (the app bar subtitle shows the car, as designed) and a "Messages" row with the unread badge in Profile (no design; same row style). The `message`, `send` and `empty_chat` icons come from the driver app's provided assets. A `newMessage` push opens the chat with its sender before the booking check (it has no `bookingId`). `router.dart` gained `signedInHome` (Home), which the chat route falls back to.
- **2026-12-10 — Chat history parsed by `_id`; refresh rewrites it.** `GET /api/chat/individual` items carry only `_id` (no `messageId`), so every history message was dropped; `ChatMessageModel` now falls back to `_id`. Opening the chat refreshes silently and replaces the shown and cached history with the server page; only messages the page lacks (sending, failed, newer live ones) stay. History and live ids differ, so `ChatMessage.isSameAs` also matches sender + type + text + send second, used by refresh and late echoes to avoid duplicates. Same bug in the driver app (copied model): follow-up.
- **2026-12-10 — Driver location: full payload, filtering, heading and smooth movement.** `DriverLocationFix` parses `heading`/`speed`/`accuracy`, `recordedAt` (epoch ms, `JsonUtils.fromEpochMillis`; falls back to the old `sentAt` seconds), `bookingId`, `isMock` (parsed only) and `appState` (`DriverAppState`). `RideTrackingRepositoryImpl.driverLocation(driverId, bookingId:)` drops fixes not newer than the last shown, over `RealtimeConstants.maxFixAccuracyMeters` (50 m), or for another booking. `AppMapMarker` gained `rotation` (flat; null keeps the last, so a stopped car keeps its heading) and `motion`: the car `follow`s (linear glide over the measured gap between fixes, capped at `AppMotion.mapMarkerFollowMax`) or `settle`s when `speed` ≤ 0.5 m/s; a `Ticker` in `AppMapState` runs only during glides; reduce-motion snaps. Open: `TripDriverModel` doesn't parse the new fields until the Postman doc shows them on `GET` responses; "Updated … ago" / background UI wait for a design. Follow-up: mirror `JsonUtils.fromEpochMillis` and `AppMapMarker.rotation/motion` in the driver app if it needs them.

## 2026-12-10 — iOS bundle header on Google REST calls
The iOS Maps key is restricted to the app's bundle IDs, and Google checks `X-Ios-Bundle-Identifier` on REST calls (Routes/Places/Geocoding), so `GoogleMapsService` sends it on iOS (from `BaseAppInfoService.packageName`). Android's key has no app restriction; restricting it later needs `X-Android-Package` + `X-Android-Cert` (SHA-1, not available from `package_info_plus`).

## 2026-12-10 — CocoaPods removed from iOS
A stray Podfile (no pods, only `permission_handler` macros) made `flutter run` warn about the CocoaPods integration. Ran `pod deintegrate`, deleted `Podfile`, `Podfile.lock` and `Pods/`, dropped the Pods include from every `ios/Flutter/*.xcconfig` and the Pods ref from `Runner.xcworkspace`. Plugins stay on Swift Package Manager; permissions come from `Info.plist` only. Mirrored in the other app (customer/driver).

## 2026-12-10 — Typed request models for Google REST bodies
The Routes (`computeRoutes`) and Places autocomplete bodies are built from typed request models (`ComputeRouteRequestModel`, `PlaceAutocompleteRequestModel` in `maps_service/models/`) instead of inline maps, matching the driver app.

## 2026-12-10 — App headers on Google REST calls
The Maps keys are restricted to the app, and Google checks app headers on REST calls (Routes/Places/Geocoding); without them Routes returned 403 `PERMISSION_DENIED` on Android. `GoogleMapsService` now sends `X-Android-Package` + `X-Android-Cert` on Android and `X-Ios-Bundle-Identifier` on iOS, from `BaseAppInfoService` (supersedes the Android note in "iOS bundle header on Google REST calls"). `package_info_plus` gives only a SHA-256 signature, so the SHA-1 comes from `MainActivity` over the `com.luxenroute.customer/app_info` method channel. The SHA-1 of each signing key (debug, upload, Play app signing) must be on the key's Android restriction list. Matches the driver app.

## 2026-12-10 — Profile Messages tile hidden until next phase
Chat ships in the next phase. `_showMessages = false` in `profile_screen.dart` hides the Messages tile and skips `UnreadChatsCubit` (no unread-count API call). Keys stay (no removal); the keys test skips them. Flip the flag to bring it back.

## 2026-12-10 — New booking fields: unreadChatCount, driverReleaseHistory
`GET /api/booking` now sends both; the Postman doc has neither. `unreadChatCount` → `BookingEntity.unreadChatCount` (int, default 0). `driverReleaseHistory` is always `[]` in samples, so it's kept as a raw map list until its entry shape is known. Not shown in UI yet.

- **2026-12-10 — Checkbox check mark.** `AppCheckbox` on-state is a filled black box with a white tick (`assets/svgs/check.svg`), drawn to match the developer's reference at their request; replaces the inner filled square. `AppRadius.checkboxFill` removed (unused).

- **2026-12-10 — One field height.** Every text field (auth, Home `AnimatedHintField`, booking `CustomFormField`/`AppSelectField`) uses the theme's 52 dp `AppSpacing.input`; the 72 dp `AppSpacing.inputLg` and the `contentPadding` params of `AnimatedHintField`/`AppSelectField` were removed.

## 2026-12-10 — One button height (52 dp)
Every button is `AppSizes.buttonHeight` (52). `AppButton` lost its `height:` parameter, `buttonHeightLg`/`socialButtonHeight` were removed, the Material button themes use the same minimum height. The chat composer's 40 dp slots moved to `AppSizes.composerAction`.

## 2026-12-10 — Field map icon
Choose Locations: the Map button is gone; each field has a map icon (`assets/svgs/select_location.svg`, field-icon grey since 2026-12-21; was a full-colour PNG with `tint: false`) as a trailing `FieldIcon` that opens the pin picker for that field. Key `booking_chooseLocation_mapButton` removed (on request), replaced by `…_pickupMapIcon` / `…_dropOffMapIcon`.

## 2026-12-10 — Default field limit
`CustomFormField` without a `maxLength` is capped at `AppConstants.fieldMaxLength` (200) with no counter. An explicit `maxLength` (booking note 500) keeps its counter. Phone, OTP and card fields keep their own formatter limits.

## 2026-12-11 — Sheet handles stay pinned
`AppDraggableSheet` pins its handle (`PinnedHeaderSliver`, so it still drags the sheet) while the content scrolls under it. `AppSheetHandle` now includes its gaps: 16 dp above, 4 dp below (the heading's line adds about 11 dp, so both look equal), so sheet content starts without a leading gap. `AppOptionSheet` scrolls only its options, under the handle and title.

## 2026-12-11 — Booking confirmation buttons
Back to Home comes first, then Cancel as a red `AppTextLink` (was a red Cancel Ride button above it). It keeps its key `booking_confirmation_cancelButton`. The black panel stays; the white-screen version was not kept.

## 2026-12-11 — Trip Details: driver, ride times, tip amount and rating
Added from `GET /api/booking`: driver card (`TripDriverHeader`, shared with Active Ride, which alone shows chat / call), booked on, driver arrived / ride started / ride ended, tip amount with its charge status, and "Your Rating" (`ratingByUser` → `TripRating`). No design yet: plain `AppDetailRow`s. Newly parsed, not shown (not in the API doc): `amountDue`, `initialCaptureSuccess`. Never shown to the rider: `driverAmount` (payout) and `ratingByDriver`. Completed trips cached earlier get the new fields on the next pull to refresh of Past.

## 2026-12-11 — Retry a failed driver tip
`POST /api/rating/user/tip` (API doc, "9. Ratings"). Trip Details shows `tipFailureReason` in a banner, with "Retry Tip" when `canRetryTip`. The button opens `RetryTipSheet` (no design): amount (starts on the failed tip) and saved card (starts on the ride's `cardId`, else the default) with Add card; both are sent. With no saved card listed, `cardId` is left out and the server uses the ride's card. Its card rows are `PaymentCardPicker`, extracted from Ride Summary. 200 = paid or already paid; 400 with an object = declined (returned as a result with its reason, through the new `BadRequestException.data`); 409 = a charge is running: wait `AppConstants.tipChargeWait`, re-read the booking. Same 409 rule on Rate Driver.

Both rating endpoints return only what changed (`BookingRating`), not a booking: it goes out on `BookingUpdatesUseCase.ratings` and is applied to the trip (`TripModel.applyRating`) with no fetch. `totalPayableAmount` includes the tip once paid, so the fare alone is `TripEntity.chargedFare` (`payableAmount`) and the receipt lists the tip on its own line. Follow-up: `BadRequestException.data` in the driver app if it needs it.

## 2026-12-11 — Driver privacy after the ride
Once a trip is no longer live (completed or cancelled), `TripDriverHeader` (Active Ride, Trip Details) hides chat, call and the plate; photo, name, vehicle model and rating stay, for rating and recognising the driver. Active Ride also drops the driver's car from the map (`driverPosition`). UI only: the API still sends the driver's mobile and email.

## 2026-12-11 — Maximum driver tip
A tip is at most $500 (`AppConstants.maxTipAmount`), checked by `AppValidators.tipAmount` on Rate Driver and Retry Tip. App-side only: the API doc lists no limit.

## 2026-12-11 — Saved cards are stored (secure storage)
Replaces "cards are not cached" (2026-12-02, 2026-12-03). `CardRepository` keeps the list from `GET /api/card` in secure storage (`CardLocalDataSource`, key `payment_cards`, tied to the user id, cleared on logout): masked numbers only, never the full number or CVC. Payment, Ride Summary and Retry Tip read it; the API is called only when nothing is stored or on pull to refresh (new on Payment). Add, set default and delete update the stored list. A card changed on another device shows after a pull to refresh. The list is also held in memory (read at dashboard start with `CardUseCase.warmUp`, no API call; forgotten on logout), so these screens open without a skeleton; it shows only on the very first load.

## 2026-12-12 — Profile legal/help rows
Profile lists Disclaimer, Terms and Conditions, Privacy Policy, Refund Policy, Copyright and Help (same set as the driver Settings menu), each opening `StaticPageScreen`. Icons drawn for this app at the developer's request (20px, #292D32 two-tone, like the existing tile icons).

## 2026-12-12 — Menu icon size
Profile menu icons render at `AppSizes.menuIcon` (26) inside the 48 dp card, so they fill more of it.

## 2026-12-12 — Route dot alignment
Route stop dots are centred on the caption line by measuring it (`TextPainter`, text scale included) instead of a fixed gap, so they stay aligned at any font size.

## 2026-12-12 — Edge-to-edge bottom inset
`AppScaffold` matches the driver app: a scrollable body pads `context.bottomInset` inside its scroll view (scrolls behind the gesture handle instead of leaving a band), a `bottomAction` sits above the inset in its own `SafeArea`, and `extendBody` is available for a floating nav. Driver app already does this.

## 2026-12-12 — Downloaded stand-in icons
At the developer's request, missing icons were downloaded instead of waiting for design assets: Material Symbols (Apache 2.0) for my-location, page-not-found, car placeholder (`VehicleImage`) and the Android notification icon (`ic_notification`); activemerchant/payment_icons (MIT) for the Amex and Discover logos. Replace them when the designer's assets arrive.

## 2026-12-12 — Live-ride pushes open tracking
Pushes for an accepted, departed, arrived, waiting, started, extended or re-routed ride open `ActiveRideScreen` (`PushNotificationType.isLiveTracking`). Driver assigned or cancelled still opens Trip details.


## 2026-12-12 — Production iOS bundle ID `com.cluxapp.ios`
Production iOS ships as the existing App Store Connect app (Apple ID `6454791295`, SKU `LuxEnroute`), so its bundle ID is `com.cluxapp.ios` (tests: `com.cluxapp.ios.RunnerTests`). Android production and dev/staging IDs are unchanged. Follow-up: production `GoogleService-Info.plist`, Maps/Places key iOS restriction and Apple Sign In must use the new bundle ID.

## 2026-12-12 — Debug login moved out of env
`DEBUG_EMAIL`/`DEBUG_PASSWORD` removed from env; the test login is `AppConstants.debugEmail`/`debugPassword`, still shown only in debug, non-production builds via `EnvironmentConfig`. Changing it no longer needs build_runner. Driver app: follow-up if it has the same keys.

## 2026-12-12 — Device QA pass 2 (both apps, applied in each)
- Money: `CurrencyUtils.format` always shows `AppConstants.currencyDecimals` (2) places, rounded half up with `CurrencyUtils.round`, so one value reads the same everywhere ($628.27, not $628.26 in one place).
- Dates: `DateTimeUtils.format` returns non-breaking spaces, so a date or time never wraps mid-way; lines break only at separators.
- Narrow screens / large text: `WordFitText` shrinks a word that can't fit instead of splitting it (re-measures, as Android text scaling is nonlinear); segment, chip and nav labels scale down (`FittedBox`); tile titles allow 2 lines; `AppBreakpoints.narrow` (360) stacks or collapses dense layouts.
- Dialogs: every simple title + message dialog has an icon badge from existing assets (permission, complete trip).
- Driver: permission explanations before the system prompts (`PermissionService.explain`; location inside `DeviceLocationService`, so it shows whoever asks first); sign-up marks the photo and terms inline in one pass; earnings weeks are a vertical list.
- Customer: past trips reuse the cached route (no request); the booking sheet opens to fit its form (`AppDraggableSheet.openToContent`); the plate stays on finished rides.
- Open (backend): the "You will be charged" capital Y is the server's cancellation text (L6); older bookings keep their saved "Sector 70, Sector 70" address.

## 2026-12-14 — Display text style (36 / 600)
The booking confirmation title (design 40 / 600, line 50px) is one step down like the other headings: 36 / 600, line 45px (125%). New `AppTextStyles.display` → `displaySmall`.

## 2026-12-14 — Map fit waits until the map is uncovered
A pin pick pops two screens at once, so the booking map got its markers while still hidden behind the closing screen and the camera fit was lost (pickup and drop-off overlapping, zoomed far out). `AppMap` now fits after the frame (new label padding applied) and, if a screen still covers its route, when that transition ends. Labels redraw only when their look changes. Driver app: mirrored in `app_map.dart`.

## 2026-12-14 — Trip Details uses the driver's Ride Details layout
Look only; same fields and actions. One overview card (driver, white vehicle card with the fare under the name, "Booking ID: …"), then the route card with the time, status and ride/cancellation rows above the stops and booked-on, hours, booster seat / meet & greet ticks and the note below; airport details in their own titled card. `RouteCard` gains `header` / `footer` (already in the driver app). Empty terminal / flight lines are now hidden, as in the driver app.

## 2026-12-14 — Ride Summary uses the Trip Details cards
Look only; same fields. Ride Summary now shows `TripOverviewCard` (vehicle only), `TripInfoCard` (time with booked hours above the stops, booster seat / meet & greet ticks) and `TripAirportCard` (terminal, flight) under "Airport Details". `TripInfoCard` / `TripAirportCard` take their widget keys as parameters. Key `booking_rideSummary_hoursRow` removed (hours are in the date line); `booking_rideSummary_airportCard` added.

## 2026-12-14 — Trip status colours and distance in miles (driver customer-fixes #3, #4)
Statuses use palette tones only: assigned `neutral`, on the way / arrived `inverse`, on trip / completed `success`. Trip time and distance take the actual value only when above 0 (the API sends 0 until the ride ends), else the estimate. Distance is kept in the API's miles (`TripEntity.distanceMiles`, cache key `distanceMiles`) and shown through `AppConstants.distanceUnit` + `DistanceUnit` (`kmPerMile` removed). Same as the driver app.

## 2026-12-14 — Trip fare shown like the driver app
`TripVehicleRow` always puts the fare at the end of the row in `headlineSmall` (the `fareBelowName` variant was removed) and shows `fareDetails.total` when sent, else the booked fare, the same as the driver's `RideVehicleRow` (`Ride.fareTotal`). The driver already does this.

## 2026-12-14 — Ride Summary time and distance estimated in the app
The booking APIs send no trip time or distance before booking, so `BaseMapsService.route` now returns a `DrivingRoute` (path, `distanceMeters`, `duration`, field mask extended) from the same `computeRoutes` call that draws the booking map: no extra request. `BookingRequestState.toDraft` copies its minutes and miles into `BookingDraft` (display only, never sent), and `bookingTrip` shows them on Ride Summary. Order: the fare estimate's `fareBreakdown.trip` (when sent, > 0) → the booking form's route → a route fetched once on Ride Summary (`RideEstimateCubit`, when the form's failed) → hidden. Hourly rides have no route, so the row stays hidden. Follow-up: the driver app's `BaseMapsService.route` can return `DrivingRoute` too (same shape).

## 2026-12-14 — "Trip" in all user-facing text
UI strings say "trip", never "ride" (Cancel Trip, Trip Summary, Trip fare …). Code names (`trip_history`, `Trip…` classes, ARB keys, widget keys) stay as they are. Some lines were reworded rather than swapped: "ready to go", "trip type", "smoother trip experience", and the vehicle-picker title is "Choose Vehicle".

## 2026-12-14 — Trip Details payment card tile radius
The payment card tile uses `AppRadius.tripCard` like the other Trip Details cards, via a new optional `AppTile.borderRadius` override.

## 2026-12-14 — Bordered vehicle photos: clip + border on top
Boxes with a border around a vehicle photo (`AppIconBox`, the vehicle info dialog box) clip their content and draw the border in front, with inner padding wider than the corner curve so the clip never cuts the image.

## 2026-12-14 — Person header: trim outer line-height space
The details line's 140% line height added space above and below it, so the gaps in `AppPersonHeader` looked uneven. Its texts use `AppTextStyles.trimOuterLeading`, and the gap under the name is `xxs` (the font keeps descender room below the name), so the gaps above and below the details line look the same.

## 2026-12-14 — Map: Google logo kept in its corner
The label chips' side room was map padding, which also moves the Google logo (bottom-left of the padded area). Only the top room stays map padding; the sides go into the fit padding.

## 2026-12-14 — Disabled links dim; opposite actions lock each other
`AppTextLink` fades to `AppOpacity.disabledContent` when `onTap` is null, like `AppButton` (same as the driver app). While one of two opposite actions sends a request, the other is disabled: Rate Driver (Skip ↔ Submit), Cancel Trip (Keep My Ride ↔ Confirm Cancellation), `AppDialog` (Cancel / secondary ↔ confirm), Change Contact (Edit number ↔ Verify).

## 2026-12-14 — Refit button on every map
`AppMap` shows `MapFocusButton.recenter` by default (`showRecenter`), above the focus button, so trip details / cancel trip and Choose on Map can refit too. Booking Request and Active Ride turn it off and keep their own button above the sheet; Home turns it off (one pin, the focus button covers it). With no pins (pin picker) refit returns to `initialTarget`.

## 2026-12-14 — Map: cap the bounds-fit padding
The maps SDK applies the bounds padding on all four sides, so the chips' side room (#9) made it larger than a small map (trip card, map above a sheet) could hold: the fit failed on Android (only logged) and zoomed out on iOS, so pins weren't fitted and refit did nothing. The padding is now capped at a quarter of the padded map's short side.

## 2026-12-21 — Vehicle perks from the API
Vehicles now send `subtitle` and a `perks` object (sample response from the backend; not in the Postman collection yet). `VehiclePerks` parses every perk field. Ride Information builds its lines from it: free wait (`perks.freeWaitingMins`, falling back to the top-level field), airport wait, all-inclusive, internet, chauffeur, meet and greet (free or `CurrencyUtils.format`'d charge), and free cancellation (minutes worded as hours + minutes). The subtitle replaces the tagline in the dialog's "( … )" line; the tagline still shows when no subtitle is sent.

## 2026-12-21 — Reference collection and design screenshots removed
`docs/api/lux_livery.postman_collection.json` and `assets/design_reference/` are deleted (out of date). API details now come from the doc or sample response the developer provides with each task; designs from the design file.

## 2026-12-21 — `guardCall` catches every throw
Dio timeouts (30 s) already fail correctly (`test/core/network/dio_timeout_test.dart`). But `guardCall` only caught `Exception`, so a parse `TypeError` escaped, the cubit stayed on `loading`, and its `isLoading` guard blocked Retry (QA: endless loader). Non-`Exception` throws are now logged and returned as `DataFormatException`. Driver app: mirror in `core/network/utils/guard_call.dart` (follow-up).

## 2026-12-21 — All Stripe card-brand logos in `assets/images/cards/`
`CardScheme` now covers every Stripe brand (adds Diners Club, JCB, UnionPay, Cartes Bancaires, eftpos AU, Interac). All brand logos are SVGs in `assets/svgs/cards/` (Visa/Mastercard PNGs replaced by SVGs; `assets/images/` holds raster images only). The SVGs come from the MIT-licensed `activemerchant/payment_icons` set, the source of the earlier Amex/Discover ones; their `color(display-p3 …)` style fills are stripped (flutter_svg can't parse them and drew the logos blank). `cardScheme` is sent as Stripe's brand id (`diners`, `unionpay`, `cartes_bancaires`, `eftpos_au` …). Open: confirm the backend accepts these; cards added before this change were saved as `other`. In `PaymentCardTile`, brand logos fill the leading slot with no icon box; an unknown brand shows `cards/generic.svg` (Apache-2.0 `aaronfagan/svg-credit-card-payment-icons`, recoloured to `AppColors.black` + `yellow` chip). Driver app: mirror only if it shows saved cards (follow-up).

## 2026-12-21 — Ride Summary needs a card to continue
With no saved card the payment slot shows the Payment page's empty state (`NoSavedCards`, `inline`: smaller image, secondary button; Retry if the list failed) and Continue is disabled (`RideSummaryState.canBook`). The cubit's `kAddCardToBook` guard stays as a fallback. `AppEmptyState` gained optional `padding` / `actionGap` for this

## 2026-12-21 — Permissions asked like the driver app
Location and notifications are asked as in the driver app: an explain dialog first (`PermissionService.explain`, icon + `AppPermission` title/why, Continue), then the system prompt; refused for good → an "Open Settings" dialog with the permission's own title and message. Wording lives in `core/enums/AppPermission` (+ `PermissionAccess`). Notifications are asked through FCM only (the extra Android plugin prompt was dropped, it could prompt twice). Every settings dialog names what to turn on (camera and photos too, `ImagePickSource.deniedTitle`); the generic "Permission Required" text is gone. The driver's ride-step gate (`ensureForRide`) is driver-only.

## 2026-12-21 — Ride Summary customer details always shown
Customer details (name) and notes now show on Ride Summary in every case, not only with Meet & Greet. The create API still has no passenger-name field, so the name is sent as `meetAndGreetUserName` only with Meet & Greet (see 2026-12-03).

## 2026-12-21 — Ride Summary edit icon
The customer name's "Edit" text link is now the `edit.svg` icon in the accent yellow (`FieldIcon` gained `color`); key value kept.

## 2026-12-21 — Ride Summary stops editable
Yellow edit icons at the end of pickup / drop-off open Choose Location; new stops re-estimate the chosen vehicle's fare on Ride Summary (`RideTripCubit`, skeleton while loading, Continue waits; no fare → Continue re-estimates). Choose your Ride and the booking form are not updated on back.

## 2026-12-21 — Ride Summary trip fully editable
Time (Pickup date screen), hours (shared `booked_hours_sheet.dart`, also used by Where to?), booster seat and meet & greet re-estimate the fare: all are in the estimate body (`scheduledEpoch`, `bookedHours`, `hasBoosterSeat`, `isMeetAndGreetService`). Terminal / flight number (`AirportDetailsSheet`) don't. Edit icons are grey (`onSurfaceVariant`), not yellow. Airport pickup itself is not toggled here.

## 2026-12-23 — Pickup time: clock picker, too-soon refused on Schedule
Pickup Date's 30-min slot chips are replaced by a time field (`AppSelectField`) that opens Flutter's clock dial (`showTimePicker`, themed by `CustomTimePickerTheme`), so any minute can be picked (`pickupSlotInterval` removed). It opens on today at the current time (next minute), with no lead time added. A past time today is refused with an error toast (the dial can't disable times). Schedule checks the minimum lead time (server window, else 2 h): too soon → the "Alert" (wording from the client screenshot) with a tappable number and a Call button for the new `SUPPORT_PHONE` env key (no key → OK only). The last day is the last whole day inside the window. Key `booking_pickupDateTime_timeSlot_<HH:mm>` removed (approved), `booking_pickupDateTime_timeField` added. The support number has no API yet, so it lives in env.

## 2026-12-28 — Social login sends the provider ID token
`social/login` now sends `idToken` (Google `authentication.idToken`, Apple `identityToken`) on the first call and the signup call; the API verifies it. `googleId` / `appleId` / `email` are still sent until the API makes `idToken` required. `LoggingInterceptor` masks `idToken` and `otpToken`. Apple on Android returns no `userIdentifier`: the id (and email) come from the identity token's claims (`JwtUtils.claims`, unverified; the server verifies). Driver follow-up: same masking in its `LoggingInterceptor`.

## 2026-12-28 — Apple "Hide My Email" in the profile header
For a relay address (`@privaterelay.appleid.com`, `String.isAppleRelayEmail`) the profile header shows the rider's phone number instead of the random email; Personal Details keeps the real address. Mail reaches relay addresses only once the sending domain is registered with Apple (Sign in with Apple for Email Communication).
