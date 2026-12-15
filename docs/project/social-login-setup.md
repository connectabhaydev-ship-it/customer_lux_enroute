# Social login — developer setup

The code is in place; each provider stays off until its env keys are set (Apple on iOS needs none). Every button shows "Coming soon" while `AppConstants.socialLoginEnabled` is `false` (now). At launch set it to `true`: each button then goes live where its provider is configured. Steps to do by hand:

## Google (Google Cloud Console → APIs & Services → Credentials)
1. **OAuth consent screen:** app name, support email, logo; publish it.
2. **Web client** (type *Web application*) → its client ID is `GOOGLE_SERVER_CLIENT_ID` (Android needs it, even with no backend use).
3. **Android clients** (type *Android*), one per package: `com.luxenroute.customer.dev` and `com.luxenroute.customer` (staging and production), with the SHA-1 of the signing key (`cd android && ./gradlew signingReport`). Add the Play App Signing SHA-1 too for production. No JSON file needed.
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
   - create a **Services ID** (e.g. `com.luxenroute.customer.signin`), enable Sign In with Apple, set the domain and the **Return URL** → `APPLE_SERVICE_ID`, `APPLE_REDIRECT_URI`;
   - **backend:** the Return URL must be a server endpoint that receives Apple's `POST` and redirects to
     `intent://callback?<the posted params>#Intent;package=<android package>;scheme=signinwithapple;end`
     (see the `sign_in_with_apple` README, "Server"). Ask the backend team for it.
3. App Store review: Sign in with Apple must be offered on iOS whenever Google is (already the case).

## Backend asks
- The API trusts the `googleId` / `appleId` the app sends. Ask the backend to also accept and verify the provider ID token (Google `idToken`, Apple `identityToken`); the SDKs already return them.
- Response example for `social/login` (the app reads `isNewUser` from the body or `data`).

## Check
`tool/run.sh dev` on a real device (Google needs Play services on Android; Apple sign-in on iOS needs a signed-in Apple ID).
