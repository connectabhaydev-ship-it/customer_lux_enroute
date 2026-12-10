# WebView: reference implementation (Zippiee driver app)

Last updated: 2026-12-10

How the Zippiee driver app (`~/AndroidStudioProjects/zippiee/zippiee_mobile_driver`) uses WebViews, and what to change before using the pattern here. This is a reference only. Lux Enroute's own version is `AppWebViewScreen` (see `docs/plans/webview_plan.md`).

## Packages and native setup
- `webview_flutter: ^4.14.1`, `webview_flutter_android: ^4.10.0` (for Android-only viewport settings), `url_launcher` (already in our app).
- Android: `INTERNET` permission, `hardwareAccelerated="true"`. It also sets `usesCleartextTraffic="true"`; **don't copy this**.
- iOS: `NSAppTransportSecurity › NSAllowsArbitraryLoads`; **don't copy this**. HTTPS needs no exception.

## 1. Hosted payment checkout (Paystack, Korapay, …)
Files: `lib/features/payments/checkout/` and `presentation/pages/hosted_checkout_page.dart`.

**Structure (open/closed by provider):**
- `HostedCheckoutPage`: one shared screen that holds the WebView plumbing. Inputs: `handler`, `authorizationUrl`, `callbackUrl?`, `expectedReference?`, `cookies`.
- `HostedCheckoutHandler` (abstract): the provider rules. These are cancel, close and callback URL detection, how the reference is read from a URL, the JS hooks script, the bridge channel name, parsing of bridge messages, and `verifyOnDismiss`.
- `StandardHostedCheckoutHandler`: strict default rules for providers other than Paystack. `KorapayHostedCheckoutHandler` extends it (`detectOutcomeText`). `PaystackHostedCheckoutHandler` keeps its own rules.
- `GenericHostedCheckoutHandler`: fallback for a provider the API lists but that has no handler yet.
- `HostedCheckoutRegistry.resolve(providerKey)`: the only place a provider key is mapped to a handler (registered in DI). With no key it uses Paystack. An unknown key gets the generic handler.
- `HostedCheckoutUrlUtils`: compares URLs, reads the reference from the query or the fragment, and detects cancel paths and statuses.
- `HostedCheckoutHooks.installScript(...)`: JavaScript injected after every page load. Running it twice is safe (a window flag guards it).

**Result:** a sealed `HostedCheckoutResult`:
- `HostedCheckoutCallbackReached(reference)`: the flow finished. This is **never proof of payment**. The caller always verifies the reference with the backend.
- `HostedCheckoutCancelled(reference?, shouldVerify)`: the user left or the page closed. With `shouldVerify`, the caller checks the reference once anyway, because Korapay can finish in the page without telling the WebView.
- `null`: popped without a result, treated as cancel.

**Completion detection (several signals, the first one wins, guarded by a `_handled` flag):**
1. `onNavigationRequest`: a cancel URL → cancel. A callback URL → finish, then `prevent`. http(s) → navigate. A custom-scheme callback → finish. Any other scheme (`intent://`, bank apps, USSD) → `launchUrl(externalApplication)`, then `prevent`.
2. `onPageStarted` / `onPageFinished` / `onUrlChange` → the same URL matcher. It also remembers the last reference seen and whether a completion signal was seen.
3. JS bridge (`addJavaScriptChannel`): the injected hooks report SPA URL changes (`pushState`/`replaceState`/`popstate`), `postMessage` outcomes from the page or iframe, and `window.close()`. Korapay also uses a `MutationObserver` on the page text for success, failure and "session ended".
4. Polling `controller.currentUrl()` every second, for client-side routes that fire no navigation event.
5. Dismiss (back, close button, iOS swipe; `PopScope(canPop: false)`): it reads the live URL first. If a completion signal was seen, it finishes with the reference. Otherwise it cancels.
- A callback reference that differs from `expectedReference` shows a "verification failed" view instead of finishing.

**Android viewport fix:** through `AndroidWebViewController`: `setUseWideViewPort(true)`, `setTextZoom(100)`, `enableZoom(false)`. The JS also forces a `width=device-width` viewport meta tag. Without these, the checkout page is shown zoomed out.

**Errors:** only `onWebResourceError` with `isForMainFrame != false` shows the error and retry view. Failed third-party assets are ignored, and so are errors after a callback has been handled.

**Caller pattern** (`onboarding_page.dart`, `wallet/deposit_page.dart`): the bloc emits a pending checkout. A `BlocListener` (with `listenWhen` so it opens only once) awaits `Navigator.push<HostedCheckoutResult>`. It then checks `isClosed`, skips if the payment was already verified, and dispatches either a verify event or a cancel event.

## 2. Document viewer (uploaded image or PDF)
File: `lib/common/widgets/document_viewer_page.dart`.
- `documentViewerUri(url)`: on Android a PDF goes through `docs.google.com/gview?embedded=true&url=…`, because Android's WebView can't render PDFs. iOS renders them natively.
- Images are wrapped in a small HTML page (`loadHtmlString`, `object-fit: contain`, the URL escaped as an HTML attribute), so they fit the screen width.
- Fallback: if the main page fails to load and it isn't a connectivity error (`connect` / `hostLookup` / `timeout`), the file is opened **once** outside the app (`launchUrl(externalApplication)`) and the page pops. This covers iOS Lockdown Mode, WebKit error 102. Otherwise the error view and retry show.
- Status is a `ValueNotifier<DocumentViewerStatus>`. The `WebViewWidget` is the builder's `child`, so it stays mounted while the loader and error views sit on top of it.

## 3. Platform documents (FAQ, Privacy Policy, Terms)
File: `features/platform_documents/presentation/pages/platform_document_page.dart`.
- `PlatformDocumentCubit` loads `GET /platform-documents/{audience}/{type}` → the file URL. It then tracks the WebView: `pageLoaded()` / `pageFailed()`.
- States: loading → loaded (WebView via `documentViewerUri`) / empty / failure (retry). The same open-outside-the-app fallback as the document viewer.

## 4. Legal HTML page
File: `lib/common/widgets/legal_document_page.dart`.
- Loads `GET /legal/{document}`, which returns a self-contained HTML page. The path comes from an onboarding field's `link.url`.
- The path is **appended** to the base URL, not passed through `Uri.resolve`, so the service prefix isn't lost. A path that starts with `/api/` is joined to the root URL. A bare path is joined to the root URL plus the API version.

## Fix before using here
The code breaks these project rules or has these problems:
- **Rules:** `setState` (use a Cubit or `ValueNotifier`), `debugPrint` (use `AppLogger`), `Icons.*` (use asset icons), raw `EdgeInsets`/`SizedBox`/`Duration(seconds: 1)` (use tokens and `AppMotion`), `AppTestKeys` (use `core/widget_keys/`), `.tr()` strings (use ARB / `context.l10n`), and the default `Scaffold` loader (use `AppLoadingIndicator.page()`).
- **Security:** don't copy `usesCleartextTraffic` / `NSAllowsArbitraryLoads`. Debug logs print checkout URLs and references, so mask them or drop them. `JavaScriptMode.unrestricted` on the document viewers isn't needed for a plain PDF or image unless gview needs it.
- **Privacy:** the Android PDF path sends the document URL to Google (gview). Signed or private file URLs leak there. A native PDF viewer needs a new package, so ask first.
- **Robustness:** `documentViewerUri` uses `Uri.parse`, which throws on a bad URL; use `tryParse`. The checkout polls `currentUrl()` every second for the whole session. The `'Flutter;Webview'` user-agent override can break provider pages, so check whether it's needed. `_handled` isn't reset by `_retry` once a callback has fired, which is fine because the page pops, but keep it in mind.
- **Dependencies:** `webview_flutter` and `webview_flutter_android` aren't in this app yet. Adding them needs approval (rules › Dependencies).
