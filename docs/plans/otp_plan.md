# OTP plan (common verification)

Date: 2026-12-02 · Branch: `feature/2026-12-02-auth-api-integration` · Status: Draft

Step 1 of the auth API integration. Login, sign-up, forgot password and the other steps come next, each in its own step.

## Goal
One OTP flow (send code → verify → `otpToken`) that every feature reuses: sign-up, forgot password, profile update, and the first social login.

## API (`docs/api/lux_livery.postman_collection.json` → 2. OTP)
| `ApiEndpoints` | Method + path | Request | Response |
|---|---|---|---|
| `otpCreate` | `POST /api/otp/create` | `mobile` or `email`, `type` | message |
| `otpVerify` | `POST /api/otp/verify` | `mobile` or `email`, `type`, `otp` (4 digits, 1000–9999) | `otpToken` |

`type` codes for the customer app: `UR` sign-up · `FP` forgot password · `UU` update user. The driver app uses `DR` / `DFP` / `DU`.

Backend rules (documented collection, 2026-12-02):
- `create` fails for `UR`/`UU` if the mobile is already registered, and for `FP` if it isn't.
- Codes expire after 15 minutes. Three wrong attempts invalidate the code. Calling `create` again replaces the code.
- `otp` is sent as a **number**. The token is single-use.
- `create` returns `500` "invalid mobile number" when the SMS provider rejects the number. The network layer currently turns every 5xx into a generic server error, so decide whether this case shows the backend's message.

## Structure
- New shared feature `lib/features/otp/` (data / domain / presentation + `inject_otp.dart`). It is shared because auth and profile both need it.
- Move `VerifyOtpScreen` and its bloc from `auth` to `otp`. The bloc only sends, resends and verifies the code, and then returns the `otpToken`. It no longer knows about sign-up or reset password.
- The screen returns the token to its caller (`context.pop(otpToken)`). The caller then makes its own API call (register, reset password…) in its own step.
- Add an `apiCode` (`UR`/`FP`/`UU`) and an `updateUser` value to `OtpPurpose`. Remove the old placeholder endpoints `verifyEmail`, `resendOtp` and `verifyResetOtp`, along with their auth model, use-case and repository methods.
- The mock data source stays as a flag-switched fallback, like auth.
- Keep the existing widget keys (`auth_verifyOtp_*`). Renaming them to `otp_*` needs your approval.

## Open questions
1. ~~Response shape~~: resolved. Both responses are wrapped in `{statusCode, message, data}`. `create` returns a message string in `data`. `verify` returns `data: {token: <int>, type: "UR"}`, and `data.token` is the `otpToken` that the next API call sends.
2. ~~OTP length~~: resolved. `AppConstants.otpLength` becomes **4** to match the API.
3. ~~Channel~~: resolved. Codes are sent by **mobile** (`mobile` field). The verify screen uses `OtpChannel.phone`.
4. ~~Base URL~~: resolved. `API_BASE_URL` is the host only, so every path starts with `/api/...`.

## Test plan
- Unit: request JSON (`mobile`/`type`/`otp`) and `otpToken` parsing, plus the bloc for send, verify, resend and error.
- Widget: the keys on the verify screen are still wired.
- `flutter analyze` and `flutter test`.
