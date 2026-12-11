# MQTT: chat, driver location and ride status (backend guide)

Kept for context. Source: the backend team's guide, read from `Libs/mqtt.js`, `routes/chats.js`, `models/chat.js`, `services/dispatch.js` (branch `feature/auto-driver-dispatch`, 2026-12-04) and `feature/flutter-app-backend` (2026-12-08). Ids and times are sample values. The app's implementation is in `lib/core/services/realtime_service/` (transport) and `features/booking/…/ride_tracking_*` (customer ride tracking).

MQTT carries: chat between customer and driver; the driver's live location (driver publishes, customer follows); ride status for the customer (server publishes on a booking topic). Ride offers to drivers are FCM pushes. Chat history and the inbox are REST (`/api/chat`).

## What each app does
- Connect once after login and keep the connection alive.
- Chat: build the conversation topic from both ids (sorted), subscribe while the chat is open, publish full chat events, handle incoming events incl. the echo of your own message. History / inbox from `/api/chat`; handle the `newMessage` push.
- Driver app only: publish the location while on duty, at least every 15 min, or no ride offers.
- Customer app only: subscribe to the ride's booking topic and the assigned driver's location topic. Pure MQTT, no polling.

## Connect
| Setting | Value |
|---|---|
| Protocol | MQTT 3.1.1 over plain TCP (`mqtt://`) |
| Host | Backend config `mqttDomain`, per environment (env `MQTT_HOST`; never hard-coded) |
| Port | 1883 (`mqttPort`) |
| Username / password | `mqttUsername` / `mqttPassword`, shared by all clients (from the backend team) |
| Client id | Unique per device, e.g. `lux-{myId}-{timestamp}`; two clients with one id knock each other off |
| Keep-alive | 30 s, auto-reconnect; after a reconnect subscribe again to every open topic |
| QoS | 1 for chat publishes and subscriptions (the server subscribes at QoS 0) |
| `{env}` | The server's `environment` (`dev` by default): every topic starts `lux/{env}/` |

## Topics
`conversationId = [myId, otherId].sort().join(".")` (plain string sort), `topic = "lux/{env}/connection/chat/{conversationId}"`.

| Topic | Publishes | Subscribes | Status |
|---|---|---|---|
| `lux/{env}/connection/chat/{conversationId}` | Both apps | Both apps (chat open) and the server | Works |
| `lux/{env}/driverLocation/{driverId}` | Driver app, on duty | Server; the customer app of that driver's live ride (exact topic). Retained | Works |
| `lux/{env}/booking/{bookingId}` | Server, on every ride change | The customer's app (exact topic). Retained while the ride is open | New, not deployed |
| `lux/{env}/status/chat` | Apps, foreground / background | Server | Works |
| `lux/error` | Server, when it rejects an event (carries `messageId`) | Optional, debug | Debug only |

Never subscribe with wildcards (`chat/+`, `driverLocation/+`, `booking/+`): with shared credentials they receive every user's data.

## Chat events (UTF-8 JSON with `eventType`)
**chat**
```json
{ "eventType": "chat", "senderId": "65a1…f0", "receiverId": "6612…9c", "message": "I'm at the lobby entrance",
  "type": "text", "userType": "user", "messageId": "c0b6a0de-…", "sentAt": 1796385600, "additionalData": [] }
```
| Field | Required | Notes |
|---|---|---|
| `senderId` | Yes | Own user / driver id; unknown → rejected on `lux/error` (the other app still sees it live, never saved) |
| `receiverId` | Yes | The other person's id; same rule |
| `sentAt` | Yes | Epoch seconds; missing → rejected. History sorts on it |
| `type` | Yes | `text`, `image`, `audio`, `video`, `document`, `venue`, `post`, `event`, `missedCall`; else rejected |
| `userType` | Recommended | Sender role `user` / `driver` (server stores the account's role) |
| `messageId` | Yes | Device UUID; de-duplicate and match the echo |
| `message` | For text | Text, or a media caption |
| `additionalData` | No | Array stored as given (media URLs, metadata) |
| `productId` | No | Legacy, ignored |

**read / isSeen** (mark read): `{ "eventType": "read", "senderId": "{me, the reader}", "receiverId": "{other}" }`, `{ "eventType": "isSeen", "conversationId": "{a.b}", "receiverId": "{me, the reader}" }`. Both mark every message the reader received in that conversation read + delivered. Send `read` when a message arrives with the chat open.

**isOnline / isOffline** (presence, on the chat topic while it's open): `{ "eventType": "isOnline", "senderId": "{me}", "receiverId": "{other}" }`; `isOffline` when the chat closes. Server stores `isOnline`, `lastSeen`.

**status** (`lux/{env}/status/chat`): `{ "userId": "{me}", "isOnline": true }` on foreground, `false` on background. On `true` the server marks waiting messages delivered and publishes to each conversation: `{ "eventType": "delivered", "conversationId": "{a.b}", "receiverId": "{who came online}", "messageId": "{latest delivered}", "deliveredAt": 1796385660 }`.

## Receiving chat
- The broker echoes your own publish: show "sending", then "sent" on the echo with the same `messageId`.
- Live frames carry only the sender's fields (no `conversationId`, `uniqueId`, `_id`); history has the saved ones.
- Switch on `eventType`: `chat` append if new; `delivered` double-tick up to `messageId`; `read` / `isSeen` mark read; `isOnline` / `isOffline` from the other person → online dot; anything else ignored.
- Subscribe on chat open, unsubscribe on close. Re-fetch history after a reconnect (offline frames are not replayed).

## History over REST (header `Authorization: {token}`, no Bearer)
| Call | What it does |
|---|---|
| `GET /api/chat/individual?driverId={id}` (customer) / `?userId={id}` (driver) | Messages with one person; marks received ones read. `offset`, `limit` (100): offset 0 = newest page, oldest first. Returns `chatList`, `currentUser`, `totalCount`; each message has `isOwnMessage` |
| `GET /api/chat/summary` | Inbox: per conversation the last message, `unReadCount`, `chatUserDetails` (`firstName`, `image`, `isOnline`, `lastSeen`, `userId`). Optional `text` name search; `offset`, `limit` (200) |
| `GET /api/chat/unreadCount` | `data.unreadChats` (badge) |
| `DELETE /api/chat/{conversationId}` | Hides it for the caller only |

## Push
After saving a chat event the server sends FCM to the receiver (unless `receiveFcms` is off): title "New Message Received", `data: { type: "newMessage", title, body, click_action: "FLUTTER_NOTIFICATION_CLICK", senderId, senderName, conversationId, messageId }`. Tap → open the chat with `senderId`. Pushes go out even while the chat is open: drop them in the foreground when `conversationId` matches.

## Images
Upload with `POST /api/s3upload/image-upload-sync` (multipart `image`, response `data.url`), then publish `type: "image"`, caption in `message`, `additionalData: [{ "url": "…", "width": 1080, "height": 1440 }]` (shape agreed by both apps).

## Driver location
Publish to `lux/{env}/driverLocation/{driverId}`, QoS 0, retain:
```json
{ "driverId": "6612…9c", "currentLocation": { "lat": 30.7046, "lng": 76.7179 }, "heading": 87.5, "speed": 12.4, "accuracy": 8,
  "recordedAt": 1796885000123, "bookingId": "…", "isMock": false, "appState": "foreground" }
```
- `driverId` and `currentLocation.lat/lng` required. `heading` (degrees), `speed` (m/s), `accuracy` (m) are left out when the device doesn't report them. `recordedAt` (device epoch **ms**) replaces `sentAt` (epoch s; still read from old retained frames). `bookingId` is `""` without an active booking; `isMock` (Android fake location) is for the backend; `appState` `foreground` | `background`. `PUT /api/driver` carries the same fields minus `driverId`.
- Pace: on a ride every 4 s and every 20 m; idle every 20 s (a still driver still sends).
- Customer app drops fixes not newer than the last shown, with `accuracy` over 50 m, or for another `bookingId`.
- Server saves `currentLocation`, a geo point and `currentLocationUpdatedAt`. Retained and empty messages are ignored by the server (not deployed yet).
- Off duty: publish an empty retained message to clear it. `PUT /api/driver` with `currentLocation` does the same over REST.
- Intervals: waiting 60 s (dispatch ignores locations older than 15 min), to pickup / on trip 5 s, off duty stop. No off-duty flag: a driver gets offers until the last location is 15 min old. Must keep publishing in the background (Android foreground service, iOS background location).
- Dispatch every 5 s offers a waiting booking to drivers who are `active` with the booking's `vehicleType`, located in the last 15 min, within 30 miles straight-line, not having rejected it. Offer = `driverAssigned` FCM push (and `driverStatus: "assigned"` in `GET /api/booking`); 30 s per offer, up to 3 rounds 120 s apart, then an admin.

## Customer app: following a ride (pure MQTT)
Requires the backend from `feature/flutter-app-backend` (not deployed yet). Both topics are retained, so the current state arrives on subscribe and after a reconnect.

`lux/{env}/booking/{bookingId}`, QoS 1, published when the driver accepts or drops the ride, the status or destination changes, or it's cancelled:
```json
{ "eventType": "statusChanged", "bookingId": "6754…12", "status": "enRoute", "driverStatus": "accept",
  "driverId": "6612…9c", "destName": "San Diego Airport", "destLocation": { "lat": 32.7338, "lng": -117.1933 }, "sentAt": 1796712000 }
```
`eventType`: `driverAccepted`, `driverReleased`, `statusChanged`, `destinationUpdated`, `cancelled`. On completed / cancelled the server clears the retained state with an empty message, then sends the final event unretained: ignore empty messages.

| When | Customer app does |
|---|---|
| Ride screen opens / booking created | Subscribe to the booking topic |
| `driverId` set and status `scheduled` (accepted), `enRoute`, `arrived`, `onTrip` | Subscribe to that driver's location topic |
| Location message | Move the car marker, animated, turned to the direction of travel |
| Booking event | Update status and route; switch driver topics if `driverId` changed |
| `recordedAt` over 30 s old | Show "Updated 2 min ago" |
| Broker reconnects | Re-subscribe both; retained messages bring the app up to date |
| completed / cancelled, or the ride screen closes | Unsubscribe from both |

Driver name, photo and car come from the booking the screen loads (`driverDetails`).

## Backend changes (chat fix release) and open issues
- `read`, `isSeen`, `isOnline`, `isOffline` are safe (each looks up its own people). Status topic has a subscriber and publishes `delivered` to the dotted conversation topic. Coming online marks delivered, not read. Presence stored. Inbox covers both sides, drivers, names and pictures, paging. Push adds `senderId`, `senderName`, `conversationId`, `messageId`. Missing `sentAt` / unknown `type` rejected on `lux/error`. All times epoch seconds. Driver location moved to `lux/{env}/driverLocation/{id}`. One listener per reconnect (no duplicate pushes). Ride status on the booking topic and retained-location handling: not deployed yet.
- **Open:** shared broker credentials with no topic rules (any client can read or post anywhere; never use wildcards); no off-duty flag (offers for up to 15 min after the last fix); customer tracking relies on open topics until per-user logins and topic rules exist.
- **Open (customer app, to ask the backend for):** no topic announces a new booking, so a ride booked elsewhere (admin, another device) reaches an open app only by push or a refresh. Needed: a per-user topic the server publishes to when a booking is created for that user, carrying the `bookingId`.
