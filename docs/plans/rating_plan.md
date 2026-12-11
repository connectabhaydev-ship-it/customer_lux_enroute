# Rating plan

Date: 2026-12-10 · Branch: `feature/2026-12-10-chat` · Status: Done (approved 2026-12-10)

## Goal
After a completed ride the rider rates the driver (0–5 stars), picks feedback questions, tips and leaves remarks, or skips.

## Scope / API
- `POST /api/rating/user` (`ApiEndpoints.rateDriver`): `bookingId`, `rating`, `remarks`, `customQuestions`, `tipForDriver`, or `isRatingSkippedByUser: true`.
- `POST /api/rating/user/tip` (`ApiEndpoints.retryTip`): retries a failed tip from Trip Details (`RetryTipCubit`).
- `GET /api/rating/questions` (`ApiEndpoints.ratingQuestions`): optional chips (not in the design; the API offers them), `data.questionList[]` sorted by `sortOrder`.
- Entry: "Rate your driver" on Active Ride and Trip Details once the trip is completed and not yet rated/skipped. Out: the profile `ratingPendingBookingId` prompt (TODO).

## Structure
`lib/features/rating/` (data / domain / presentation, `inject_rating.dart`); route `/trip-history/rate`. Shared: `AppRatingBar` (ported from the driver app), `TipOption` enum.
