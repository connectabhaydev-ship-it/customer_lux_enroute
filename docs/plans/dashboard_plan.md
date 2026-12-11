# Dashboard plan

Date: 2026-12-01 · Branch: `feature/2026-12-01-dashboard-bottom-nav` · Status: **Done** (2026-12-01)

- Shell with `AppBottomNavBar`: Home `/home`, Trip History `/trip-history`, Profile `/profile`, via `StatefulShellRoute.indexedStack` (tabs stay alive).
- Home and Trip History are empty screens; Profile holds Logout (moved from Home).
- Real tab content comes in later feature plans.

## Floating ride card (2026-12-11)

- `OnTripCards` floats over every tab while an upcoming trip is under way (`TripStatus.isUnderway`: driver on the way, arrived, on trip); a tap opens Active Ride; several rides form a looping, auto-sliding carousel.
- The card shows the booking type: "Pickup / Drop Off" with both addresses, or "Hourly · N hours" with the pickup only.
- Open: final card design (placeholder look now).
