# Authentication plan

Date: 2026-12-01 · Branch: `feature/2026-12-01-app-icons-splash-auth` · Status: **Done** (2026-12-01): built against placeholder endpoints

Design: `assets/design_reference/01_auth.png`.

## Goal
A customer can create an account, verify their email, sign in, reset a forgotten password and stay signed in across launches. The splash sends them to Home if they're signed in, otherwise to Welcome.

## Scope

**In**
| Screen | Route | Content (from the design) |
|---|---|---|
| Welcome | `/welcome` | Logo, "Your ride, planned ahead", Continue with email / Apple / Google, "Don't have an account? Sign up" |
| Login | `/login` | Email, password, "Forgot password?", Login, "or continue with" Apple · Google, Sign up link, Terms · Privacy |
| Sign up | `/sign-up` | Full name, email, phone, password (+ rule hint), terms checkbox, Create account |
| Verify code (common) | `/verify-otp` | 6-digit OTP, resend timer, Verify, change link (see Q4). Used after sign-up and after forgot password |
| Forgot password | `/forgot-password` | Phone number → Send verification code |
| Reset password | `/reset-password` | New + confirm password → Reset password |
| Splash routing | `/splash` | Session check → Home or Welcome |

- `AuthService` implementing `BaseAuthService`: the session (access + refresh token, user) in secure storage, `token`, `refreshToken()` (bare `Dio`, see rules), `clearSession()` (calls `storageService.clearUserData()`, then Welcome).
- Home is a placeholder route until the Home feature is built.

**Out (later plans)**
- Apple / Google sign-in **logic**: the buttons are shown, but each needs a package (`sign_in_with_apple`, `google_sign_in`) and native setup, which need your approval (rules → "no new packages"). Until then the buttons show "coming soon" (see Q3).
- Phone verification, profile, account deletion.

## API
Endpoints are **placeholders until you confirm them** (Q1). They go into `ApiEndpoints`, under an Auth group.

| Name | Method + path | Request | Response |
|---|---|---|---|
| `login` | `POST /api/auth/login` ✅ integrated 2026-12-02 | email, password, version (TODO: deviceToken) | `data` = user; token in the `Authorization` response header |
| `checkUserAvailability` | `POST /api/users/verify` ✅ integrated 2026-12-02 | email, mobile | "Continue for OTP."; 400 with `data` = reason if taken |
| `register` | `POST /api/users` ✅ integrated 2026-12-02 | userType `app`, firstName, email, mobile, password, otpToken (number), deviceToken (placeholder until FCM — TODO), version (TODO: referralCode) | `data` = user; token in the `Authorization` header (same as login) |
| `otpCreate` (resend + forgot password) | `POST /api/otp/create` ✅ integrated 2026-12-02 | mobile, type (`OtpPurpose.apiCode`: `UR` / `UU` / `FP`) | message |
| `otpVerify` (reset code) | `POST /api/otp/verify` ✅ integrated 2026-12-02 | mobile, otp (number, 4 digits), type | `data.token` = otpToken |
| `resetPassword` | `POST /api/auth/password/reset/mobile` ✅ integrated 2026-12-02 | mobile, newPassword, otpToken (number) | message |
| `refreshToken` | `POST /auth/refresh` | refreshToken | tokens |
| `logout` | `POST /api/auth/logout` ✅ integrated 2026-12-02 | (token in `Authorization`) | ignored; the session is cleared locally even if it fails |

## Structure
```
lib/features/auth/
├── inject_auth.dart                      # registers everything below + BaseAuthService
├── data/
│   ├── data_sources/remote/auth_remote_data_source.dart        (abstract + Impl)
│   ├── data_sources/local/auth_local_data_source.dart          (session ↔ secure storage)
│   ├── models/ session_model, user_model, request/*_request_model
│   ├── repositories/auth_repository_impl.dart
│   └── services/auth_service.dart        # implements BaseAuthService
├── domain/
│   ├── entities/ session_entity, user_entity, *_params
│   ├── repositories/auth_repository.dart
│   └── use_cases/auth_use_case.dart
└── presentation/
    ├── bloc/ login/, sign_up/, verify_otp/, forgot_password/, reset_password/   (each `// cache: off — credentials`)
    ├── screens/ welcome_, login_, sign_up_, verify_otp_, forgot_password_, reset_password_screen.dart
    └── widgets/ auth_logo.dart, social_sign_in_buttons.dart, legal_links.dart
lib/core/widget_keys/auth_widget_keys.dart   # AuthWidgetKeys (+ barrel, mapping)
```
- **One common `VerifyOtpScreen`** (agreed with the developer): both designs are identical, with the same title, OTP boxes, resend timer and Verify button. An `OtpPurpose` argument (`signUp` / `resetPassword`) only selects the API call and the next screen. No duplicated screen, bloc or keys.
- **Blocs** are plain `Bloc` with `// cache: off — credentials` (offline-first rule). State has `apiStatus`, `errorMessage` and the data.
- **Screens** use only existing components: `AppScaffold`, `AppAppBar`, `AppScreenHeader`, `EmailField`, `PasswordField(.confirm)`, `PhoneField`, `CustomFormField` (name), `OtpField`, `ResendCodeTimer`, `AppCheckbox`, `AppButton`, `AppTextLink`, `AppRichTextLink`, `AppDividerText`.
- **Focus nodes and controllers** are owned and disposed by each screen's `State`.

## Impact
- **Router:** auth routes, plus the splash redirect based on `BaseAuthService.isAuthenticated`, and a placeholder Home route.
- **DI:** `injectAuth()` registers `BaseAuthService`. The network layer then starts adding `Bearer` tokens and refreshing on 401.
- **Strings:** about 40 new ARB keys. **Widget keys:** about 40 new `auth_*` keys, plus the QA mapping.
- **Driver app:** none now. The auth structure is a follow-up there.

## KB updates
`components.md` (if a new shared component appears), `folder-structure.md` (the auth feature), `environments.md` (none), `decisions.md` (session storage, refresh flow, OTP screen reuse), and the `README.md` status table.

## Test plan
- **Unit:**
  - request/response models (JSON both ways);
  - repository (`Right`/`Left` mapping);
  - `AuthService` (persist, restore, clear, refresh via bare Dio);
  - every bloc (success, error, loading).
- **Widget**, per screen:
  - validation messages, button loading state, navigation on success;
  - keys wired (`AuthWidgetKeys`).
- **Splash routing:** signed in → Home, signed out → Welcome.
- **Architecture tests** (already in place): blocs marked `cache: off`, no hard-coded text, no raw values, disposables, keys and mapping.

## Decisions (answers)
1. **API:** no backend yet, so build against the placeholder endpoints above and swap them when the backend is ready.
2. **Token refresh:** yes. `refreshToken()` calls `POST /auth/refresh` with a bare `Dio`. `UnauthorizedInterceptor` retries on success and signs out on failure.
3. **Apple / Google:** no answer, so the default applies: buttons shown, tapping shows "coming soon". No packages until approved.
4. **Change link** under the code: an `OtpChannel` argument. Email shows "Change email" and phone shows "Change phone number"; both go back to edit the address.
5. **Terms / Privacy:** URLs from env (`TERMS_URL`, `PRIVACY_URL`). Opening them needs `url_launcher`, which is pending approval; until then the links go through one `openExternalUrl` hook.
