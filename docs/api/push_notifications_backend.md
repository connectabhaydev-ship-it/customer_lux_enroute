# Push notifications — what the customer app needs from the backend

Last updated: 2026-12-03

## 1. Device token
- The app sends the FCM registration token as `deviceToken` on **login** and **sign-up** (already in place).
- **Needed:** an endpoint to update the token when FCM rotates it, e.g. `PUT /api/users/device-token { deviceToken }`.
- **Needed:** stop pushing to a device after logout (clear its token on logout, or accept a logout call that does).
- Store one token per device (a user can be signed in on more than one), and drop tokens that FCM reports as `UNREGISTERED`.

## 2. Message shape (FCM HTTP v1)
Send a `notification` block **and** a `data` block. Every `data` value must be a **string**.

| `data` key | Required | Notes |
|---|---|---|
| `notificationId` | yes | Same id as in the notification list API. The app uses it to skip duplicates. |
| `type` | yes | One of the agreed types (section 4). |
| `bookingId` | ride pushes | When set, the push goes on the ride channel, and tapping it opens the ride. |
| `title` | yes | Same as `notification.title`. |
| `message` | yes | Same as `notification.body`. |

## 3. Channel, priority and sound
Android channels are created by the app. The push must name the right one:

| Kind | `android.notification.channel_id` | Behaviour |
|---|---|---|
| Ride updates (has `bookingId`) | `bookings_v2` | Pop-up banner with sound. Send `android.priority: "HIGH"`. |
| Everything else | `general_v2` | Goes quietly to the tray (no pop-up). |

If `channel_id` is missing, the push lands in `general_v2` (quiet).

iOS (`apns`):
- headers `apns-priority: "10"` and `apns-push-type: "alert"`;
- `aps.sound: "default"` for ride updates (leave it out for quiet ones);
- `aps.badge`: the user's **unread count** after this notification (see section 5);
- `aps.thread-id`: the same value as the Android channel (`bookings_v2` / `general_v2`), so iOS groups them.

## 4. Notification types
Agreed customer types (backend `services/fcmModule.js`, 2026-12-03), all handled by the app (`PushNotificationType`):
`newDriverAssignedYourRide`, `driverAccepted`, `driverCancelled`, `driverDeparted`, `driverArrived`, `waitingStart`, `rideStarted`, `rideHoursExtended`, `rideDestUpdated`, `rideCompletedPaymentSuccess`, `rideCompletedPaymentFailed`, `rideCancelledToUser`, `referralUsed`, `referralRedeemed`, `newMessage`.

Still needed: one example push per type (only `driverArrived` has one), and `notificationId` on every push (section 2). `rideHoursExtended`, `rideDestUpdated` and `referralRedeemed` send no `ticketId`; `referralRedeemed` sends no `bookingId`.

## 5. Notification list and badge (customer access)
These endpoints exist in Postman but are marked **admin** only. The customer app needs them for the customer's own notifications:
- `GET /api/notification` (paged list: `totalCount`, `unreadCount`, `notificationArray[]`);
- `GET /api/notification/unread-count` (`{ unreadCount }`). The app shows it on the app icon and the bell, and refreshes it whenever the app opens;
- `POST /api/notification/mark-all-read`;
- **new:** mark one notification read, e.g. `POST /api/notification/{notificationId}/read`.

## 6. Example (ride update)
```json
{
  "message": {
    "token": "<deviceToken>",
    "notification": { "title": "Driver arrived", "body": "Your chauffeur is waiting at the pickup point." },
    "data": {
      "notificationId": "6751f0c2a1b2c3d4e5f60718",
      "type": "driver_arrived",
      "bookingId": "6751ef00a1b2c3d4e5f60001",
      "title": "Driver arrived",
      "message": "Your chauffeur is waiting at the pickup point."
    },
    "android": {
      "priority": "HIGH",
      "notification": { "channel_id": "bookings_v2", "sound": "default" }
    },
    "apns": {
      "headers": { "apns-priority": "10", "apns-push-type": "alert" },
      "payload": { "aps": { "sound": "default", "badge": 3, "thread-id": "bookings_v2" } }
    }
  }
}
```
For a general push: no `bookingId`, `channel_id: "general_v2"`, normal priority, and no `sound`.
