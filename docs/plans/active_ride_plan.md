# Active ride plan

Date: 2026-12-09 · Branch: `fix/2026-12-09-customer-fixes` · Status: Integrated

- **Goal:** the customer follows a ride on one map screen copied from the driver app's Active Ride, with less detail. Existing Trip History screens stay unchanged. The card still opens Trip Details.
- **Entry:** a primary "Go to ride" button at the bottom of Trip Details, above Cancel Ride, as in the driver app. It shows once a driver is assigned and the ride is not over (`driverAssigned`, `driverEnRoute`, `driverArrived`, `onTrip`).
- **Screen** (`/trip-history/active`, trip as `extra`): full map with the route and pickup/drop-off pins, plus the driver's last known position (`driverDetails.currentLocation`). Back and focus buttons sit above an `AppDraggableSheet`. The sheet shows:
  - the status as the title;
  - the driver (avatar, name, rating, vehicle and plate) with a call button;
  - Booking ID and Booked On, then the pickup time;
  - `RouteCard`;
  - a Cancel link while `canCancel`, which goes to the existing Cancel Ride flow.

  There is no step button: only the driver can move the ride to the next step.
- **Data:** no new API.
  - Parse `driverDetails` into `BookingDriver` (every field, ported from the driver app's `RideDriver`).
  - Add `createdAt` (Booked On) to `TripEntity`/`TripModel`.
  - Status changes come from the existing trip push updates, as on Trip Details.
- **Reuse:** core `AppMap`, `AppDraggableSheet`, `MapFocusButton`, `AppCircleButton`, `RouteCard`, `AppDetailRow`, `UrlLauncherUtils`, plus the existing `TripRouteCubit`. Port the driver app's `AppSectionCard` and its rider header (as a driver header) into core, reviewed for bugs.
- **Done:** widget keys, `TripHistoryWidgetKeys` test, key mapping regenerated, KB (`folder-structure.md`, `decisions.md`, README).
- **Live (MQTT, 2026-12-09):** the booking topic moves status / destination (`TripDetailsCubit`); the driver's location topic moves the driver marker (`DriverLocationCubit`). See `docs/api/mqtt_backend.md`.
- **Open / later:** chat (`TODO(chat)`, no customer chat yet); car marker with heading + "Updated … ago" (`TODO`s); Rate driver after completion (`POST /api/rating/user`, its own plan).
