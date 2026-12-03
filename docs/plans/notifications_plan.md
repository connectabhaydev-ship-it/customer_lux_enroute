# Push notifications plan

- **Goal:** FCM push for the rider: permission, `deviceToken` on login / sign-up, foreground display, taps open the right screen (cold start included), per-flavor Firebase config.
- **Files:** `core/services/notification_service/` (`FcmNotificationService`, `LocalNotificationService` + background handler, `PushNotificationModel`, `NotificationNavigator` + `notification_route.dart`), enums `NotificationChannelKind`, `NotificationNavigationReadiness`; `bootstrap.dart` (Firebase init); configs in `android/app/src/<flavor>/`, `ios/config/<flavor>/`.
- **Open:** iOS `GoogleService-Info.plist` + Push capability + APNs key; staging/production configs; an endpoint for refreshed tokens. Push types, routing and live booking updates: `booking_push_updates_plan.md`.
