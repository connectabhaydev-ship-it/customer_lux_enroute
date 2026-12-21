# Driver app: changes needed

Fixes made in `customer_lux_enroute` that the driver app (`driver_lux_enroute`) still needs. The customer project never edits the driver code; this list is handed to the driver team, who apply it there.

Each item: **what** is wrong, **where** (driver file / feature), the **fix** (with the customer file that already does it). Status is `open` until the driver team confirms it is done; then mark it `done YYYY-MM-DD`.

Cleared 2026-12-16; earlier rows (#1–#29) are in git history. Number new rows from #30.

## Open

| # | Found | What | Where (driver) | Fix / customer reference | Status |
|---|---|---|---|---|---|
| 30 | 2026-12-16 | The phone's font size and bold text settings change the app's text, so layouts can break | `lib/app/app.dart` (all screens, dialogs, sheets, toasts), `AppFonts` | Lock the text scale at 1 and ignore bold text: add `minTextScale` / `maxTextScale` (both 1) to `AppFonts` and wrap the whole `App` in `TextSettingsLock` (above the toast wrapper). Reference: `lib/app/text_settings_lock.dart`, `test/app/text_settings_lock_test.dart` | open |
| 31 | 2026-12-16 | Scrolling a form with the keyboard open closes it and the screen jumps | `CustomFormField`, `OtpField`, `AppScaffold`, form sheets (every form screen) | Add `OutsideTapUnfocus` and use it in both fields; remove `keyboardDismissBehavior: onDrag` from form scroll views (keep it on search result lists). Reference: `lib/core/widgets/text_fields/outside_tap_unfocus.dart`, `test/core/widgets/outside_tap_unfocus_test.dart` | open |
| 32 | 2026-12-16 | When the keyboard closes, a form stalls, then snaps down 64 px | `AppScaffold` (scrollable screens without a `bottomAction`), `AppSizes` | Replace the on/off keyboard padding with `_keyboardGap`, which follows the keyboard's height; add `AppSizes.keyboardGapFullAt`. Reference: `lib/core/widgets/app_scaffold.dart`, last test in `test/core/widgets/keyboard_gap_test.dart` | open |
| 33 | 2026-12-21 | `AppEmptyState` can't sit inline in a padded section (fixed screen padding and action gap) | `lib/core/widgets/app_empty_state.dart` (every empty state) | Add optional `padding` (default `AppSpacing.screen`) and `actionGap` (default `AppSpacing.xxxl`); no look change for existing uses. Reference: `lib/core/widgets/app_empty_state.dart` | open |

## Done

| # | Found | What | Where (driver) | Fix / customer reference | Status |
|---|---|---|---|---|---|
| 35 | 2026-12-21 | `AppCircleButton` can't show a badge (chat button's unread count) | `lib/core/widgets/buttons/app_circle_button.dart`; Active Ride's chat button (customer header) | Add optional `badge` (default constructor only), laid over the top-end corner inside the tap area; no look change without it. Add `ChatUnreadBadge(compact: true)` and `AppSizes.countBadge` (16). Then mirror the chat unread badge (`PeerChatButton`): `PeerUnreadCubit` + `getPeerUnreadCount` with the customer's id (`GET /api/v1/chat/unreadCount?peerId=`). Reference: `lib/core/widgets/buttons/app_circle_button.dart`, `lib/features/chat/presentation/bloc/peer_unread/`, `lib/features/chat/presentation/widgets/peer_chat_button.dart` | done 2026-12-21 |
| 34 | 2026-12-21 | `AppCheckbox` label can't hold tappable links | `lib/core/widgets/checkboxes/app_checkbox.dart` (any "I agree" checkbox) | Add optional `labelSpans` and `AppCheckbox.link(...)` (underlined, own tap); plain `label` unchanged. Reference: `lib/core/widgets/checkboxes/app_checkbox.dart`, sign-up terms row | done 2026-12-21 |
