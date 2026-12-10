# WebView plan

Date: 2026-12-10 · Branch: `feature/2026-12-10-webview` · Status: Done

## Goal
Static web pages (Terms, Privacy …) open inside the app, and chat photos open full screen.

## Scope
- In: one shared in-app WebView screen. Static pages from the API. Sign-up Terms/Privacy links open it instead of the browser. A full-screen image viewer, opened from chat image bubbles.
- Out: store link and `tel:` (they stay external), payment checkout (no hosted-checkout API), and entry points for pages no design shows yet.

## API
- `GET /api/webview/:status` (public). It **redirects (302)** to the page, so the WebView loads `baseUrl + path` directly. There's no data layer and no fetch. `status`: `termsNConditions`, `privacyPolicy`, `copyRight`, `help`, `refundPolicy`, `disclaimer`. A new `ApiEndpoints.staticPage(status)`.
- `GET /api/webview` (the list) isn't needed, because the redirect path already resolves each page.

## Structure
- `core/enums/static_page.dart`: `StaticPage` enum (`apiValue`, plus a `title(l10n)` extension).
- `core/widgets/web_view/app_web_view_screen.dart`: title and URL. Loading uses `AppLoadingIndicator.page()`, errors use `AppEmptyState` with a retry action (it gets one if it lacks one), and state lives in a `ValueNotifier` (no `setState`). It loads HTTPS only, ignores sub-resource errors, and sends non-http(s) links (`mailto:`, `tel:`) to `UrlLauncherUtils`. It doesn't copy Zippiee's cleartext/ATS exceptions, UA override or URL polling.
- `core/widgets/image_viewer/image_viewer_screen.dart`: `InteractiveViewer` around `UniversalImage`, so photos keep the disk cache. Pinch to zoom, close button. This is **not** a WebView: a WebView would bypass the image cache rule.
- Routes: `/web-page` (args: title, URL) and `/image-viewer` (args: path, source type).
- `LegalLinks` opens the static pages in the app. `_ChatImage` taps open the viewer (resolves the TODO).
- Removed: env `TERMS_URL` / `PRIVACY_URL` (the API is the single source).

## Impact
- New package `webview_flutter` (approved). Core widgets and router. The env classes are regenerated.
- Driver app: the same core widgets apply there. Listed as a follow-up in `decisions.md`.

## KB updates
`dependencies.md`, `environments.md`, `folder-structure.md`, `components.md`, `decisions.md`, README status.

## Test plan
Enum and URL-builder unit tests. Widget-key tests for the WebView screen and the image viewer. Architecture tests pass. Regenerate the Appium mapping.

## Open
- Help, Copyright, Refund and Disclaimer have no entry point in any design. Should they get Profile tiles (needs icons) or wait?
