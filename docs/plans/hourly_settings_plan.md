# Hourly settings plan

Date: 2026-12-18 · Branch: `feature/2026-12-18-hourly-settings` · Status: Done (approved 2026-12-18)

## Goal
The hourly booking hour picker and the included-miles text come from the admin settings, so nothing about hours is hard-coded.

## Scope / API
- **New:** `GET /api/settings/hourly` (`ApiEndpoints.hourlySettings`, token optional, no `vehicleId`, because Book by the Hour is shown before a vehicle is chosen) → `HourlySettings { minBookingHours, maxBookingHours, hourGap, includedMilesPerHour }`.
  - The picker offers `min, min+gap … ≤ max`.
  - Remove `AppConstants.bookingHourOptions`.
  - Hours become `num`: `hourGap` can be 0.5, so the picker can offer 2.5.
- **Cache:** `HourlySettingsCubit` extends `HydratedCubit` and is provided on the Booking Request screen.
  - With no cache it fetches right away. With a cache it shows it at once and refreshes silently in the background on every 5th open (the open count is cached with the data).
  - With no cache and a failed fetch, tapping the hours field retries the fetch and shows an error toast. There is no fallback list.
- **Included miles:** each hours option (sheet and chosen value) reads "3 hours include 60 miles" (hours × per hour); plain "3 hours" when no miles are included.
- **`POST /api/vehicle/summary`:** parse `maxBookingHours`, `includedMilesPerHour` and `includedMiles` into `VehicleOption`. `offers()` also hides vehicles whose `maxBookingHours` is below the chosen hours.
- **Booking object:** parse `includedMiles` into `BookingFare` / `TripEntity` and show it on Trip Details for hourly rides (next to the booked hours).
- **400 "at most N hours":** the server message is already shown through the existing error toast, so nothing new is needed. The customer app has no extend-hours flow.
- **Out of scope:** the admin `GET/PUT /api/settings` endpoints, and the driver app's `includedMiles` display, which goes in `driver-fixes.md` as a follow-up.

## Structure
- `booking/domain/entities/hourly_settings.dart`, `data/models/hourly_settings_model.dart`
- The remote data source, repository and use case each get a `getHourlySettings()` method.
- `presentation/bloc/hourly_settings_cubit.dart` + state, registered in `inject_booking.dart` as a factory.
- `hoursOption` keys use the hour value (`…_hoursOption_2.5`).

## KB updates
- `decisions.md`: num hours, the call without `vehicleId`, the cache choice.
- Regenerate the Appium mapping.

## Decided
- Choose Vehicle shows each vehicle's `includedMiles` from the summary; Trip Details shows `includedMiles` on hourly rides.

## Test plan
- Unit tests: hour list built from min/gap/max (including a 0.5 gap), and the settings model's JSON round-trip.
- Cubit tests: the cached state restores, then a refresh replaces it.
- Widget keys test, then `flutter analyze` and `flutter test`.
