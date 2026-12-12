# Driver app: changes needed

Fixes made in `customer_lux_enroute` that the driver app (`driver_lux_enroute`) still needs. The customer project never edits the driver code; this list is handed to the driver team, who apply it there.

Each item: **what** is wrong, **where** (driver file / feature), the **fix** (with the customer file that already does it). Status is `open` until the driver team confirms it is done; then mark it `done YYYY-MM-DD`.

## Open

| # | Found | What | Where (driver) | Fix / customer reference | Status |
|---|---|---|---|---|---|
| 1 | 2026-12-12 | A screen that sets no status-bar style keeps the previous one (white icons on white after a dark screen) | `core/widgets/app_scaffold.dart`; raw-`Scaffold` map screens (Active Ride) | `AppScaffold.systemUiStyle` (default `AppSystemUi.dark`, as an `AnnotatedRegion`); map screens wrap their `Scaffold` in a dark region. Ref: customer `app_scaffold.dart`, `booking_request_screen.dart` | open |
| 2 | 2026-12-12 | `AppDraggableSheet` reports only drags, so buttons floated above it end up under the sheet when its content grows | `core/widgets/bottom_sheets/app_draggable_sheet.dart` | Listen to a `DraggableScrollableController` and report its size after the frame. Ref: customer `app_draggable_sheet.dart` | open |

## Done

_None yet._
