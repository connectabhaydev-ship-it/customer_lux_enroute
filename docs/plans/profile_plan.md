# Profile plan

Date: 2026-12-01 · Branch: `feature/2026-12-01-profile` · Status: **UI done** (2026-12-01)

- Profile tab: dark header + photo, name/email from the session user, menu (Personal Details, Change Password, Payment, Delete Account, Logout).
- Personal Details (2026-12-02): `/profile/personal-details` (read-only, Edit) and `/edit` (Edit Profile, Save Changes) — one `PersonalDetailsScreen(editing:)`, routes in `ProfileRoutes` on the root navigator (cover the bottom nav).
- Change Password (2026-12-02): `/profile/change-password` — current / new / confirm, `AppValidators.newPassword` (must differ from current); Save is a TODO until the API exists.
- Payment (2026-12-02): `/profile/payment` — saved cards (`AppTile` card + logo in `AppIconBox`, masked number, bin → confirm → remove), `PaymentMethodsCubit` (`cache: off`, sensitive), empty state; load / delete / add-card are TODOs until the API and add-card design exist.
- Card details (2026-12-02): `/profile/payment/add` (Add Account), `/card` (read-only, Edit), `/card/edit` (Save Changes) — one `CardDetailsScreen`; add/update API and card logos are TODOs.
- Get profile API (2026-12-02, `feature/2026-12-02-profile-setup`): `GET /api/users/profile` → `ProfileRemoteDataSource` → `ProfileRepository` → `ProfileUseCase` → the response is merged into the stored session user (`UserEntity.mergedWith`, one record with login). Fetched at dashboard start only when no user is stored (`DashboardShell` provides `ProfileCubit`, silent; also after a restart) and on pull to refresh (alert on failure); the Profile tab only reads the stored user. Profile update must also merge via `AuthRepository.updateCurrentUser`.
- Next: update-profile + photo API (Save and the photo badge are TODOs), remaining sub-screens.
