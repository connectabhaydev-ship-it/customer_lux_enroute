# Chat plan

Date: 2026-12-10 · Branch: `feature/2026-12-10-chat` · Status: Done

## Goal
Rider ↔ driver chat over MQTT, the same feature as the driver app (`driver_lux_enroute/docs/plans/chat_plan.md`), ported per customer-fixes #25.

## Routes / files
- `lib/features/chat/` copied unchanged; `ChatConfig(userType: user, peerQueryKey: 'driverId')`.
- Entry points: Active Ride chat button (`ChatArgs` with the car as subtitle); Profile → "Messages" (`/chats`) with the unread badge; `newMessage` push → `/chat?peerId=&name=`.

## Open
- Same as the driver app: full-screen image viewer, nav-bar badge; broker values per flavor from the backend team.
