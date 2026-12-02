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
- `ChooseVehicleCubit` (cache: off); `VehicleOption` entity; debug builds show `FakeVehicleOptions` until the fare API exists.
- Open: fare / vehicle API (distance comes with it), car images, Book Now, full-form check before Continue.

## Booking confirmation (2026-12-02)
- `/booking/vehicle/confirmation` (`BookingConfirmationScreen`, `BookingConfirmationArgs`), opened by Book Now: black panel (title, `RouteStops` on dark, pickup time + "Driver pending", car), Share Ride, Cancel Ride.
- Cancel Ride → `/booking/vehicle/confirmation/cancel`: the shared trip-history `CancelTripScreen`, with the booking mapped to a `TripEntity` (`BookingConfirmationArgs.toTrip()`; distance passed from Choose your Ride).
- Open: booking API (trip id, duration, cancel call), car image, Share action, where back goes.

## Pickup date (2026-12-02)
- `/booking/date-time` (`PickupDateTimeScreen`, `PickupDateTimeArgs`), opened by the Where to? date field: "Book a Car" card, `AppCalendar`, time-slot chips (`AppConstants.pickupSlotInterval`, future only), Event line, Schedule → returns the `DateTime`; the field shows it. `FakePickupTime` removed.
- `PickupDateTimeCubit` (cache: off). Open: booking window limit (`lastDate`), slot availability from the API.
