# Driver app: changes needed

Fixes made in `customer_lux_enroute` that the driver app (`driver_lux_enroute`) still needs. The customer project never edits the driver code; this list is handed to the driver team, who apply it there.

Each item: **what** is wrong, **where** (driver file / feature), the **fix** (with the customer file that already does it). Status is `open` until the driver team confirms it is done; then mark it `done YYYY-MM-DD`.

## Open

| # | Found | What | Where (driver) | Fix / customer reference | Status |
|---|---|---|---|---|---|
| 6 | 2026-12-14 | `AppTile` gains an optional `borderRadius:` override (default unchanged), so a card tile can match the section cards beside it (`AppRadius.tripCard`) | `core/widgets/tiles/app_tile.dart`; trip details payment card tile, if the driver shows one | Add the param. Ref: customer `app_tile.dart`, `trip_payment_details.dart` | open |
| 7 | 2026-12-14 | `AppIconBox` clips its content to its shape and draws the border as a foreground decoration, so a vehicle photo never covers the border; the `allXs` padding keeps contained images clear of the rounded corners | `core/widgets/app_icon_box.dart`; trip rows / on-trip card car images, profile menu icons, card logos | Same change. Ref: customer `app_icon_box.dart` | open |

## Done

| # | Found | What | Where (driver) | Fix / customer reference | Status |
|---|---|---|---|---|---|
| 1 | 2026-12-12 | A screen that sets no status-bar style keeps the previous one (white icons on white after a dark screen) | `core/widgets/app_scaffold.dart`; raw-`Scaffold` map screens (Active Ride) | `AppScaffold.systemUiStyle` (default `AppSystemUi.dark`, as an `AnnotatedRegion`); map screens wrap their `Scaffold` in a dark region. Ref: customer `app_scaffold.dart`, `booking_request_screen.dart` | done 2026-12-14 |
| 2 | 2026-12-12 | `AppDraggableSheet` reports only drags, so buttons floated above it end up under the sheet when its content grows | `core/widgets/bottom_sheets/app_draggable_sheet.dart` | Listen to a `DraggableScrollableController` and report its size after the frame. Ref: customer `app_draggable_sheet.dart` | done 2026-12-14 |
| 3 | 2026-12-14 | Profile tab redesign: menu rows are grey bordered cards (Delete Account and Logout: no chevron; Logout red-tinted with red title and a red `AppIconBox(color:)` with a white glyph), 64px tall (48 icon box + 8 vertical padding), 8px gaps, bare chevron #0F0F0F at 50%, centred avatar half over a flat header edge with 24 dark above it, centred name/email | Profile screen, `profile_menu_tile.dart`, `profile_header.dart` | Ref: customer `profile_menu_tile.dart`, `profile_header.dart`, `profile_screen.dart` | not applicable 2026-12-14 (driver Settings tab keeps its own design) |
| 4 | 2026-12-14 | New stylesheet style `AppTextStyles.display` (36 / 600, line 45px) mapped to `displaySmall` | `core/design_system/tokens/app_text_styles.dart`, `theme/app_light_theme.dart` | Add the style and theme mapping. Ref: customer `app_text_styles.dart`, `app_light_theme.dart` | done 2026-12-14 |
| 5 | 2026-12-14 | Signed-out-elsewhere dialog: `AppDialog`/`BaseDialogService.confirm` gain `illustration:` (artwork shown as-is, no badge); new token `AppSizes.dialogIllustration` (160); asset `assets/images/account_logged_out.png` (precached); ARB `kSessionEndedTitle`/`kSessionEndedMessage` reworded (generic, not "logged in elsewhere"), new `kLogInAgain` | `core/widgets/dialogs/app_dialog.dart`, `core/services/dialog_service/`, `app_sizes.dart`, `precache_assets.dart`, `injection_container.dart` (`_showSessionEndedDialog`) | Copy the PNG, add the param + token, show the dialog with `illustration:` and `kLogInAgain`. Ref: customer files above | done 2026-12-14 |
| 8 | 2026-12-14 | Even gaps in `AppPersonHeader`: name and details lines use new `AppTextStyles.trimOuterLeading` (no line-height space above the first / below the last line), so the `xs` gaps around the details line match | `core/design_system/tokens/app_text_styles.dart`, `core/widgets/avatar/app_person_header.dart` (Active Ride driver/customer header) | Add the token and set `textHeightBehavior:` on both texts. Ref: customer files above | not applicable 2026-12-14 (driver `RideRiderHeader` has no details line; name uses natural line height) |
| 9 | 2026-12-14 | Google logo stays in the map corner: `AppMap` puts only the top label-chip room into `GoogleMap.padding`; the side room widens the bounds-fit padding (`_fitPadding + _labelRoom.left`), so labelled markers no longer push the logo right | `core/widgets/maps/app_map.dart` (every map screen) | Same two-line change. Ref: customer `app_map.dart` | open |
