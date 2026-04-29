<div align="center">

# RouteMate

**Share the ride. Save fuel. Beat traffic.**

Social ride-sharing for Bangladesh — neighbours going the same way, sharing one car instead of three.

[![Stack](https://img.shields.io/badge/mobile-Flutter%203.38-02569B?logo=flutter&logoColor=white)](#stack)
[![Stack](https://img.shields.io/badge/backend-Express%20%2B%20TypeScript-000000?logo=node.js&logoColor=white)](#stack)
[![Stack](https://img.shields.io/badge/db-PostgreSQL%20%2B%20PostGIS-336791?logo=postgresql&logoColor=white)](#stack)
[![Stack](https://img.shields.io/badge/realtime-Firebase%20Firestore-FFCA28?logo=firebase&logoColor=black)](#stack)
[![License](https://img.shields.io/badge/license-MIT-green.svg)](#license)

</div>

---

## Why RouteMate

Dhaka has two problems that compound:

1. **A national fuel crisis.** Bangladesh imports almost all its petrol and diesel. Every single-occupant car burns scarce foreign currency.
2. **The world's worst traffic.** Dhaka's average commute speed is ~7 km/h — slower than a bicycle.

Most cars on Dhaka roads carry one person. Two neighbours from Dhanmondi heading to Gulshan at 9 a.m. on the same morning will sit in the same jam in two different cars, each paying for the same petrol.

Commercial apps (Uber, Pathao) don't fix this — they're paid, on-demand, and incentivise *more* trips, not fewer. RouteMate is the opposite: a **free, social, recurring-commute** carpool. Drivers who are already going somewhere post the trip; nearby neighbours request to ride along. No fare changes hands.

> **Legally framed as goodwill carpooling between peers.** No money in v0.1, so it sits cleanly outside BRTA commercial-vehicle regulations.

## Who it's for

| Persona | Pain | What RouteMate gives them |
|---|---|---|
| **Daily commuter with a car** | Drives 1.5 hours alone every morning, fuel costs hurt | Posts the route once, picks up 1–3 neighbours, splits nothing but gets company |
| **Daily commuter without a car** | Pathao/Uber to office costs 400+ Tk/day, buses are crowded and unsafe | Sees verified neighbours going their way, requests a free ride |
| **Women commuters** | Safety is a real concern with strangers | Verified profiles, ratings, in-app chat with masked phone numbers, future women-only filter |
| **Expat / new resident** | Doesn't know the area or who to trust | Sees nearby commuters with NID-verified profiles |

## What it does (v0.1)

- **Phone OTP login** (BD numbers, dev mode auto-accepts `123456`)
- **Driver posts a route** — origin pin, destination pin, time, recurrence (one-time / weekdays / weekly), seats, vehicle
- **Rider browses nearby routes on a map** — radius-based, no algorithm hocus-pocus, just routes within ~5 km
- **Request to join** — driver gets push, approves or declines
- **In-app chat** (Firestore) — phone numbers and emails are auto-masked until trip starts
- **Trip lifecycle** — `confirmed → started → completed`, both sides can rate 1–5 stars after
- **Verification gate** — backend rejects route posts and ride requests until NID + vehicle registration are admin-approved
- **Pilot corridor enforcement** — backend rejects routes whose origin or destination falls outside a configurable bounding box (initial: Dhanmondi ↔ Gulshan)
- **Reports & blocks** — both directions, reviewed manually for the first 100 users

### Out of scope for v0.1

Payments, live GPS tracking, SOS button, women-only filter, multi-stop routes, multi-city. These come in v0.2+ once the core loop is validated.

## Architecture

```
┌──────────────────────┐                ┌──────────────────────┐
│   Flutter (mobile)   │                │   Express + TS API   │
│ ──────────────────── │                │ ──────────────────── │
│  GetX state mgmt     │   HTTPS/JWT    │  Zod validation      │
│  Dio HTTP            │ ─────────────► │  Prisma 6 ORM        │
│  MapLibre + OSM      │                │  Corridor geofence   │
│  Pin code OTP        │                │  Phone-mask middleware│
│  GetStorage (token)  │                │  Admin token guards  │
└──────────┬───────────┘                └──────────┬───────────┘
           │                                       │
           │ Firestore (chat only)                 │ Prisma
           ▼                                       ▼
┌──────────────────────┐                ┌──────────────────────┐
│  Firebase Firestore  │                │   PostgreSQL 16      │
│ ──────────────────── │                │   + PostGIS          │
│  Per-trip threads    │                │   9 models           │
│  FCM push tokens     │                │   Geospatial queries │
└──────────────────────┘                └──────────────────────┘
```

### Why this stack (and why not the alternatives)

| Decision | Pick | Rejected alternative | Why |
|---|---|---|---|
| Mobile | Flutter | React Native, native | Single codebase, hot reload, MapLibre support, team's existing skill |
| Backend | Express + TypeScript | Spring Boot, Go | Faster MVP, native Socket.io, lower VPS RAM, larger Dhaka dev pool |
| ORM | Prisma 6 | TypeORM, raw SQL | Schema-first, type-safe, great DX, easy migrations |
| DB | Postgres + PostGIS | MongoDB | Geospatial queries are first-class; routes are relational by nature |
| Maps | MapLibre + OSM | Google Maps, Mapbox | Zero billing, no API key required for MVP, already proven in ShareDeal |
| Chat | Firestore | Self-hosted Socket.io | Don't build a chat backend at MVP; Firestore is free at this scale |
| Auth | JWT (30d) | Sessions | Stateless, plays nicely with mobile, no Redis dependency |
| OTP | Dev fixed code → SSL Wireless | Twilio | BD-local provider, lower per-message cost, supports BD numbers cleanly |

### Trust & safety controls

- **Verification gate** — server-side: `verificationStatus='approved'` AND vehicle `approved=true` is required before a user can post routes or request rides.
- **Phone privacy** — backend masks driver and rider phone numbers as `*** masked ***` in trip payloads until trip status flips to `started`. Frontend chat additionally regex-masks any phone/email in messages.
- **Corridor gate** — `inCorridor()` rejects route posts whose origin OR destination falls outside the `PILOT_BBOX_*` bounding box.
- **Block & report** — bidirectional, applied to both visibility and request flow.
- **Admin endpoints** — guarded by `X-Admin-Token` header so the founder can approve/decline verifications and vehicles for the first ~100 users without a dashboard.

## Repo layout

```
routemate/
├── mobile/                  Flutter app (com.routemate.routemate)
│   ├── lib/
│   │   ├── feature/         auth, route_post, route_browse, chat,
│   │   │                    verification, trip, profile, shell
│   │   ├── core/            constants, theme, helpers, widgets
│   │   └── config/          network_service, app_routes
│   └── pubspec.yaml
├── backend/                 Express + TypeScript API
│   ├── src/
│   │   ├── routes/          auth, routes, requests, trips,
│   │   │                    verification, vehicles, ratings,
│   │   │                    reports, profile
│   │   ├── middleware/      auth (JWT), errorHandler
│   │   ├── lib/             prisma, corridor (geofence + Haversine)
│   │   └── index.ts
│   ├── prisma/
│   │   ├── schema.prisma    9 models, 8 enums
│   │   ├── migrations/
│   │   └── seed.ts          5 demo drivers + routes
│   ├── .env.example
│   └── package.json
├── docker-compose.yml       Postgres + Redis for local dev
└── README.md
```

## Local development

### Prerequisites

- **Node.js 20+** and npm
- **PostgreSQL 16** (Postgres.app on macOS, or `docker compose up -d postgres`)
- **Flutter 3.38+** (`flutter doctor` clean)
- An Android emulator or iOS simulator

### 1. Boot Postgres + Redis

```bash
docker compose up -d
# or use Postgres.app on macOS — both work
```

### 2. Backend

```bash
cd backend
cp .env.example .env
npm install
npx prisma migrate dev --name init
npx ts-node --transpile-only prisma/seed.ts   # 5 demo drivers + routes
npm run dev
# RouteMate backend listening on :4000
```

Health check: `curl http://localhost:4000/health` → `{"ok":true,"service":"routemate-backend"}`

### 3. Mobile

```bash
cd mobile
flutter pub get
flutter run
```

The Android emulator reaches the host backend at `http://10.0.2.2:4000/api/v1` (default in `lib/core/constants/api_constants.dart`). For iOS simulator or a physical device:

```bash
flutter run --dart-define=API_BASE_URL=http://<host-ip>:4000/api/v1
```

### 4. OTP in dev mode

`SMS_PROVIDER=dev` and `DEV_OTP_CODE=123456` mean any BD phone number can log in with `123456`. The "sent" code is also printed to the backend log for visibility.

### 5. Approving the first user (manual)

The MVP requires admin approval before a user can post routes or request rides. Easiest:

```bash
psql -d routemate -c \
  "UPDATE \"User\" SET \"verificationStatus\"='approved' WHERE phone='+8801XXXXXXXXX';"

psql -d routemate -c \
  "UPDATE \"Vehicle\" SET approved=true WHERE \"userId\"=(SELECT id FROM \"User\" WHERE phone='+8801XXXXXXXXX');"
```

Or hit the admin endpoints with `X-Admin-Token: <ADMIN_TOKEN>` set in `.env`.

## API surface

All endpoints are prefixed with `/api/v1`. Auth-protected routes require `Authorization: Bearer <jwt>`.

| Group | Endpoint | Purpose |
|---|---|---|
| Auth | `POST /auth/otp/request` | Send 6-digit code (logged to console in dev) |
| Auth | `POST /auth/otp/verify` | Returns JWT + user payload |
| Auth | `GET /auth/me` | Current user |
| Routes | `POST /routes` | Post a route (verification + corridor gated) |
| Routes | `GET /routes/nearby?lat&lng&radiusKm` | Map browse |
| Routes | `GET /routes/mine` | My posted routes |
| Routes | `GET /routes/:id` | Detail (driver phone masked) |
| Requests | `POST /ride-requests` | Rider asks to join |
| Requests | `GET /ride-requests/inbox` | Driver's pending |
| Requests | `POST /ride-requests/:id/decide` | approve / decline (creates Trip on approve) |
| Trips | `GET /trips/:id` | Detail (phones unmasked once `status='started'`) |
| Trips | `POST /trips/:id/start` | Driver starts trip |
| Trips | `POST /trips/:id/complete` | Driver completes |
| Verification | `POST /verification` | Submit NID + selfie |
| Verification | `POST /verification/admin/decide` | Admin approve/reject |
| Vehicles | `POST /vehicles` | Add vehicle |
| Vehicles | `POST /vehicles/admin/approve` | Admin approve |
| Ratings | `POST /ratings` | 1–5 stars + comment, auto-aggregates user `ratingAvg` |
| Reports | `POST /reports` | Block/report another user |
| Profile | `PATCH /profile/me` | Update name / gender |

## Data model

9 Prisma models, 8 enums. Highlights:

- **User** — phone, verification status, rating aggregate, blocked-user list
- **Vehicle** — type/make/plate/registration doc, admin-approved flag
- **Verification** — NID front+back URLs, selfie, status, reviewer note
- **Route** — origin/dest lat-lng + label, departAt, recurrence (`one_time` / `weekdays` / `weekly` / `custom`), seats, status
- **RideRequest** — pending → approved/declined/cancelled, unique on (route, rider)
- **Trip** — confirmed → started → completed → cancelled, links route + request 1:1
- **Rating** — unique per (trip, fromUser); writes trigger user-aggregate update in a single transaction
- **Report** — reporter + reported user + reason enum

Geospatial: `Route.originLat/Lng` and `destLat/Lng` are floats today; PostGIS `geography` columns + GIST index can be added in a follow-up migration without changing the API.

## Pilot

Single corridor in Dhaka — initial: Dhanmondi ↔ Gulshan. The bounding box is configurable via `PILOT_BBOX_*` env vars; flipping it on/off is a one-line change with no code deploy.

The verification + corridor combo is intentional: it caps the population to a known peer group during the trust-building phase, so a single moderator (the founder) can hand-approve every user.

## Roadmap

| Version | Scope |
|---|---|
| **v0.1 (now)** | Phone OTP, post route, browse map, request, chat, verification, ratings, single corridor, free |
| **v0.2** | Live GPS tracking during trip, SOS button, women-only filter |
| **v0.3** | Multi-corridor, optional cost-sharing UI (still no money in-app), referral program |
| **v0.4** | Multi-city (Chattogram, Sylhet), recurring weekly bookings, native admin dashboard |

## Contributing

This is currently a solo MVP. Issues and PRs welcome once the pilot is live and the v0.1 loop is validated.

## License

MIT — see `LICENSE`.

---

<div align="center">
Built in Dhaka. For Dhaka.
</div>
