# Booking plan

Date: 2026-12-02 · Branch: `feature/2026-12-02-home` · Status: **Where to? screen done** (2026-12-02)

- "Where to?" form (`/booking`, `BookingRequestScreen`), opened from the Home drop-off field: full-bleed map placeholder, Pickup / Drop Off ↔ Hourly (`BookingType`), pickup, drop-off or Select Hours, date/time field, booster-seat / airport checkboxes, Continue. UI only.
- `BookingRequestCubit` (cache: off, form). No data/domain layer yet.
- Open: hours picker, date/time picker, place search, Continue step, real map.

## Places and maps (2026-12-02)
- Where to?: `AppMap` shows the pickup (current location by default) and drop-off pins with the driving route; no picking on this map.
- Choose Locations (`/booking/location`): pickup → drop-off fields with route dots, "Map" button, debounced Google place search, recent destinations; returns when every needed place is set.
- Choose on map (`/booking/location/map`): centre pin, address under it (Geocoding), Change → back to search, "Select Pickup / Drop".
- Services: `BaseLocationService`, `BaseMapsService` (Google). Open: recent destinations API, hours / date pickers, Continue step.

## Choose your Ride (2026-12-02)
- `/booking/vehicle` (`ChooseVehicleScreen`, `ChooseVehicleArgs`), opened by Continue on Where to?: route summary pill, vehicle cards (selected = black), Book Now.
- `ChooseVehicleCubit` (cache: off); `VehicleOption` entity. Empty until the fare API is wired.
- Open: fare / vehicle API (distance comes with it), car images, Book Now, full-form check before Continue.

## Booking confirmation (2026-12-02)
- `/booking/vehicle/confirmation` (`BookingConfirmationScreen`, `BookingConfirmationArgs`), opened by Book Now: black panel (title, `RouteStops` on dark, pickup time + status, car), then Back to Home and a red Cancel link (2026-12-11). Share Ride hidden.
- Cancel Ride → `/booking/vehicle/confirmation/cancel`: the shared trip-history `CancelTripScreen`, with the booking mapped to a `TripEntity` (`BookingConfirmationArgs.toTrip()`; distance passed from Choose your Ride).
- Open: booking API (trip id, duration, cancel call), car image, Share action, where back goes.

## Pickup date (2026-12-02)
- `/booking/date-time` (`PickupDateTimeScreen`, `PickupDateTimeArgs`), opened by the Where to? date field: "Book a Car" card, `AppCalendar`, time-slot chips (`AppConstants.pickupSlotInterval`, future only), Event line, Schedule → returns the `DateTime`; the field shows it. `FakePickupTime` removed.
- `PickupDateTimeCubit` (cache: off). Open: booking window limit (`lastDate`), slot availability from the API.

## Booking API integration (2026-12-03)
- Goal: wire the booking flow to `/api/booking` + `/api/vehicle/summary` (Postman "6. Bookings", "5. Vehicles" + the Cards & Bookings guide). Pickup/Drop-off and Hourly.
- Data/domain: `BookingRemoteDataSource` → `BookingRepository` → `BookingUseCase` (window, vehicles with prices, create, cancellation preview, cancel). Book Now takes the rider's default card (`CardUseCase`); no card → Payment screen.
- Where to?: Hours picker (`AppOptionSheet`; hours from the admin settings since 2026-12-18, see `hourly_settings_plan.md`), early-end warning for hourly, form validation (places, hours, date & time, airport terminal + flight number when airport pickup).
- Pickup date: earliest / latest day from `GET /api/booking/valid/time/range` (fallback 2 h / 60 days).
- Cancel Ride: shows the server's cancellation message, then `POST /api/booking/cancel`.
- Open: response samples (create, vehicle summary, window, cancel preview): parsing follows the docs until they arrive; distance on Choose your Ride; booking list / details; extend hours; update destination; coupons.

## Ride Summary + fare estimates (2026-12-03)
- Choose your Ride (offline-first, cached catalogue + silent refresh): fares from `POST /api/booking/calculate/estimated/amount`, one call per vehicle (vehicle summary has no fare); button "Continue" → `/booking/vehicle/summary`.
- Ride Summary (`RideSummaryScreen`, `RideSummaryArgs`, `RideSummaryCubit`): vehicle / time / route card, customer name + notes (Edit focuses), booster seat, card radio list + Add card, Continue → create booking → confirmation.
- Open: estimated time / distance: will come from the Google Maps APIs (Directions / Distance Matrix), not the backend; card network logos, what the customer name is for (sent as `meetAndGreetUserName` with Meet & Greet).
