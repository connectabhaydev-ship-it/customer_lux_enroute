# Trip History plan

Date: 2026-12-02 · Branch: `feature/2026-12-01-profile` · Status: **UI done; list API integrated** (2026-12-03)

- `/trip-history` tab: centred title, Upcoming / Past `AppSegmentedControl`, `TripCard` list per tab, `AppEmptyState` when a list is empty.
- `TripHistoryCubit` (HydratedCubit) holds the upcoming and past lists, starting empty. `TripModel` maps JSON for the cache and later the API.
- Open: trips API (data source, repository, use case, `load()`), trip details screen, a blue colour for "Driver assigned", a vehicle placeholder image and copy for the Past empty state.

## Trip details (approved 2026-12-02)

- Screens, built one at a time: 1) details, driver assigned · 2) details, driver pending (adds `AppInfoBanner` warning) · 3) details, completed (⋮ menu, amount paid, "Book this route again") · 4) receipt · 5) cancel ride · 6) cancelled ride.
- Routes nested under `/trip-history` on the root navigator (`TripHistoryRoutes`, same pattern as `ProfileRoutes`); the `TripEntity` is passed as `extra` until a trips API exists.
- Reuse: `AppAppBar`, `RouteStops`, `AppStatusLabel`, `AppIconBox`, `AppInfoBanner`, `AppButton`, `CurrencyUtils`, `DateTimeUtils`. Extract the vehicle row and route box from `TripCard` into shared widgets so the card and the details screens use one copy.
- One `TripDetailsScreen` driven by `TripStatus` (`isUpcoming` → Cancel Ride). ⋮ menu: "Get help" on upcoming trips; "View Receipt" added for completed.
- Done: screen 1 (driver assigned), screen 2 (driver pending: `AppInfoBanner` notice), screen 3 (completed: amount paid, View Receipt, Book this route again; `TripEntity.amountPaid` added), screen 4 (receipt at `/trip-history/details/receipt`; ride fare = total = `amountPaid` until the API gives a breakdown), screen 5 (Cancel Ride at `/trip-history/details/cancel`; `TripRideSummary` shared by details / cancel / cancelled), screen 6 (Cancelled Ride: the same `CancelTripScreen` for a cancelled trip, also at `/trip-history/cancelled` so back returns to the list; opened after "Yes, Cancel" and from the cancel push; a cancelled trip's card opens Trip Details (payment / refund) since 2026-12-04, and the cancelled view links to it with "View trip details" and shows the fee actually charged; "Back to past rides" → `/trip-history?tab=past`).
- Cancel flow: details "Cancel Ride" → Cancel Ride screen → "Confirm Cancellation" opens `confirmCancelRide` (`AppDialog`) → "Yes, Cancel" → Cancelled Ride screen.
- Ride Support (2026-12-02): ⋮ "Get help with this ride" → `/trip-history/details/support`; one `AppTile` (card) per `RideSupportTopic`, "Back to trip details" pops.
- Open: map is a placeholder (`TODO(map)`, no maps package yet); the support topic tiles are no-ops (`TODO(support)`) until a support request screen/API exists.

## Booking list API (2026-12-03)

- `GET /api/booking` via `BookingUseCase.getBookings` (time, offset, limit): Upcoming = `presentAndFuture`, Past = `past`, first page (`AppConstants.defaultPageSize`) each, loaded in parallel; further pages on scroll. Each booking → `TripModel.fromBooking`.
- `TripHistoryCubit` refreshes silently over the cache on first open of the tab; skeleton cards only while nothing is stored; failure → error toast, trips kept.
- Open: pull to refresh, updating the lists after a cancel without a refetch, details screens from `bookingId`, the `driverDetails` / rating shapes (empty in the samples).

