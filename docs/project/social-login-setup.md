# Social login — developer setup

The code is in place; each provider stays off until its env keys are set (Apple on iOS needs none). Every button shows "Coming soon" while `AppConstants.socialLoginEnabled` is `false`. It is `true` now (2026-12-28): each button is live where its provider is configured. Steps to do by hand:

## Google (Google Cloud Console → APIs & Services → Credentials)
1. **OAuth consent screen:** app name, support email, logo; publish it.
2. **Web client** (type *Web application*) → its client ID is `GOOGLE_SERVER_CLIENT_ID` (Android needs it, even with no backend use).
3. **Android clients** (type *Android*), one per package: `com.luxenroute.customer.dev` and `com.luxenroute.customer` (staging and production for now; `com.cluxapp.app` for the Play Store release), with the SHA-1 of the signing key (`cd android && ./gradlew signingReport`). Add the Play App Signing SHA-1 too for production. No JSON file needed.
4. **iOS clients** (type *iOS*), one per bundle ID (`com.luxenroute.customer.dev`; staging and production `com.cluxapp.ios`) → `GOOGLE_IOS_CLIENT_ID` and its *iOS URL scheme* (`com.googleusercontent.apps.…`) → `GOOGLE_IOS_REVERSED_CLIENT_ID`.
5. Fill those keys in each `env/.env.<flavor>`.
6. **iOS callback:** add the URL scheme back to `ios/Runner/Info.plist` (removed while the key is empty):
   ```xml
   <key>CFBundleURLTypes</key>
   <array>
     <dict>
       <key>CFBundleTypeRole</key>
       <string>Editor</string>
       <key>CFBundleURLSchemes</key>
       <array>
         <string>$(GOOGLE_IOS_REVERSED_CLIENT_ID)</string>
       </array>
     </dict>
   </array>
   ```

## Apple (developer.apple.com → Certificates, IDs & Profiles)
1. **App IDs:** turn on *Sign In with Apple* for `com.luxenroute.customer.dev` and `com.cluxapp.ios` (staging and production, live), then refresh the provisioning profiles. (`ios/Runner/Runner.entitlements` already holds the capability.)
2. **Android only — web flow:**
   - create a **Services ID** (ours: `com.cluxapp.app`), enable Sign In with Apple, set the domain and the **Return URL** → `APPLE_SERVICE_ID`, `APPLE_REDIRECT_URI`;
   - **backend:** the Return URL must be a server endpoint that receives Apple's `POST` and redirects to
     `intent://callback?<the posted params>#Intent;package=<android package>;scheme=signinwithapple;end`
     (see the `sign_in_with_apple` README, "Server"). Ask the backend team for it.
3. App Store review: Sign in with Apple must be offered on iOS whenever Google is (already the case).

## Backend asks
- Done (dev server, 2026-12-28): `social/login` takes `idToken` (Google ID token / Apple identity token) on both calls and checks signature, `aud`, `iss`, expiry. Optional for now, required before the production release; then drop `googleId` / `appleId` / `email`.
- Apple Android callbacks (Services ID `com.cluxapp.app`, already registered): dev app `…codknox.com/api/v1/auth/apple/callback/dev`, staging `…codknox.com/api/v1/auth/apple/callback`, production `https://api.luxenroute.com/api/v1/auth/apple/callback` → `APPLE_REDIRECT_URI`.
- Response example for `social/login` (the app reads `isNewUser` from the body or `data`).

## Check
`tool/run.sh dev` on a real device (Google needs Play services on Android; Apple sign-in on iOS needs a signed-in Apple ID).
