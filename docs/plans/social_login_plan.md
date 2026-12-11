# Social login (Google + Apple) — plan

- **Goal:** sign in with Google and Apple on Android and iOS through the native SDKs (`google_sign_in`, `sign_in_with_apple`), no Firebase, against `POST /api/auth/social/login`.
- **Flow:** provider sheet → `social/login` → token in header = signed in. `isNewUser: true` → `SocialPhoneScreen` (`/social-phone`) → `otp/create` (`UR`) → `VerifyOtpScreen` → `social/login` again with `mobile` + `otpToken`.
- **Files:** `core/services/social_auth_service/`, `core/enums/social_provider.dart`, auth `SocialLoginParams` / request model / `SocialSignInCubit` / `SocialPhoneCubit` / `SocialPhoneScreen`, `SocialSignInButtons`.
- **Open:** native console setup (see `docs/project/social-login-setup.md`), `referralCode`, server-side token verification.
