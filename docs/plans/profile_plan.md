# Profile plan

Date: 2026-12-01 · Branch: `feature/2026-12-01-profile` · Status: **UI done** (2026-12-01)

- Profile tab: dark header + photo, name/email from the session user, menu (Personal Details, Change Password, Payment, Delete Account, Logout).
- Personal Details (2026-12-02): `/profile/personal-details` (read-only, Edit) and `/edit` (Edit Profile, Save Changes) — one `PersonalDetailsScreen(editing:)`, routes in `ProfileRoutes` on the root navigator (cover the bottom nav).
- Next: update-profile + photo API (Save and the photo badge are TODOs), remaining sub-screens.
