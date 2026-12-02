# Trip History plan

Date: 2026-12-02 · Branch: `feature/2026-12-01-profile` · Status: **UI done, no API** (2026-12-02)

- `/trip-history` tab: centred title, Upcoming / Past `AppSegmentedControl`, `TripCard` list per tab, `AppEmptyState` when a list is empty.
- `TripHistoryCubit` (HydratedCubit) holds the upcoming and past lists, starting empty. `TripModel` maps JSON for the cache and later the API.
- Open: trips API (data source, repository, use case, `load()`), trip details screen, a blue colour for "Driver assigned", a vehicle placeholder image and copy for the Past empty state.
- Temporary: `data/fake/fake_trips.dart` seeds the cubit in debug builds (`TODO(trips)`: remove when the API is wired).
