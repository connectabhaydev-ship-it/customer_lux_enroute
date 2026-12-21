# Components catalog

Every shared UI component in `lib/core/widgets/` (import `core/widgets/widgets.dart`). **Check this list before building UI**: reuse or extend, never duplicate (rules → "Reuse first"). Feature-specific widgets live in their feature.

| Component | Use for |
|---|---|
| `AppButton` (`.primary` / `.destructive` / `.secondary`) | All buttons: pill, one height `AppSizes.buttonHeight` (52 dp, no override; grows only for larger text), label 14/500 (`AppTextStyles.button`), 20 dp icon, loading, disabled |
| `AppCircleButton` (`.close` / `.back`) | Round icon buttons (44 dp, gradient + neumorphic shadow): dialog ✕, back; `semanticLabel` doubles as the tooltip; optional `badge` on the top-end corner (chat unread count) |
| `AppLoadingIndicator` (`.page`) | Every spinner: `small` / `medium` / `large` / `extraLarge` (overlay ring); optional `trackColor` |
| `MeasureSize` | Reading a child's laid-out size (`onChange`), e.g. to cap a `DraggableScrollableSheet` at its content height |
| `PressableContainer` | Making any custom item tappable (press effect; `pressedScale: PressableContainer.noScale` to turn the shrink off; `tooltip:` for icon-only items) |
| `CustomFormField` | Base text field (no built-in title); `maxLength:` shows a counter unless `showCounter: false`; `hint:` takes a widget instead of `hintText`; `suffix:` takes a widget (e.g. a "Change" link) — use `readOnly` (not `enabled: false`) so it stays tappable; `EmailField` / `PhoneField` pass `readOnly` / `suffix` through; `bordered: false` drops the borders and fill when a container draws them (chat composer); `borderRadius:` replaces the pill corners (Rate Driver feedback box: `AppRadius.inputMultiline`); no `maxLength` → capped at `AppConstants.fieldMaxLength` (200) with no counter, an explicit `maxLength` shows a counter; when focused in a scroll view it scrolls fully clear of the keyboard (`AppSpacing.keyboardGap`) |
| `AnimatedHintField` | Search-style field whose placeholder rotates (slide up + fade); cycles only while empty and unfocused; `readOnly` + `onTap` for a tap-to-open field (Home drop-off) |
| `FieldTitle` | Title above a field, with the gap below (fields never carry titles) |
| `FieldIcon` (`.leading` / `.trailing`) | Icon inside a field from an asset path: 20px, grey, 16 from the edge (`AppSpacing.inputHorizontal`), 8 to the text; `onTap` for a tappable icon; `tint: false` keeps a full-colour asset's own colours; `color:` overrides the grey tint (e.g. `colors.tertiary` for an accent action icon) |
| `FieldSuffixLink` | Text action at the end of a field ("Change"), black by default (`color:` to override); pass as `suffix` |
| `NameField`, `EmailField`, `PasswordField` (`.confirm`; `toggleKey:` per field when a screen has several), `PhoneField` (country prefix: screen owns `country` notifier, send `country.value.fullNumber(text)`) | Specialised fields |
| `UrlLauncherUtils.open` (`core/utils`) | Open Terms / Privacy / any external link |
| `CurrencyUtils.format` (`core/utils`) | Fares: `80, USD` → `$80` (decimals only when needed) |
| `AppSelectField` | Tap-to-choose field (date/time, hours, lists); `autovalidateMode: always` after a submit so the error clears on pick |
| `OtpField` | One-time code boxes |
| `OutsideTapUnfocus` | Closes the keyboard on a tap outside a field, not on a scroll; built into `CustomFormField` and `OtpField` |
| `ResendCodeTimer` | "Resend code in 00:30" countdown → "Resend code" link |
| `AppSegmentedControl<T>` | Equal-width options, one selected (Upcoming/Past, Pickup ↔ Hourly) |
| `AppChip` | Selectable small option (time slots); selected = yellow |
| `AppCheckbox` | Checkbox with optional label (`captionRelaxed` 12/400/18; no press-scale); `labelSpans` + `AppCheckbox.link` for tappable words |
| `AppTextLink`, `AppRichTextLink` | Text links ("Forgot password?"); text + link ("Don't have an account? Sign Up"); `trailing:` for an arrow ("View trip details ›") |
| `AppMap` + `AppMapMarker` (`core/widgets/maps`) | Every map (Google Maps): pickup/drop-off pins (yellow/black 16 × 16 dots, `AppSizes.mapStopMarker`), black route line, fits them in view; `padding:` for overlays; `onCameraIdle` for a centre-pin picker; `onFocus:` adds `MapFocusButton` (bottom-right, centres on the customer); every map shows the refit button `MapFocusButton.recenter` (camera-refit icon, above the focus button; `showRecenter: false` on Home's single-pin map and where the screen places its own above a sheet and calls `AppMapState.recenter()` through a `GlobalKey`). Refit calls `AppMapState.recenter()` to fit the whole route, all pins and the driver (`AppMap.fitPoints`); never `focusOn` one point from it; with no pins it returns to `initialTarget`. A marker's `rotation:` (degrees, flat; null keeps the last) and `motion:` (`snap` / `settle` / `follow`: glides over the gap between points at ~10 FPS (`AppMotion.mapMarkerFrame`); a jump over `TrackingConstants.snapMeters` or reduce-motion snaps). Moving markers never move the camera; it refits only when the fixed pins or the route's end change, or 20 s (`AppMotion.mapAutoRefitDelay`) after the user moved the map and let go (not on a pin picker, i.e. with `onCameraIdle`; off everywhere with `AppConstants.mapAutoRefit = false`). The route line is one stable polyline, rebuilt only when the route changes. Takes `GeoPoint`s, never package types |
| `RouteDot`, `RouteDashedLine` | Pickup (yellow) / drop-off (black) dot and the dashed yellow connector (used by `RouteStops` and the Choose Locations fields) |
| `RouteStops` | Pickup → drop-off timeline (yellow → black dots, dashed yellow connector), `onDark` for dark screens; `accentCaptions` + `divided` for trip cards; `RouteStop.trailing` puts a widget at a stop's centre end |
| `RouteCard` | Bordered card around `RouteStops` with PICKUP / DROP-OFF (pickup only when no drop-off); `onCard: true` = white inside another card, else light gray; optional `header` (above the stops) and `footer` (below, after a divider), `pickupTrailing` / `dropOffTrailing` (Ride Summary edit icons). Used by `TripRouteBox`, `TripInfoCard` (Trip Details, Ride Summary) and Choose Ride |
| `AppStatusLabel` + `AppTone` | Small dot + Caption Medium (12/500) status text: trip statuses via `TripStatusX.tone`: pending = `warning` (yellow), assigned = `neutral` (gray), completed = `success` (green), cancelled = `error` (red), `warning` (yellow) = needs attention; `style:` for a larger label (trip details) |
| `AppMoreMenu` + `AppMenuItem` | ⋮ button opening a small menu (`MenuAnchor`);  hovered/focused row is a black pill. Default key `common_moreMenu_moreButton` |
| `AppInfoBanner` | Tinted notice box with title + message ("Driver assignment pending") |
| `AppAvatar` | Circular profile photo, person-icon fallback, `onEdit` → edit badge (or custom `badge`) |
| `AppPersonHeader` (`core/widgets/avatar`) | A person on a ride: `AppAvatar` (`avatarLg`), name, optional `details` line (vehicle · plate), black rating pill with star (`AppTone.inverse`, hidden at 0), `actions` (call / chat `AppCircleButton`s) at the end. Driver on Active Ride and Trip Details (through `TripDriverHeader`) |
| `AvatarEditBadge` | The edit-photo button over `AppAvatar` (`profile_image_edit` icon, tooltip) |
| `AppTile` (pill = places, 14/500 title + 14/400 gray subtitle / card; `leadingSize:` for a bigger leading box; `minHeight:` → `listTileHeightLg` 72 on Home; `onLongPress:`; `titleBadge:` small badge after the title ("Default" card); `footer:` widget under the subtitle) | Places, menu rows, payment methods, help options |
| `AppSectionCard` | Light-gray rounded box with a hairline border that groups content (trip card, trip details boxes, Active Ride booking details); `color:` overrides the fill (white receipt card) |
| `AppDetailRow` (`label` grey start · `value` end, uses the space the label leaves, then wraps; `note` under label; `valueTone` → value as `AppToneBadge`) | Read-only "label · value" lines (Ride Summary trip details) |
| `AppIconBox` | White rounded box (border + card shadow) around an icon or logo: profile menu icons, card logos; `height:` for a wide box, `elevated: false` for no shadow (trip card car image), `circle: true` for a round box (Pickup date icon), `color:` for a filled box (Logout red) |
| `AppDialog` / `BaseDialogService.confirm` | Confirmation dialogs; `AppDialog.choose` for two options (returns `AppDialogResult?`; `ringedIcon:` for a single-circle badge); tones `destructive` (red), `neutral` (gray), `accent` (yellow badge, black button); `onConfirm:` runs the action with a spinner on the main button, then closes; `dismissible: false` makes it blocking (no ✕, back and outside tap ignored); `AppDialogFrame` is the same shell (✕, badge, title, message) around custom content such as a form, with `AppDialogBadge` for its icon; `illustration:` shows full-colour artwork as-is instead of a badge (signed-out dialog); the cancel link is yellow with the `accent` tone |
| `ImageSourceDialog.show` | Camera / gallery choice (used by `BaseFilePickerService.pickImage`) |
| `UpdateAvailableDialog.show` | "New Update Available": Update Now (`true`) / Update Later; `message:` (server text), `force:` (blocking: no ✕ / Update Later / back / outside tap), `onUpdate:`. Shown by `AppUpdateGate` |
| `AppLoadingOverlay` (`.show` → hide callback) / `AppLoadingOverlayListener<B, S>` | Blocking full-screen loader (blur + white card, app logo in a yellow ring, "Please wait"); back button and taps blocked. Use the listener to drive it from bloc state |
| `AppToast` (via `alertService.showSuccessMessage` / `showErrorMessage` / `showAlert`) | Toasts: white outlined card (max 360) with a rounded 4 dp tone bar on the start side (success green, error red, info yellow), bold title + gray message; swipe or ✕ to dismiss, hold to pause. Never build it directly |
| `AppCalendar` (`core/widgets/calendar`) | Inline month calendar from the design: ‹ month › header, Mon-first weekday names, other-month days gray, selected day black square; `firstDate` / `lastDate`; state held by the screen's bloc |
| `showDatePicker` | Dialog date picker, themed by `CustomDatePickerTheme`. No package. |
| `EntranceAnimation`, `AppAnimatedSwitcher` (`core/motion`) | Entrance and state-change animations |
| `AppDraggableSheet(openToContent: true)` | Map sheet that opens tall enough for its whole form (submit in view on small screens) |
| `SkeletonSwitcher` (`core/motion`) | Skeleton → content without a flash, when the skeleton is a separate widget (lists); otherwise `.skeletonize(loading: …)` |
| `TypewriterText` (`core/motion`) | Text typed in once, character by character, no layout jump (Home greeting) |
| `CountUpText` (`core/motion`) | Number counts up to its value, then animates between values (Choose Vehicle fares) |
| `VerticalTextCycler` (`core/motion`) | Texts that slide up one after another on a loop (rotating hints); pauses offstage, static with reduce motion |
| `AppToneBadge` | Small fully rounded tone-tinted label (light tone fill + border, `labelSmall` text in `tone.textColor`, dark on yellow; `filled: true` → solid tone fill, text in `tone.onColor`); `leading:` small glyph before the label (rating star): "Default" on the default payment card (filled), driver rating (inverse) |
| `AppDraggableSheet` (`core/widgets/bottom_sheets`) | Sheet over a map: large handle (`AppSheetHandle`, 134 × 4), snaps to `AppSizes.draggableSheetInitial`, opens only to its content, `onExtentChanged` to float buttons above it. The handle stays pinned while the content scrolls. Pass the content below the handle |
| `AppSheetHandle` (`core/widgets/bottom_sheets`) | The large handle of `AppDraggableSheet` only. Modal sheets use the theme's small handle (32 × 4) |
| `AppRadio` (`core/widgets/radio_buttons`) | Display-only radio circle (black dot when selected) for a selectable row's trailing; the row handles the tap |
| `PaymentCardTile` (`features/profile/presentation/widgets`) | One payment card row (scheme logo, title, number, `trailing:`): Payment, `PaymentCardPicker`, Trip Details |
| `PaymentCardPicker` (`features/profile/presentation/widgets`) | Saved cards with a radio to pay with (`tileKey` per screen, skeleton while `loading`): Ride Summary, Retry Tip |
| `NoSavedCards` (`features/profile/presentation/widgets`) | "No Saved Cards" empty state with Add your card (`inline:` for a section, `onRetry:` for a failed load): Payment, Ride Summary |
| `AppOptionSheet.show<T>` + `AppOption` (`core/widgets/bottom_sheets`) | Short list of options in a modal sheet (handle and title stay pinned, options scroll; selected bold); returns the value. Used by the hours picker |
| `CountryPickerSheet.show` (`core/widgets/bottom_sheets`) | Searchable country list from `CountryPhones` (`core/constants`); opened by `PhoneField` |
| `AppScaffold` | Screen shell: padding, optional scroll, pinned bottom action, bottom nav; `safeBottom: false` for dashboard tabs (content scrolls behind the floating ride card); always sets the status-bar style (`systemUiStyle`, default dark) so a previous screen's style never sticks |
| `AppBottomNavBar` | Bottom tabs (Home / Trip History / Profile), yellow active + indicator |
| `AppAppBar` | Screen app bar: back circle, title, actions (⋮, +, "Edit"); `centerTitle` for tab screens (48 dp, others 64) |
| `AppScreenHeader` | Screen title + gray subtitle ("Welcome back" / "Sign in to …"). The only place title/subtitle styles live: never restyle them per screen. `textAlign: center`, `gap`, `titleKey` / `subtitleKey` for success screens |
| `AppRatingBar` | Row of 5 stars (`star.svg` tinted); tappable with `onChanged` (Rate Driver) |
| `AppSoftCircle` | Soft yellow circle (accent at badge tint) behind an icon: chat empty state |
| `AppEmptyState` | Illustration + title + message + optional action ("No upcoming rides"); `imageSize` / `imageGap` |
| `SliverEmptyFill` | Puts an `AppEmptyState` in a `CustomScrollView`, centred in the space left |
| `AppDividerText` | "OR" / "or continue with" separators (with or without lines) |
| `UniversalImage`, `CommonDivider` | Images from any source; divider |
| `WordFitText` | Text that wraps between words but shrinks a word too wide for its space (vehicle names) instead of splitting it |
| `AppWebViewScreen` | In-app web page: `context.push(AppWebViewScreen.routeName, extra: WebPageArgs(title, url, isPdf))`. Backend static pages: `context.push(StaticPageScreen.routeName, extra: StaticPage.x)` (`features/static_pages`). Loader, error + retry, back steps through page history, non-web links open outside |
| `PageNotFoundScreen` | Shown by the router for an unknown location (`errorBuilder`): message + "Go Back", or "Back to Home" ("Back to Welcome" when signed out) when there is no previous screen. Never opened directly |
| `ImageViewerScreen` | Full-screen photo, pinch zoom, ✕: `context.push(ImageViewerScreen.routeName, extra: ImageViewerArgs(path: url))`; keeps `UniversalImage`'s disk cache |
