# Booking push updates plan

Date: 2026-12-03 · Branch: `feature/2026-12-03-trip-history-api-integration` · Status: Done

## Goal
Handle all 15 customer push types. When a booking push arrives, update only the screens showing that booking, using one single-booking call and no list refetch.

## API
- `GET /api/booking?bookingId=<id>` (Postman "Booking list / details") → `ApiEndpoints.bookings` plus a `bookingId` query. Returns `bookingList[0]`.
- The push spec says to re-fetch the booking before showing status, amount or driver, and not to trust the payload. So each booking push costs **1 call**, and only while a screen holding that booking is open.

## Structure
- `PushNotificationType`: all 15 values plus `other`. Getters `isBookingUpdate` (the 12 ride types) and `isReferral`. Model: parse `conversationId`, `senderId`, `freeWaitingMins`, `waitingTimeStartAt`, `extendedHours` and `amount` (number strings → typed).
- `BaseNotificationService.pushes`: a broadcast `Stream<PushNotificationModel>` fed by `onMessage` (foreground) and by taps (`onMessageOpenedApp` / initial message).
- `BookingUpdatesService` (`core/services`, GetIt lazy singleton, behind a `BaseBookingUpdatesService` contract):
  - listens to booking pushes and fetches the booking by id once;
  - coalesces a repeat push for the same id while that fetch is in flight;
  - **skips the fetch if nothing is listening**;
  - emits `Stream<BookingEntity>`.
- Listeners (each updates in place, never refetches a list):
  - `TripHistoryCubit`: replaces the trip by id and moves it Upcoming ↔ Past by status. A new upcoming booking that isn't on screen is inserted at the top.
  - New `TripDetailsCubit` (HydratedCubit, `id` = bookingId): seeded with the passed trip and updated from the stream. `TripDetailsScreen` reads it. A route by `bookingId` alone loads once.
  - `BookingConfirmationScreen`: a driver assignment or cancellation for its booking updates the status label.
- Tap routing (`notification_route.dart`):
  - ride types → Trip details (`bookingId`);
  - `rideCompletedPaymentSuccess` → Trip details (the receipt is hidden);
  - `rideCancelledToUser` → the cancelled-ride view;
  - payment retry, referrals and chat → `TODO(screen)` → Home (those screens don't exist).

## Decided (2026-12-03)
1. Untapped background pushes: no call on resume; the silent refresh after a cold launch covers them.
2. New `TripStatus` stages with wording: `driverEnRoute` "Driver on the way", `driverArrived` "Driver arrived", `onTrip` "On trip".
3. Ride tracking, payment retry, referrals and chat screens don't exist yet: ride pushes open Trip details, the rest Home (`TODO`s in `notification_route.dart`).

## KB updates
`folder-structure.md` (new service), `decisions.md` (single fetch, no list refetch, listener-gated fetch), and close the open items in `notifications_plan.md`.

## Test plan
- Unit tests:
  - enum parsing;
  - model number parsing;
  - `BookingUpdatesService`: one call for two pushes with the same id, and no call with no listener;
  - `TripHistoryCubit`: replace, move and insert.
- Routing table test for every type.
