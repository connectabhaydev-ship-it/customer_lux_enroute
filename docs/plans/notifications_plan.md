# Push notifications plan

- **Goal:** FCM push for the rider: permission, `deviceToken` on login / sign-up, foreground display, taps open the right screen (cold start included), per-flavor Firebase config.
- **Files:** `core/services/notification_service/` (`FcmNotificationService`, `LocalNotificationService` + background handler, `PushNotificationModel`, `NotificationNavigator` + `notification_route.dart`), enums `NotificationChannelKind`, `NotificationNavigationReadiness`; `bootstrap.dart` (Firebase init); configs in `android/app/src/<flavor>/`, `ios/config/<flavor>/`.
- **Open:** iOS `GoogleService-Info.plist` + Push capability + APNs key; staging/production configs; backend notification `type` list and payload keys; an endpoint for refreshed tokens; Trip details by booking id.
