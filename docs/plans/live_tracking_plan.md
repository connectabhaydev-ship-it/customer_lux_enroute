# Live tracking plan

Date: 2026-12-10 · Branch: `feature/2026-12-10-live-tracking` · Status: Done (customer); driver app: follow-up

## Goal
The car glides smoothly between MQTT fixes (one about every 4–5 s) and turns to face its direction of travel. The route line shrinks behind it. The route API is called once per leg.

## What exists (reused)
- `lux/{env}/driverLocation/{driverId}`: retained, with `point`, `heading`, `speed`, `accuracy` and `recordedAt`. Read through `RideTrackingUseCase` into `DriverLocationCubit`. The subscription follows the trip's driver and stops when the trip isn't live. Reconnects re-subscribe, and the retained fix brings the app up to date.
- `AppMap` already glides markers. It interpolates linearly with one `Ticker`, turns the short way round 0/360°, and has stable marker and polyline ids.
- `TripRouteCubit` (HydratedCubit per trip) calls `BaseMapsService.route` once and caches the result.

## Problems to fix
- `AppMap` refits the camera on **every** marker move, so the camera animates on each MQTT fix.
- The glide ticker rebuilds `GoogleMap` on every vsync frame (60 FPS).
- Fixes are not filtered: stale, out-of-order, duplicate, `0,0` and jitter fixes all move the car.
- The route always runs pickup → drop-off. It never shrinks, and there is no driver → pickup leg.

## Changes (customer)
- **`core/utils/geo_utils.dart`** (new, pure). Distance (haversine), bearing, and nearest point on a segment.
- **`core/utils/route_progress.dart`** (new, pure). Holds one leg's points and the index plus fraction travelled so far.
  - `advance(fix)` searches **forward only**, within a window (`RealtimeConstants.routeMatchAheadMeters`, ~300 m). Far-ahead loops and backtracking therefore never cut future segments.
  - A fix more than `offRouteMeters` (~50 m) away is off the route: nothing changes.
  - `remaining` returns the snapped point plus the rest of the line.
  - It runs once per accepted fix, never per animation frame.
- **`TripRouteCubit`** is extended rather than duplicated. Its state gets the leg's ends, as the driver app's `RideRouteState` already has.
  - Leg by status: `driverAssigned`, `driverEnRoute` and `driverArrived` use driver → pickup, with the origin taken from the first fix. `onTrip` uses pickup → drop-off, or no route for hourly trips.
  - The route is fetched once per leg.
  - Before the pickup, Active Ride draws driver → pickup **and** pickup → drop-off as one line (both fetched once), so the whole trip is in view even when the driver is already at the pickup.
  - Within 100 m of the pickup, by any road, the whole driver → pickup line goes (added 2026-12-15).
  - A drawn route is never fetched again (rerouting removed 2026-12-15). A failed call is retried at most 3 times, 60 s apart.
  - Trip details and cancel ride keep pickup → drop-off and behave as now.
- **`DriverLocationCubit`** gets a fix filter:
  - drop invalid fixes (`0,0`, NaN);
  - drop duplicates and fixes whose `recordedAt` is not newer than the last one;
  - drop moves under `jitterMeters` (~3 m, or less than the fix's accuracy);
  - heading comes from the fix, or from the bearing since the last fix when the car moved.
- **`AppMap`**:
  - glide repaints are throttled to ~10 FPS (`AppMotion.mapMarkerFrame`, 100 ms), still with one `Ticker` that stops when idle;
  - the camera refits only when the route or the fixed pins change, not when the car moves;
  - a fix arriving after a long gap (app resumed, `recordedAt` stale) snaps instead of gliding;
  - the polyline is updated in place under its existing id.
- **Active Ride**: a `BlocListener` passes each accepted fix to `TripRouteCubit.progress(fix)`, which emits the remaining line. The screen keeps no logic of its own. Nothing changes visually.

## Driver app (mirror)
- Same `GeoUtils`, `RouteProgress` and `AppMap` changes, and the same leg rules in `RideRouteCubit`.
- Its car comes from its **own** location stream (`BaseLocationService`), never from the customer's location. Normal and pick & drop trips: driver → pickup, then pickup → drop-off. Hourly: driver → pickup only.

## Test plan
- Unit tests:
  - `GeoUtils`: distance, bearing, and the 0/360 turn.
  - `RouteProgress`: forward match, GPS noise, backtracking, a loop that passes near a later segment, off the route and back on it.
  - `TripRouteCubit`: legs, one call per leg, failed-call retries, hourly.
  - `DriverLocationCubit` filter.
- Widget test: `AppMap` does not move the camera when only the car moves, and stops the ticker when idle.
- `flutter analyze` and `flutter test`.

## KB
`decisions.md` (thresholds, legs), `components.md` (`AppMap`), `folder-structure.md` (new utils), README status.

## Open questions
1. Should the customer also see the driver → pickup leg before pickup? This costs one route call per leg. Recommended: yes.
2. Driver app: its working tree has uncommitted work on `feature/2026-12-10-live-tracking` (location publisher). Should the mirror go on top of that work in this task, or in a follow-up session?
