# App update plan

Date: 2026-12-10 · Branch: `feature/2026-12-10-app-update-check` (both apps) · Status: Done (requested 2026-12-10)

- **Goal:** on launch, ask the server whether this build must or can be updated; show the existing `UpdateAvailableDialog` (optional: Update Now / Update Later; forced: blocking, store only).
- **API:** `GET /api/version/check?v=<version>&appType=<android|ios>` (public) → `{ forceUpdate, optionalUpdate, message }`. `latestVersions` and `POST /api/version` are admin/info only, not used by the apps.
- **Files:** `lib/features/app_update/` (customer `appType` only; the driver app keeps its own `androidD`/`iosD`), `AppUpdateGate` in `App`'s builder, env `APP_STORE_ID` (iOS store link).
- **Open:** no response example in the API doc; App Store IDs not known yet (iOS "Update Now" toasts until set).
