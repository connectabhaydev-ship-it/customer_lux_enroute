# Home plan

Date: 2026-12-02 · Branch: `feature/2026-12-02-home` · Status: **Done** (2026-12-02)

- Home tab (`/home`): time-of-day greeting with the user's first name, bell (notifications), map, "Where to?" drop-off field (rotating hints) and saved places (`AppTile`).
- `HomeCubit` (HydratedCubit) caches saved places; debug builds show `FakeSavedPlaces` until the places API exists. Name comes from the session (`AuthUseCase.currentUser`).
- Map: `AppMap` centred on the current location (`HomeCubit.locate` → `BaseLocationService`; not cached).
- Open: bell, drop-off search and place taps are TODOs until Notifications / Booking exist.
