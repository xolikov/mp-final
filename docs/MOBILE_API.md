# SartaroshGo — Mobile API Contract

Everything the mobile app needs to talk to the SartaroshGo backend: every endpoint, every
request and response payload, every error, and every business rule the UI has to respect.

Generated from the backend source (`backend/src/main/java/uz/sartaroshgo`), Flyway migrations
and `application.yaml`. If the code and this file ever disagree, the code wins — but as of
2026-11-29 this file matches it exactly.

| | |
|---|---|
| **Backend** | Java 25 · Spring Boot 4.2.0 · Spring Security (JWT) · PostgreSQL 18 |
| **API style** | REST, JSON only, `application/problem+json` for errors (RFC 9457) |
| **Auth** | Stateless JWT (HS256) in `Authorization: Bearer <token>` |
| **Interactive docs** | `http://localhost:8080/swagger-ui.html` · OpenAPI JSON: `/v3/api-docs` |
| **Health check** | `GET /actuator/health` → `{"status":"UP"}` |
| **Business timezone** | `Asia/Tashkent` (UTC+5), fixed server-side |

---

## Table of contents

1. [Base URL and environments](#1-base-url-and-environments)
2. [Global conventions](#2-global-conventions)
3. [Authentication](#3-authentication)
4. [Endpoint index](#4-endpoint-index)
5. [Auth endpoints](#5-auth-endpoints)
6. [Profile endpoints](#6-profile-endpoints)
7. [Barber catalogue (public)](#7-barber-catalogue-public)
8. [Slots (public)](#8-slots-public)
9. [Reviews](#9-reviews)
10. [Bookings (client)](#10-bookings-client)
11. [Admin endpoints](#11-admin-endpoints)
12. [Data models](#12-data-models)
13. [Enums](#13-enums)
14. [Validation rules](#14-validation-rules)
15. [Error handling](#15-error-handling)
16. [Business rules the UI must respect](#16-business-rules-the-ui-must-respect)
17. [Screen → endpoint map](#17-screen--endpoint-map)
18. [Dart / Flutter integration](#18-dart--flutter-integration)
19. [Gotchas](#19-gotchas)
20. [Seed data for development](#20-seed-data-for-development)

---

## 1. Base URL and environments

All paths in this document are relative to the base URL and already include the `/api` prefix.

| Where the app runs | Base URL |
|---|---|
| Android emulator | `http://10.0.2.2:8080` |
| iOS simulator | `http://localhost:8080` |
| Real device on the same Wi-Fi | `http://<your-mac-LAN-ip>:8080` |
| Web / Chrome | `http://localhost:8080` (CORS is open by default) |

> **Android:** plain HTTP is blocked by default on Android 9+. For local development add
> `android:usesCleartextTraffic="true"` to `<application>` in `AndroidManifest.xml`, or use a
> network security config that allows `10.0.2.2`.

Starting the backend:

```bash
cd backend && ./mvnw spring-boot:run
```

```bash
cd backend && ./mvnw spring-boot:run -Dspring-boot.run.profiles=h2
```

The `h2` profile needs no Docker and no PostgreSQL — use it if you just want the API up.
On first start Flyway seeds 6 Tashkent barbers with 4 services each, and an admin account
`+998900000000` / `admin12345`.

---

## 2. Global conventions

| Topic | Rule |
|---|---|
| Content type | Send `Content-Type: application/json` on every request with a body. Missing it → `415`. |
| Charset | UTF-8 everywhere. Uzbek text (`'`, `o'`, `g'`) comes back as-is. |
| IDs | JSON **numbers** (`int64`), never strings. `"id": 1`, not `"id": "1"`. |
| Dates | `"yyyy-MM-dd"` string, e.g. `"2026-12-01"`. No time, no timezone. |
| Times of day | `"HH:mm"` string, 24-hour, e.g. `"09:00"`, `"15:30"`. Never `"9:00"` or `"15:30:00"`. |
| Timestamps | ISO-8601 instant in UTC with `Z` and **microsecond** precision, e.g. `"2026-11-29T10:55:02.811214Z"`. Dart's `DateTime.parse` handles it; convert with `.toLocal()` for display. |
| Money | `priceUzs`, `totalPrice`, `startingPrice` are integers in **so'm (UZS)**. No decimals, no currency field. |
| Durations | Integer minutes. |
| Booleans | Real JSON booleans. `isAvailable`, `canCancel`, `canReview`. |
| Nullable fields | Serialized as `null`, never omitted. See the model tables for which ones. |
| Lists | Returned as bare JSON arrays, **not** wrapped in an envelope. |
| Pagination | **None.** Every list endpoint returns the full result set. Filter/sort server-side via query params. |
| Trailing slashes | Don't use them. `/api/barbers/` is not `/api/barbers`. |
| Empty results | `[]` with `200`, not `404`. |
| Server clock | All "is this in the past?" checks use Tashkent time, whatever the device clock says. |

### Successful status codes

| Code | Used by |
|---|---|
| `200 OK` | All `GET`, `PUT`, `PATCH`, and `POST /api/auth/login` |
| `201 Created` | `POST /api/auth/register`, `POST /api/bookings`, `POST /api/bookings/{id}/review`, `POST /api/admin/barbers`, `POST /api/admin/barbers/{id}/services` |
| `204 No Content` | `DELETE /api/admin/barbers/{id}`, `DELETE /api/admin/barbers/{id}/services/{serviceId}` (empty body) |

---

## 3. Authentication

### How it works

1. `POST /api/auth/register` or `POST /api/auth/login` returns an `accessToken`.
2. Send it on every protected request: `Authorization: Bearer <accessToken>`.
3. The token is valid for **7 days** (`expiresIn: 604800` seconds).
4. **There is no refresh token and no logout endpoint.** When a call returns `401`, clear the
   stored token and send the user back to the login screen. "Logout" on the client = delete
   the stored token.

### Token contents (decoded JWT payload)

You don't have to parse it, but it is signed HS256 and contains:

```json
{
  "iss": "sartaroshgo",
  "sub": "2",
  "phone": "+998901234567",
  "name": "Jasur Karimov",
  "roles": ["CLIENT"],
  "iat": 1764400462,
  "exp": 1765005262
}
```

`sub` is the user id as a string. `roles` is `["CLIENT"]` or `["ADMIN"]`. You can read `exp`
locally to pre-empt expiry, but always handle a `401` anyway.

### Which endpoints are public

Public (no header needed):

- `POST /api/auth/register`
- `POST /api/auth/login`
- `GET /api/barbers`, `GET /api/barbers/{id}`, `GET /api/barbers/{id}/services`,
  `GET /api/barbers/{id}/slots`, `GET /api/barbers/{id}/reviews`
- `GET /api/districts`
- `GET /actuator/health`, Swagger UI

Everything else needs a valid token. `/api/admin/**` additionally needs `role == ADMIN`
(a `CLIENT` token gets `403`).

> Only the `GET` methods on `/api/barbers/**` are public. A `POST`/`PUT`/`DELETE` to a barber
> path without an admin token returns `401`/`403`.

---

## 4. Endpoint index

🔓 public · 🔒 any logged-in user · 👑 `ADMIN` role only

| | Method | Path | Purpose |
|---|---|---|---|
| 🔓 | `POST` | `/api/auth/register` | Create a client account, get a token |
| 🔓 | `POST` | `/api/auth/login` | Log in, get a token |
| 🔒 | `GET` | `/api/users/me` | Current profile |
| 🔒 | `PUT` | `/api/users/me` | Rename current user |
| 🔓 | `GET` | `/api/districts` | District values for the filter dropdown |
| 🔓 | `GET` | `/api/barbers` | Barber list, with `district` / `q` / `sort` |
| 🔓 | `GET` | `/api/barbers/{id}` | Barber profile + service menu |
| 🔓 | `GET` | `/api/barbers/{id}/services` | Service menu only |
| 🔓 | `GET` | `/api/barbers/{id}/slots` | 30-minute slots for one day |
| 🔓 | `GET` | `/api/barbers/{id}/reviews` | Reviews for a barber |
| 🔒 | `POST` | `/api/bookings` | Create a booking |
| 🔒 | `GET` | `/api/bookings/my` | My bookings (`active` / `past` / `all`) |
| 🔒 | `GET` | `/api/bookings/{id}` | One booking |
| 🔒 | `PATCH` | `/api/bookings/{id}/cancel` | Cancel an upcoming booking |
| 🔒 | `POST` | `/api/bookings/{id}/review` | Rate a completed booking |
| 👑 | `GET` | `/api/admin/barbers` | All barbers, including deactivated |
| 👑 | `POST` | `/api/admin/barbers` | Create a barber |
| 👑 | `PUT` | `/api/admin/barbers/{id}` | Update a barber |
| 👑 | `DELETE` | `/api/admin/barbers/{id}` | Deactivate a barber (soft delete) |
| 👑 | `POST` | `/api/admin/barbers/{id}/services` | Add a service |
| 👑 | `PUT` | `/api/admin/barbers/{id}/services/{serviceId}` | Update a service |
| 👑 | `DELETE` | `/api/admin/barbers/{id}/services/{serviceId}` | Remove a service (soft delete) |
| 👑 | `GET` | `/api/admin/bookings` | Search all bookings |
| 👑 | `PATCH` | `/api/admin/bookings/{id}/status` | Force a booking to COMPLETED / CANCELLED |

That is the complete surface. There is nothing else.

---

## 5. Auth endpoints

### `POST /api/auth/register` 🔓

Creates a **CLIENT** account. You cannot create an admin through the API.

**Request**

```json
{
  "fullName": "Jasur Karimov",
  "phone": "901234567",
  "password": "parol12345"
}
```

| Field | Type | Required | Rules |
|---|---|---|---|
| `fullName` | string | yes | 3–100 chars, not blank. Trimmed before saving. |
| `phone` | string | yes | Uzbek mobile. See phone formats below. |
| `password` | string | yes | 6–64 chars. Stored as a BCrypt hash. |

**Accepted phone formats** — all of these are normalized and stored as `+998901234567`:

| You send | Stored & returned as |
|---|---|
| `+998901234567` | `+998901234567` |
| `+998 90 123-45-67` | `+998901234567` |
| `998901234567` | `+998901234567` |
| `901234567` (9 local digits) | `+998901234567` |

Anything that doesn't reduce to `+998` + 9 digits is a `400`. Non-digit characters are stripped,
so spaces, dashes, parentheses and dots are all fine.

**Response `201 Created`**

```json
{
  "accessToken": "eyJhbGciOiJIUzI1NiJ9.eyJpc3MiOiJzYXJ0YXJvc2hnbyIsInN1YiI6IjIiLCJyb2xlcyI6WyJDTElFTlQiXX0.V3rY_sIgNaTuRe",
  "tokenType": "Bearer",
  "expiresIn": 604800,
  "user": {
    "id": 2,
    "fullName": "Jasur Karimov",
    "phone": "+998901234567",
    "role": "CLIENT"
  }
}
```

**Errors**

| Code | `detail` | When |
|---|---|---|
| `400` | `Kiritilgan ma'lumotlar noto'g'ri` | Validation failed; see the `errors` map |
| `409` | `Bu telefon raqami allaqachon ro'yxatdan o'tgan` | Phone already registered → offer the login screen |

---

### `POST /api/auth/login` 🔓

**Request**

```json
{
  "phone": "+998901234567",
  "password": "parol12345"
}
```

| Field | Type | Required | Rules |
|---|---|---|---|
| `phone` | string | yes | Same formats as register — `901234567` works too |
| `password` | string | yes | Not blank |

**Response `200 OK`** — identical shape to register (`AuthResponse`). The `user.role` tells you
whether to open the client UI or the admin UI.

**Errors**

| Code | `detail` | When |
|---|---|---|
| `400` | `Kiritilgan ma'lumotlar noto'g'ri` | Blank field, or the phone isn't a valid Uzbek number |
| `401` | `Telefon raqami yoki parol noto'g'ri` | Wrong phone **or** wrong password (deliberately not distinguished) |

> Note: on login, an unknown user and a wrong password both give `401` with the same message.
> Show one generic "phone or password is wrong" message.

---

## 6. Profile endpoints

### `GET /api/users/me` 🔒

No parameters.

**Response `200 OK`**

```json
{
  "id": 2,
  "fullName": "Jasur Karimov",
  "phone": "+998901234567",
  "role": "CLIENT"
}
```

**Errors:** `401` (no/expired token), `404` `Foydalanuvchi topilmadi` (token points at a deleted user).

---

### `PUT /api/users/me` 🔒

Only the display name can be changed. **Phone and password cannot be changed through the API** —
there is no change-password and no change-phone endpoint. Don't build those screens.

**Request**

```json
{ "fullName": "Jasurbek Karimov" }
```

| Field | Type | Required | Rules |
|---|---|---|---|
| `fullName` | string | yes | 3–100 chars, not blank, trimmed |

**Response `200 OK`** — the updated `User` object (same shape as `GET /api/users/me`).

**Errors:** `400` validation, `401`, `404`.

---

## 7. Barber catalogue (public)

### `GET /api/districts` 🔓

Districts that currently have at least one active barber, sorted alphabetically. Use it to fill
the filter dropdown instead of hardcoding district names.

**Response `200 OK`** — a plain array of strings:

```json
["Almazar", "Chilanzar", "Mirzo Ulugbek", "Yunusabad"]
```

---

### `GET /api/barbers` 🔓

The home screen list. Only active barbers are returned.

**Query parameters** (all optional)

| Param | Type | Default | Notes |
|---|---|---|---|
| `district` | string | — | Exact match, **case-insensitive**, trimmed. Use a value from `/api/districts`. |
| `q` | string | — | Case-insensitive substring search across barber `name`, `salonName` and `address`. |
| `sort` | enum | `rating` | `rating` \| `reviews` \| `name` \| `price` — anything else is a `400`. |

**Sort behaviour**

| `sort` | Order |
|---|---|
| `rating` | rating **descending**, ties broken by `reviewsCount` descending |
| `reviews` | `reviewsCount` descending |
| `name` | `name` ascending, case-insensitive |
| `price` | `startingPrice` **ascending** (cheapest first); barbers with no services go last |

Example: `GET /api/barbers?district=Chilanzar&q=barber&sort=price`

**Response `200 OK`** — array of `BarberSummary`:

```json
[
  {
    "id": 1,
    "name": "Alisher Qosimov",
    "salonName": "Barber House Chilonzor",
    "district": "Chilanzar",
    "address": "Chilonzor-9, Bunyodkor ko'chasi 12",
    "rating": 4.9,
    "reviewsCount": 128,
    "imageUrl": "https://images.unsplash.com/photo-1503951914875-452162b0f3f1?w=600",
    "experienceYears": 8,
    "startingPrice": 20000,
    "availableServices": [1, 2, 3, 4]
  },
  {
    "id": 4,
    "name": "Jasur Tursunov",
    "salonName": "Sharq Sartaroshxonasi",
    "district": "Chilanzar",
    "address": "Chilonzor-19, Qatortol ko'chasi 3",
    "rating": 4.6,
    "reviewsCount": 210,
    "imageUrl": "https://images.unsplash.com/photo-1599351431202-1e0f0137899a?w=600",
    "experienceYears": 12,
    "startingPrice": 20000,
    "availableServices": [13, 14, 15, 16]
  }
]
```

Notes:
- `startingPrice` is the **cheapest** active service price, or `null` if the barber has no services.
- `availableServices` is a list of **service IDs only** — no titles or prices. Call
  `GET /api/barbers/{id}` or `/services` for the real menu.
- The summary has **no** `phone`, `bio`, `workStart` or `workEnd`. Those are detail-only.
- An empty result is `200` with `[]`.

**Errors:** `400` `sort quyidagilardan biri bo'lishi kerak: rating, reviews, name, price`.

---

### `GET /api/barbers/{id}` 🔓

Barber profile with the full service menu. Deactivated barbers return `404`.

**Response `200 OK`** — `BarberDetail`:

```json
{
  "id": 1,
  "name": "Alisher Qosimov",
  "salonName": "Barber House Chilonzor",
  "district": "Chilanzar",
  "address": "Chilonzor-9, Bunyodkor ko'chasi 12",
  "phone": "+998901112233",
  "bio": "Fade va klassik soch turmaklari ustasi.",
  "rating": 4.9,
  "reviewsCount": 128,
  "imageUrl": "https://images.unsplash.com/photo-1503951914875-452162b0f3f1?w=600",
  "experienceYears": 8,
  "workStart": "09:00",
  "workEnd": "21:00",
  "startingPrice": 20000,
  "services": [
    { "id": 1, "title": "Erkaklar sochi olish",              "priceUzs": 60000, "durationMinutes": 30 },
    { "id": 2, "title": "Soqol tekislash",                   "priceUzs": 35000, "durationMinutes": 20 },
    { "id": 3, "title": "Qirol soqol olish va issiq sochiq", "priceUzs": 45000, "durationMinutes": 25 },
    { "id": 4, "title": "Soch yuvish va styling",            "priceUzs": 20000, "durationMinutes": 15 }
  ]
}
```

- `services` contains **active services only**, in database insert order.
- `phone` is the barber's number — safe to wire to a "call" button (`tel:` intent).
- `workStart` / `workEnd` are the same working hours the slot generator uses, so you can show
  "09:00 – 21:00" on the profile without another call.
- `bio` and `imageUrl` may be `null`.

**Errors:** `404` `Sartarosh topilmadi`.

---

### `GET /api/barbers/{id}/services` 🔓

Just the menu — handy for refreshing prices without re-fetching the whole profile.

**Response `200 OK`** — array of `ServiceItem`:

```json
[
  { "id": 1, "title": "Erkaklar sochi olish", "priceUzs": 60000, "durationMinutes": 30 },
  { "id": 2, "title": "Soqol tekislash",      "priceUzs": 35000, "durationMinutes": 20 }
]
```

**Errors:** `404` `Sartarosh topilmadi`.

---

## 8. Slots (public)

### `GET /api/barbers/{id}/slots` 🔓

The booking screen's calendar. Returns every 30-minute start time in the barber's working day,
each flagged available or not.

**Query parameters**

| Param | Type | Required | Notes |
|---|---|---|---|
| `date` | `yyyy-MM-dd` | **yes** | Must be today … today + 30 days (inclusive) |
| `serviceIds` | list of int64 | no | The services the user selected. Repeat the param or comma-separate: `serviceIds=1&serviceIds=2` or `serviceIds=1,2` |

**Why `serviceIds` matters:** without them the backend assumes a single 30-minute slot. With
them it computes the real block length, so late-afternoon slots that can't fit a long service
are correctly marked unavailable. **Always send the user's current selection**, and re-fetch
slots whenever the selection changes.

Example: `GET /api/barbers/1/slots?date=2026-12-01&serviceIds=1,2`

**Response `200 OK`** — `DaySlots`:

```json
{
  "barberId": 1,
  "date": "2026-12-01",
  "slotMinutes": 30,
  "requiredMinutes": 60,
  "slots": [
    { "time": "09:00", "isAvailable": true,  "period": "morning" },
    { "time": "09:30", "isAvailable": true,  "period": "morning" },
    { "time": "10:00", "isAvailable": false, "period": "morning" },
    { "time": "12:00", "isAvailable": true,  "period": "afternoon" },
    { "time": "17:00", "isAvailable": true,  "period": "evening" },
    { "time": "20:00", "isAvailable": true,  "period": "evening" },
    { "time": "20:30", "isAvailable": false, "period": "evening" }
  ]
}
```

(The real response has every half-hour from `workStart`; the list above is abridged.)

| Field | Meaning |
|---|---|
| `slotMinutes` | Grid step, always `30` in the current config |
| `requiredMinutes` | How many minutes the booking will actually block — the sum of the selected service durations **rounded up** to a multiple of 30, minimum 30 |
| `slots[].time` | `"HH:mm"` start time — pass this verbatim as `slotTime` when booking |
| `slots[].isAvailable` | `true` → bookable. `false` → render as disabled, don't let the user tap it |
| `slots[].period` | `morning` (before 12:00) \| `afternoon` (12:00–16:59) \| `evening` (17:00 onwards). Use it to group the grid into sections |

**How the grid is built**

- Starts at `workStart`, steps 30 minutes, and includes a start only while
  `start + 30 ≤ workEnd`. For 09:00–21:00 that is `09:00 … 20:30`.
- A slot is `isAvailable: true` only when **all three** hold:
  1. **It fits** — `start + requiredMinutes ≤ workEnd`. With `requiredMinutes: 60`, `20:30` is
     listed but false, because it would run to 21:30.
  2. **It's in the future** — strictly after "now" in Tashkent time. For today's date, past
     slots come back `false`.
  3. **It's free** — no overlap with any `CONFIRMED` booking for that barber on that date.
     Cancelled and completed bookings don't block anything.

**`requiredMinutes` examples**

| Selected services | Sum | `requiredMinutes` |
|---|---|---|
| none / `serviceIds` omitted | — | `30` |
| haircut (30) | 30 | `30` |
| haircut (30) + beard trim (20) | 50 | `60` |
| haircut (30) + royal shave (25) + styling (15) | 70 | `90` |

The booking's `endTime` is `slotTime + requiredMinutes`, which is usually **later** than
`slotTime + totalDuration`. That's intentional: the barber's chair is reserved in whole
half-hours.

**Errors**

| Code | `detail` | When |
|---|---|---|
| `400` | `O'tgan sanani tanlab bo'lmaydi` | `date` is before today (Tashkent) |
| `400` | `Faqat 30 kun oldinga band qilish mumkin` | `date` is more than 30 days ahead |
| `400` | `Tanlangan xizmat ushbu sartaroshda mavjud emas` | A `serviceIds` value isn't in this barber's active menu |
| `400` | `Parametr 'date' noto'g'ri qiymatga ega` | `date` isn't `yyyy-MM-dd` |
| `404` | `Sartarosh topilmadi` | Unknown or deactivated barber |

> There is no "working days" concept — every date in the window, weekends included, returns a
> full grid. Also note there is no endpoint that returns *which days* have availability; if you
> want to grey out days in a month view you must call this per date.

---

## 9. Reviews

### `GET /api/barbers/{id}/reviews` 🔓

All reviews for a barber, **newest first**.

**Response `200 OK`** — array of `Review`:

```json
[
  {
    "id": 9,
    "bookingId": 12,
    "rating": 5,
    "comment": "Juda zo'r ish, rahmat!",
    "authorName": "Jasur Karimov",
    "createdAt": "2026-11-20T11:42:08.512431Z"
  },
  {
    "id": 8,
    "bookingId": 11,
    "rating": 4,
    "comment": null,
    "authorName": "Bekzod Aliyev",
    "createdAt": "2026-11-18T07:05:44.901077Z"
  }
]
```

- `comment` is `null` when the user rated without writing anything — handle it.
- `authorName` is the reviewer's `fullName`. There is no avatar and no user id.
- `rating` is `1`–`5`.

**Errors:** `404` `Sartarosh topilmadi`.

### `POST /api/bookings/{id}/review` — see [§10](#post-apibookingsidreview-)

---

## 10. Bookings (client)

### `POST /api/bookings` 🔒

The checkout screen. Creates a `CONFIRMED` booking in one call.

**Request**

```json
{
  "barberId": 1,
  "serviceIds": [1, 2],
  "date": "2026-12-01",
  "slotTime": "15:30",
  "clientName": "Jasur Karimov",
  "clientPhone": "+998901234567",
  "notes": "Yon tomonlarini 2mm fade qiling"
}
```

| Field | Type | Required | Rules |
|---|---|---|---|
| `barberId` | int64 | yes | Must be an active barber |
| `serviceIds` | int64[] | yes | At least one. Must all belong to this barber's active menu. **Duplicates are silently de-duplicated** — sending `[1,1,2]` is billed as `[1,2]` |
| `date` | `yyyy-MM-dd` | yes | Today … today + 30 days |
| `slotTime` | `"HH:mm"` | yes | Must be a 30-minute boundary (`:00` or `:30`) and come from the slots response |
| `clientName` | string | yes | 3–100 chars. Can differ from the account name (booking for a friend) |
| `clientPhone` | string | yes | Uzbek mobile, any accepted format; normalized to `+998…` |
| `notes` | string | no | Max 500 chars. `null`, omitted, or blank → stored as `null` |

**Response `201 Created`** — the full `Booking`:

```json
{
  "bookingId": 12,
  "barber": {
    "id": 1,
    "name": "Alisher Qosimov",
    "salonName": "Barber House Chilonzor",
    "district": "Chilanzar",
    "address": "Chilonzor-9, Bunyodkor ko'chasi 12",
    "phone": "+998901112233",
    "imageUrl": "https://images.unsplash.com/photo-1503951914875-452162b0f3f1?w=600",
    "rating": 4.9
  },
  "services": [
    { "id": 1, "title": "Erkaklar sochi olish", "priceUzs": 60000, "durationMinutes": 30 },
    { "id": 2, "title": "Soqol tekislash",      "priceUzs": 35000, "durationMinutes": 20 }
  ],
  "appointmentDate": "2026-12-01",
  "slotTime": "15:30",
  "endTime": "16:30",
  "clientName": "Jasur Karimov",
  "clientPhone": "+998901234567",
  "notes": "Yon tomonlarini 2mm fade qiling",
  "totalPrice": 95000,
  "totalDuration": 50,
  "status": "confirmed",
  "canCancel": true,
  "canReview": false,
  "createdAt": "2026-11-29T10:55:02.811214Z"
}
```

- `totalPrice` and `totalDuration` are computed server-side from the services. **Don't send
  them** — and if your local total differs, trust the server's.
- `totalDuration` is `50` (real work) while `endTime - slotTime` is `60` (reserved block).
- The booking stores a **snapshot** of each service's title, price and duration. If the barber
  later changes prices, old bookings keep the price the client agreed to. That's why
  `services[].id` in a booking may point at a service whose current price differs — or at one
  that has since been removed.
- `status` is **lowercase** here (`"confirmed"`). See the gotcha in §19.

**Errors**

| Code | `detail` | When |
|---|---|---|
| `400` | `Kiritilgan ma'lumotlar noto'g'ri` | Validation — check the `errors` map |
| `400` | `Tanlangan xizmat ushbu sartaroshda mavjud emas` | A `serviceIds` value isn't in the barber's active menu |
| `400` | `Vaqt 30 daqiqalik slotga mos bo'lishi kerak` | `slotTime` isn't `:00`/`:30` |
| `400` | `Tanlangan vaqt sartaroshning ish vaqtiga to'g'ri kelmaydi` | Starts before opening, or the block would run past closing |
| `400` | `O'tib ketgan vaqtni band qilib bo'lmaydi` | The slot is now in the past |
| `400` | `O'tgan sanani tanlab bo'lmaydi` | `date` before today |
| `400` | `Faqat 30 kun oldinga band qilish mumkin` | `date` more than 30 days ahead |
| `401` | `Avtorizatsiyadan o'tish talab qilinadi` | Missing/expired token |
| `404` | `Sartarosh topilmadi` | Unknown or deactivated barber |
| `404` | `Foydalanuvchi topilmadi` | Token points at a deleted user |
| `409` | `Bu vaqt allaqachon band. Iltimos, boshqa vaqtni tanlang` | Someone booked that slot first |

> **Handle the `409` properly.** The barber row is locked while a booking is written, so two
> clients can never double-book — but the loser gets this `409`. On `409`: show the message,
> re-fetch `/slots` for that date, and return the user to the slot picker. Don't retry blindly.

---

### `GET /api/bookings/my` 🔒

The user's own bookings. Only the caller's bookings, never anyone else's.

**Query parameters**

| Param | Type | Default | Values |
|---|---|---|---|
| `scope` | enum | `all` | `active` \| `past` \| `all` |

| `scope` | Contents | Order |
|---|---|---|
| `active` | Upcoming confirmed appointments (effective status `confirmed`) | soonest first (ascending) |
| `past` | Everything else: completed and cancelled | newest first (date desc, time desc) |
| `all` | Everything | newest first (date desc, time desc) |

Map `active` → the "Faol" tab and `past` → the "Tarix" tab.

**Response `200 OK`** — array of `Booking` (same object as above). `[]` if none.

**Errors:** `400` `scope quyidagilardan biri bo'lishi kerak: active, past, all`, `401`.

---

### `GET /api/bookings/{id}` 🔒

One booking — the ticket detail screen.

**Response `200 OK`** — a `Booking`.

**Errors**

| Code | `detail` | When |
|---|---|---|
| `401` | `Avtorizatsiyadan o'tish talab qilinadi` | Missing/expired token |
| `404` | `Buyurtma topilmadi` | Doesn't exist **or belongs to another user** |

> Another user's booking returns `404`, not `403` — the API hides its existence. Admins can read
> any booking through this same endpoint.

---

### `PATCH /api/bookings/{id}/cancel` 🔒

No request body. Send the `PATCH` with no payload (or an empty one).

**Response `200 OK`** — the updated `Booking`, now with:

```json
{
  "bookingId": 12,
  "status": "cancelled",
  "canCancel": false,
  "canReview": false,
  "...": "all other fields unchanged"
}
```

**Errors**

| Code | `detail` | When |
|---|---|---|
| `401` | `Avtorizatsiyadan o'tish talab qilinadi` | Missing/expired token |
| `404` | `Buyurtma topilmadi` | Unknown, or someone else's |
| `409` | `Faqat kelgusi tasdiqlangan buyurtmani bekor qilish mumkin` | Already cancelled/completed, or the start time has passed |

> Show the Cancel button only when `canCancel == true`. There's no cancellation deadline beyond
> "the appointment hasn't started yet" — and no cancellation fee or reason field.

---

### `POST /api/bookings/{id}/review` 🔒

Rate a finished appointment. One review per booking, ever.

**Request**

```json
{ "rating": 5, "comment": "Juda zo'r ish, rahmat!" }
```

| Field | Type | Required | Rules |
|---|---|---|---|
| `rating` | int | yes | 1–5 |
| `comment` | string | no | Max 1000 chars. `null`/omitted/blank → stored as `null` |

**Response `201 Created`** — a `Review`:

```json
{
  "id": 9,
  "bookingId": 12,
  "rating": 5,
  "comment": "Juda zo'r ish, rahmat!",
  "authorName": "Jasur Karimov",
  "createdAt": "2026-11-29T13:02:17.334812Z"
}
```

Posting a review immediately updates the barber's `rating` and `reviewsCount` (running average,
rounded to one decimal), so re-fetch the barber if it's on screen.

**Errors**

| Code | `detail` | When |
|---|---|---|
| `400` | `Kiritilgan ma'lumotlar noto'g'ri` | `rating` missing or outside 1–5, comment too long |
| `401` | `Avtorizatsiyadan o'tish talab qilinadi` | Missing/expired token |
| `403` | `Faqat buyurtma egasi baho qo'yishi mumkin` | An admin tried to review someone else's booking |
| `404` | `Buyurtma topilmadi` | Unknown, or another client's |
| `409` | `Baho faqat yakunlangan buyurtma uchun qo'yiladi` | Booking isn't completed yet (still upcoming, or cancelled) |
| `409` | `Bu buyurtma uchun baho allaqachon qo'yilgan` | Already reviewed |

> Show the Rate button only when `canReview == true`. That flag already means
> "completed **and** not yet reviewed", so you don't need to track reviews client-side.

---

## 11. Admin endpoints

All of these need a token whose `user.role == "ADMIN"`. A client token gets
`403 Bu amal uchun ruxsat yo'q`. Build these screens only if your app ships an admin mode;
otherwise skip to §12.

The seeded admin is `+998900000000` / `admin12345` (override with `ADMIN_PHONE` /
`ADMIN_PASSWORD` env vars). Log in through the normal `/api/auth/login`.

### `GET /api/admin/barbers` 👑

All barbers **including deactivated ones**, ordered by `id`. Response is an array of
`BarberDetail` — the same object as the public detail endpoint.

> **Limitation:** the response carries no `active` flag, so you cannot tell from the payload
> which barbers are deactivated. Compare against `GET /api/barbers` (active only) if you need
> that distinction, and note that a deactivated barber's `services` list still shows only its
> active services.

### `POST /api/admin/barbers` 👑 → `201`

**Request**

```json
{
  "name": "Yangi Usta",
  "salonName": "Yangi Barbershop",
  "district": "Chilanzar",
  "address": "Chilonzor-5, Bunyodkor 1",
  "phone": "+998901234567",
  "bio": "Fade mutaxassisi.",
  "experienceYears": 5,
  "imageUrl": "https://example.com/photo.jpg",
  "workStart": "09:00",
  "workEnd": "21:00"
}
```

| Field | Type | Required | Rules |
|---|---|---|---|
| `name` | string | yes | ≤ 100, not blank |
| `salonName` | string | yes | ≤ 100, not blank |
| `district` | string | yes | ≤ 50, not blank. Free text — a new value just appears in `/api/districts` |
| `address` | string | yes | ≤ 200, not blank |
| `phone` | string | no | Uzbek mobile if present; may be `null` |
| `bio` | string | no | ≤ 1000 |
| `experienceYears` | int | no | 0–70. `null` → stored as `0` |
| `imageUrl` | string | no | ≤ 500. Just a URL string — **there is no file upload endpoint** |
| `workStart` | `"HH:mm"` | yes | Must be strictly before `workEnd` |
| `workEnd` | `"HH:mm"` | yes | |

**Response `201`** — the created `BarberDetail`. A new barber starts with `rating: 0`,
`reviewsCount: 0`, `services: []`, `startingPrice: null`.

**Errors:** `400` validation, `400` `Ish vaqti boshlanishi tugashidan oldin bo'lishi kerak`,
`401`, `403`.

### `PUT /api/admin/barbers/{id}` 👑 → `200`

Same body as `POST`. **It is a full replace** — every optional field you leave out is set to
`null` (or `0` for `experienceYears`). Always send the complete object. `rating`, `reviewsCount`
and `active` are not touched.

**Errors:** `400`, `401`, `403`, `404` `Sartarosh topilmadi`. Works on deactivated barbers too.

### `DELETE /api/admin/barbers/{id}` 👑 → `204`

Soft delete: sets `active = false`. The barber disappears from the public catalogue and from
`/api/districts`, but existing bookings and reviews are kept. There is no way to re-activate a
barber through the API.

**Errors:** `401`, `403`, `404` `Sartarosh topilmadi`.

### `POST /api/admin/barbers/{id}/services` 👑 → `201`

**Request**

```json
{ "title": "Bolalar sochi olish", "priceUzs": 40000, "durationMinutes": 25 }
```

| Field | Type | Required | Rules |
|---|---|---|---|
| `title` | string | yes | ≤ 100, not blank |
| `priceUzs` | int | yes | 0 – 10 000 000 |
| `durationMinutes` | int | yes | 5 – 480 |

**Response `201`** — the created `ServiceItem`.

**Errors:** `400`, `401`, `403`, `404` `Sartarosh topilmadi`.

### `PUT /api/admin/barbers/{id}/services/{serviceId}` 👑 → `200`

Same body. Full replace, and it also re-activates a previously removed service. Existing
bookings keep their snapshotted old price.

**Errors:** `400`, `401`, `403`, `404` `Xizmat topilmadi` (also when the service belongs to a
different barber).

### `DELETE /api/admin/barbers/{id}/services/{serviceId}` 👑 → `204`

Soft delete: `active = false`. It vanishes from the menu; past bookings are unaffected.

**Errors:** `401`, `403`, `404` `Xizmat topilmadi`.

### `GET /api/admin/bookings` 👑

Every booking in the system, filterable.

| Param | Type | Required | Notes |
|---|---|---|---|
| `date` | `yyyy-MM-dd` | no | Exact day |
| `barberId` | int64 | no | |
| `status` | enum | no | **UPPERCASE**: `CONFIRMED` \| `COMPLETED` \| `CANCELLED` |

No filters → all bookings. Ordered by `appointmentDate` then `startTime`, both ascending.

Example: `GET /api/admin/bookings?date=2026-12-01&barberId=1&status=CONFIRMED`

**Response `200 OK`** — array of `Booking`.

> The `status` **filter** takes the stored uppercase value, while `Booking.status` in the
> **response** is lowercase. Filtering by `CONFIRMED` can therefore return items whose
> `status` reads `"completed"` — the stored value is still `CONFIRMED` but the appointment time
> has passed and the response reports the effective status. See §16.

**Errors:** `400` `Parametr 'status' noto'g'ri qiymatga ega` (bad enum or bad date), `401`, `403`.

### `PATCH /api/admin/bookings/{id}/status` 👑 → `200`

Force a booking's outcome — e.g. the client never showed up.

**Request**

```json
{ "status": "COMPLETED" }
```

| Field | Type | Required | Values |
|---|---|---|---|
| `status` | enum | yes | `COMPLETED` or `CANCELLED` (uppercase) |

**Response `200 OK`** — the updated `Booking` (with lowercase `status`).

**Errors**

| Code | `detail` | When |
|---|---|---|
| `400` | — | `status` missing or not a valid enum value |
| `401` / `403` | | Not an admin |
| `404` | `Buyurtma topilmadi` | Unknown booking |
| `409` | `Faqat tasdiqlangan buyurtma holatini o'zgartirish mumkin` | The stored status isn't `CONFIRMED` any more |

---

## 12. Data models

Every response object the API can return. `?` marks a nullable field — it is always present in
the JSON, with the value `null`.

### `AuthResponse`

Returned by register and login.

| Field | Type | Null? | Notes |
|---|---|---|---|
| `accessToken` | string | no | JWT. Put it in `Authorization: Bearer <token>` |
| `tokenType` | string | no | Always `"Bearer"` |
| `expiresIn` | int64 | no | Lifetime in **seconds** (`604800` = 7 days), not an expiry timestamp |
| `user` | `User` | no | |

### `User`

| Field | Type | Null? | Notes |
|---|---|---|---|
| `id` | int64 | no | |
| `fullName` | string | no | |
| `phone` | string | no | Always normalized `+998XXXXXXXXX` |
| `role` | string | no | `"CLIENT"` or `"ADMIN"` — **uppercase** |

### `BarberSummary` — list item

| Field | Type | Null? | Notes |
|---|---|---|---|
| `id` | int64 | no | |
| `name` | string | no | The barber's own name |
| `salonName` | string | no | Shop name |
| `district` | string | no | |
| `address` | string | no | |
| `rating` | double | no | `0.0`–`5.0`, one decimal. `0.0` means no reviews yet |
| `reviewsCount` | int | no | |
| `imageUrl` | string | **yes** | Absolute URL. Show a placeholder when `null` |
| `experienceYears` | int | no | `0` if unknown |
| `startingPrice` | int | **yes** | Cheapest active service, in UZS. `null` = no services |
| `availableServices` | int64[] | no | Active service **IDs** only. Can be `[]` |

### `BarberDetail` — profile

| Field | Type | Null? | Notes |
|---|---|---|---|
| `id` | int64 | no | |
| `name` | string | no | |
| `salonName` | string | no | |
| `district` | string | no | |
| `address` | string | no | |
| `phone` | string | **yes** | `+998XXXXXXXXX`. Hide the call button when `null` |
| `bio` | string | **yes** | Up to 1000 chars, Uzbek text |
| `rating` | double | no | |
| `reviewsCount` | int | no | |
| `imageUrl` | string | **yes** | |
| `experienceYears` | int | no | |
| `workStart` | `"HH:mm"` | no | Opening time |
| `workEnd` | `"HH:mm"` | no | Closing time |
| `startingPrice` | int | **yes** | |
| `services` | `ServiceItem[]` | no | Active services only; may be `[]` |

### `ServiceItem`

| Field | Type | Null? | Notes |
|---|---|---|---|
| `id` | int64 | no | In a booking's `services`, this is the id the service **had when booked** |
| `title` | string | no | |
| `priceUzs` | int | no | So'm, no decimals |
| `durationMinutes` | int | no | 5–480 |

### `DaySlots`

| Field | Type | Null? | Notes |
|---|---|---|---|
| `barberId` | int64 | no | |
| `date` | `yyyy-MM-dd` | no | Echoes the requested date |
| `slotMinutes` | int | no | Grid step; `30` |
| `requiredMinutes` | int | no | Minutes the booking will block (rounded up to 30) |
| `slots` | `TimeSlot[]` | no | Whole working day; never empty for a valid barber |

### `TimeSlot`

| Field | Type | Null? | Notes |
|---|---|---|---|
| `time` | `"HH:mm"` | no | Pass verbatim as `slotTime` |
| `isAvailable` | bool | no | JSON key is exactly `isAvailable` |
| `period` | string | no | `"morning"` \| `"afternoon"` \| `"evening"` |

### `Booking`

| Field | Type | Null? | Notes |
|---|---|---|---|
| `bookingId` | int64 | no | Note the name — **not** `id` |
| `barber` | `BookingBarber` | no | Embedded snapshot of the barber |
| `services` | `ServiceItem[]` | no | Snapshot taken at booking time |
| `appointmentDate` | `yyyy-MM-dd` | no | |
| `slotTime` | `"HH:mm"` | no | Start time |
| `endTime` | `"HH:mm"` | no | `slotTime + requiredMinutes` (the reserved block) |
| `clientName` | string | no | Who the appointment is for |
| `clientPhone` | string | no | `+998XXXXXXXXX` |
| `notes` | string | **yes** | |
| `totalPrice` | int | no | Sum of the snapshotted service prices, UZS |
| `totalDuration` | int | no | Sum of the snapshotted durations — can be **less** than `endTime - slotTime` |
| `status` | string | no | `"confirmed"` \| `"completed"` \| `"cancelled"` — **lowercase** |
| `canCancel` | bool | no | Drive the Cancel button off this |
| `canReview` | bool | no | Drive the Rate button off this |
| `createdAt` | ISO-8601 UTC | no | e.g. `"2026-11-29T10:55:02.811214Z"` (microseconds) |

There is no `cancelledAt` in the response, and no `userId` — a booking you can read is yours.

### `BookingBarber` — barber inside a booking

| Field | Type | Null? | Notes |
|---|---|---|---|
| `id` | int64 | no | |
| `name` | string | no | |
| `salonName` | string | no | |
| `district` | string | no | |
| `address` | string | no | |
| `phone` | string | **yes** | |
| `imageUrl` | string | **yes** | |
| `rating` | double | no | Current rating, not the one at booking time |

Note: this is **not** the same shape as `BarberSummary` — no `reviewsCount`,
no `experienceYears`, no `startingPrice`, no `availableServices`.

### `Review`

| Field | Type | Null? | Notes |
|---|---|---|---|
| `id` | int64 | no | |
| `bookingId` | int64 | no | |
| `rating` | int | no | 1–5 |
| `comment` | string | **yes** | |
| `authorName` | string | no | Reviewer's `fullName` |
| `createdAt` | ISO-8601 UTC | no | |

### `Problem` — every error body

| Field | Type | Present? | Notes |
|---|---|---|---|
| `detail` | string | always | **The message to show the user.** Uzbek for app errors, English for framework ones |
| `status` | int | always | Mirrors the HTTP status |
| `title` | string | always | HTTP reason phrase, English: `"Bad Request"`, `"Conflict"`, … Don't show it |
| `errors` | map<string,string> | validation errors only | field name → message |
| `type` | string | **401 / 403 only** | `"about:blank"` |
| `instance` | string | **401 / 403 only** | The request path, e.g. `"/api/bookings/my"` |

> The body has **two shapes**. Errors raised by the application (400 / 404 / 409 / 500 and all
> validation errors) carry only `detail`, `status`, `title` and sometimes `errors`. The `401`
> and `403` produced by the security layer additionally carry `type` and `instance`. Parse
> `type` and `instance` as optional, and key all your logic off the HTTP status and `detail`.

---

## 13. Enums

| Enum | Where | Values | Case |
|---|---|---|---|
| Role | `User.role` | `CLIENT`, `ADMIN` | UPPERCASE |
| Booking status (response) | `Booking.status` | `confirmed`, `completed`, `cancelled` | lowercase |
| Booking status (admin request) | `GET /api/admin/bookings?status=`, `PATCH .../status` body | `CONFIRMED`, `COMPLETED`, `CANCELLED` | UPPERCASE |
| Slot period | `TimeSlot.period` | `morning`, `afternoon`, `evening` | lowercase |
| Barber sort | `GET /api/barbers?sort=` | `rating`, `reviews`, `name`, `price` | lowercase |
| Booking scope | `GET /api/bookings/my?scope=` | `active`, `past`, `all` | lowercase |

Parse unknown enum values defensively — treat an unrecognised status as "unknown" rather than
crashing.

---

## 14. Validation rules

When a request body fails validation you get `400` with `detail: "Kiritilgan ma'lumotlar
noto'g'ri"` and an `errors` map keyed by **field name**. Use the keys to highlight the right
input; the messages are a mix of Uzbek (custom rules) and the framework's English defaults, so
**prefer your own localized strings over displaying `errors` values raw**.

### `POST /api/auth/register`

| Field | Rule | Message on failure |
|---|---|---|
| `fullName` | required | `must not be blank` |
| `fullName` | 3–100 chars | `Ismingizni to'liq kiriting` |
| `phone` | required | `must not be blank` |
| `phone` | valid Uzbek mobile | `Telefon raqami +998XXXXXXXXX formatida bo'lishi kerak` |
| `password` | required | `must not be blank` |
| `password` | 6–64 chars | `Parol kamida 6 ta belgidan iborat bo'lishi kerak` |

### `POST /api/auth/login`

| Field | Rule | Message |
|---|---|---|
| `phone` | required / valid Uzbek mobile | `must not be blank` / `Telefon raqami +998XXXXXXXXX formatida bo'lishi kerak` |
| `password` | required | `must not be blank` |

### `PUT /api/users/me`

| Field | Rule | Message |
|---|---|---|
| `fullName` | required | `must not be blank` |
| `fullName` | 3–100 chars | `Ismingizni to'liq kiriting` |

### `POST /api/bookings`

| Field | Rule | Message |
|---|---|---|
| `barberId` | required | `must not be null` |
| `serviceIds` | at least one element | `Kamida bitta xizmatni tanlang` |
| `date` | required, `yyyy-MM-dd` | `must not be null` |
| `slotTime` | required | `must not be blank` |
| `slotTime` | `HH:mm` format | `Vaqt HH:mm formatida bo'lishi kerak` |
| `clientName` | required | `must not be blank` |
| `clientName` | 3–100 chars | `Ismingizni to'liq kiriting` |
| `clientPhone` | required | `must not be blank` |
| `clientPhone` | valid Uzbek mobile | `Telefon raqami +998XXXXXXXXX formatida bo'lishi kerak` |
| `notes` | ≤ 500 chars | `size must be between 0 and 500` |

### `POST /api/bookings/{id}/review`

| Field | Rule | Message |
|---|---|---|
| `rating` | required | `must not be null` |
| `rating` | ≥ 1 | `must be greater than or equal to 1` |
| `rating` | ≤ 5 | `must be less than or equal to 5` |
| `comment` | ≤ 1000 chars | `size must be between 0 and 1000` |

### `POST` / `PUT /api/admin/barbers`

| Field | Rule |
|---|---|
| `name`, `salonName` | required, ≤ 100 |
| `district` | required, ≤ 50 |
| `address` | required, ≤ 200 |
| `phone` | optional; valid Uzbek mobile if present |
| `bio` | optional, ≤ 1000 |
| `experienceYears` | optional, 0–70 |
| `imageUrl` | optional, ≤ 500 |
| `workStart`, `workEnd` | required, `HH:mm`, and `workStart < workEnd` (otherwise a separate `400` with `detail: Ish vaqti boshlanishi tugashidan oldin bo'lishi kerak`) |

### `POST` / `PUT /api/admin/barbers/{id}/services`

| Field | Rule |
|---|---|
| `title` | required, ≤ 100 |
| `priceUzs` | required, 0 – 10 000 000 |
| `durationMinutes` | required, 5 – 480 |

Client-side validation worth mirroring, so the user never sees a round trip fail:
name ≥ 3 chars, password ≥ 6 chars, phone 9 digits after `+998`, at least one service selected,
rating 1–5.

---

## 15. Error handling

Every error is `Content-Type: application/problem+json`. There are **two body shapes** — these
are copied verbatim from a running server, so parse accordingly.

**(a) Application errors** — 400, 404, 409, 500, and all validation failures. Only three keys,
in this order, with **no `type` and no `instance`**:

```json
{
  "detail": "Bu vaqt allaqachon band. Iltimos, boshqa vaqtni tanlang",
  "status": 409,
  "title": "Conflict"
}
```

Validation failures add an `errors` object keyed by field name:

```json
{
  "detail": "Kiritilgan ma'lumotlar noto'g'ri",
  "status": 400,
  "title": "Bad Request",
  "errors": {
    "clientName": "Ismingizni to'liq kiriting",
    "clientPhone": "Telefon raqami +998XXXXXXXXX formatida bo'lishi kerak",
    "serviceIds": "Kamida bitta xizmatni tanlang"
  }
}
```

**(b) Security errors** — 401 and 403 only. Five keys, including `type` and `instance`:

```json
{
  "type": "about:blank",
  "title": "Unauthorized",
  "status": 401,
  "detail": "Avtorizatsiyadan o'tish talab qilinadi",
  "instance": "/api/bookings/my"
}
```

Read `detail` for the message and the HTTP status for the logic. Treat `type`, `instance` and
`errors` as optional — never assume they're there.

### What each status means for the UI

| Code | Meaning | What the app should do |
|---|---|---|
| `400` | Bad input or a broken business precondition (past date, bad slot, unknown service) | Show `detail`; if `errors` is present, mark those fields |
| `401` | No token, malformed token, expired token, wrong credentials on login — **or a path that doesn't exist** | Clear the stored token, go to the login screen. (On the login call itself, just show `detail`) |
| `403` | Logged in but not allowed (client token on `/api/admin/**`, reviewing someone else's booking) | Show `detail`; don't retry |
| `404` | Doesn't exist, is deactivated, **or belongs to someone else** | Show `detail`, pop the screen, refresh the list |
| `405` | Wrong HTTP method for that path | Bug in the client |
| `409` | Conflict with current state: slot taken, phone already registered, already reviewed, not cancellable | Show `detail` and refresh the relevant data — this is a race, not a client bug |
| `415` | Missing or wrong `Content-Type` | Bug in the client — send `application/json` |
| `500` | `Serverda kutilmagan xatolik yuz berdi` | Generic retry message; the real cause is only in the server log |

### Complete catalogue of `detail` messages

| `detail` | Status | Endpoints |
|---|---|---|
| `Kiritilgan ma'lumotlar noto'g'ri` | 400 | any endpoint with a body |
| `Parametr '<name>' noto'g'ri qiymatga ega` | 400 | bad query param type (`date`, `status`, `barberId`) |
| `sort quyidagilardan biri bo'lishi kerak: rating, reviews, name, price` | 400 | `GET /api/barbers` |
| `scope quyidagilardan biri bo'lishi kerak: active, past, all` | 400 | `GET /api/bookings/my` |
| `O'tgan sanani tanlab bo'lmaydi` | 400 | slots, create booking |
| `Faqat 30 kun oldinga band qilish mumkin` | 400 | slots, create booking |
| `Tanlangan xizmat ushbu sartaroshda mavjud emas` | 400 | slots, create booking |
| `Vaqt 30 daqiqalik slotga mos bo'lishi kerak` | 400 | create booking |
| `Tanlangan vaqt sartaroshning ish vaqtiga to'g'ri kelmaydi` | 400 | create booking |
| `O'tib ketgan vaqtni band qilib bo'lmaydi` | 400 | create booking |
| `Ish vaqti boshlanishi tugashidan oldin bo'lishi kerak` | 400 | admin create/update barber |
| `Telefon raqami yoki parol noto'g'ri` | 401 | login |
| `Avtorizatsiyadan o'tish talab qilinadi` | 401 | any protected endpoint |
| `Bu amal uchun ruxsat yo'q` | 403 | `/api/admin/**` with a client token |
| `Faqat buyurtma egasi baho qo'yishi mumkin` | 403 | create review |
| `Sartarosh topilmadi` | 404 | barber detail, services, slots, reviews, create booking, admin barber ops |
| `Xizmat topilmadi` | 404 | admin service update/delete |
| `Buyurtma topilmadi` | 404 | booking get/cancel/review, admin status |
| `Foydalanuvchi topilmadi` | 404 | profile, create booking |
| `Bu telefon raqami allaqachon ro'yxatdan o'tgan` | 409 | register |
| `Bu vaqt allaqachon band. Iltimos, boshqa vaqtni tanlang` | 409 | create booking |
| `Faqat kelgusi tasdiqlangan buyurtmani bekor qilish mumkin` | 409 | cancel |
| `Baho faqat yakunlangan buyurtma uchun qo'yiladi` | 409 | create review |
| `Bu buyurtma uchun baho allaqachon qo'yilgan` | 409 | create review |
| `Faqat tasdiqlangan buyurtma holatini o'zgartirish mumkin` | 409 | admin status update |
| `Ma'lumotlar ziddiyati: yozuv allaqachon mavjud` | 409 | database constraint hit |
| `Serverda kutilmagan xatolik yuz berdi` | 500 | anywhere |

### Framework-level messages (English, not Uzbek)

A few errors come from Spring itself rather than the app, and their `detail` is **English** —
don't show these to users, they only appear when the client is built wrong:

| `detail` | Status | Cause |
|---|---|---|
| `Required parameter 'date' is not present.` | 400 | Missing required query param |
| `Method 'DELETE' is not supported.` | 405 | Wrong HTTP method for the path |
| `Content-Type 'application/x-www-form-urlencoded;charset=UTF-8' is not supported.` | 415 | Forgot `Content-Type: application/json` |
| JSON parse messages | 400 | Malformed body, or a bad enum value in the body |

Everything in the table above this one is Uzbek and written for end users, so showing those
`detail` strings directly in a SnackBar is fine. `title` is always an English HTTP reason
phrase — never show it. A safe rule: show `detail` for 400/401/403/404/409, and your own
generic message for 405/415/500.

---

## 16. Business rules the UI must respect

### Booking lifecycle

```
                    POST /api/bookings
                           │
                           ▼
                     ┌───────────┐
                     │ confirmed │  canCancel: true (while start is in the future)
                     └─────┬─────┘
            ┌──────────────┴──────────────┐
            │                             │
  PATCH /{id}/cancel              appointment end time passes
  (or admin → CANCELLED)          (or admin → COMPLETED)
            │                             │
            ▼                             ▼
      ┌───────────┐                 ┌───────────┐
      │ cancelled │                 │ completed │  canReview: true (once)
      └───────────┘                 └───────────┘
```

`cancelled` and `completed` are terminal. There is no "pending", no barber-side acceptance step,
and no rescheduling — to move an appointment the user cancels and books again.

### Status is computed, not just stored

A booking still stored as `CONFIRMED` whose `endTime` has passed is reported as
`"completed"` immediately, even before the background job (every 5 minutes) rewrites the
database. So:

- `Booking.status` in a response is always the **effective** status — trust it.
- Don't recompute "is it over?" on the device. The server uses Tashkent time; a device with a
  wrong clock or another timezone would disagree.
- The one place to be careful is the admin `?status=` filter, which matches the *stored* value.

### Slot and duration arithmetic

- The grid step is 30 minutes; `slotTime` must be `:00` or `:30`.
- A booking blocks `requiredMinutes` = sum of service durations **rounded up** to 30, minimum 30.
- `endTime = slotTime + requiredMinutes`. `totalDuration` is the real work time and may be less.
- Only `CONFIRMED` bookings block slots.
- Booking window: today … today + 30 days, inclusive.
- Same-day booking is allowed for any slot strictly in the future.

### Concurrency

The barber's row is locked while a booking is written, so two clients cannot take the same slot.
The second one gets `409`. The correct recovery is: re-fetch `/slots`, let the user pick again.
Treat `isAvailable: true` as "free a moment ago", never as a reservation.

### Reviews

- One review per booking, only by the booking's owner, only after it is completed.
- `canReview` already encodes all of that.
- Posting a review recomputes the barber's `rating` (running average, one decimal) and
  increments `reviewsCount`.
- Reviews cannot be edited or deleted.

### Soft deletes

Deactivated barbers and removed services vanish from the catalogue but remain inside existing
bookings, which carry a price/title snapshot. So a booking can reference a service that no longer
appears in any menu — render it from the booking's own `services` array, never by re-looking it up.

---

## 17. Screen → endpoint map

| Screen | Calls |
|---|---|
| Splash | Read the stored token → `GET /api/users/me`. `200` → home, `401` → login |
| Login | `POST /api/auth/login` |
| Register | `POST /api/auth/register` |
| Home (barber list) | `GET /api/districts` once for the dropdown; `GET /api/barbers?district=&q=&sort=` on every filter change (debounce `q` ~300 ms) |
| Barber detail | `GET /api/barbers/{id}` (profile + menu in one call); `GET /api/barbers/{id}/reviews` for the reviews tab |
| Service selection | No call — use `services` from the detail response; total the prices locally for display |
| Slot picker | `GET /api/barbers/{id}/slots?date=…&serviceIds=…` — re-call on date change **and** on service-selection change; group by `period` |
| Checkout | Prefill `clientName`/`clientPhone` from `GET /api/users/me`; `POST /api/bookings` on confirm |
| Booking success | Use the `Booking` returned by `POST /api/bookings` — no extra fetch needed |
| My bookings — "Faol" | `GET /api/bookings/my?scope=active` |
| My bookings — "Tarix" | `GET /api/bookings/my?scope=past` |
| Booking detail / ticket | `GET /api/bookings/{id}`, or reuse the list item |
| Cancel dialog | `PATCH /api/bookings/{id}/cancel` — show only if `canCancel` |
| Rate dialog | `POST /api/bookings/{id}/review` — show only if `canReview` |
| Profile | `GET /api/users/me`; `PUT /api/users/me` to rename. Logout = delete the local token |
| Admin: barbers | `GET/POST/PUT/DELETE /api/admin/barbers…` |
| Admin: day schedule | `GET /api/admin/bookings?date=…`; `PATCH /api/admin/bookings/{id}/status` |

### Minimal happy path with curl

```bash
TOKEN=$(curl -s -X POST http://localhost:8080/api/auth/register -H 'Content-Type: application/json' -d '{"fullName":"Jasur Karimov","phone":"901234567","password":"parol12345"}' | sed -n 's/.*"accessToken":"\([^"]*\)".*/\1/p')
```

```bash
curl -s "http://localhost:8080/api/barbers?sort=rating"
```

```bash
curl -s "http://localhost:8080/api/barbers/1/slots?date=$(date -v+1d +%Y-%m-%d)&serviceIds=1,2"
```

```bash
curl -s -X POST http://localhost:8080/api/bookings -H "Authorization: Bearer $TOKEN" -H 'Content-Type: application/json' -d "{\"barberId\":1,\"serviceIds\":[1,2],\"date\":\"$(date -v+1d +%Y-%m-%d)\",\"slotTime\":\"15:30\",\"clientName\":\"Jasur Karimov\",\"clientPhone\":\"+998901234567\",\"notes\":null}"
```

```bash
curl -s "http://localhost:8080/api/bookings/my?scope=active" -H "Authorization: Bearer $TOKEN"
```

---

## 18. Dart / Flutter integration

Drop-in models and a client matching the contract above. Pure `dart:convert` +
`package:http` — no code generation.

```yaml
# pubspec.yaml
dependencies:
  http: ^1.2.0
  flutter_secure_storage: ^9.2.2   # for the token
```

### Models

```dart
// lib/api/models.dart

class AuthResult {
  final String accessToken;
  final String tokenType;
  final int expiresIn; // seconds
  final AppUser user;

  AuthResult.fromJson(Map<String, dynamic> j)
      : accessToken = j['accessToken'] as String,
        tokenType = j['tokenType'] as String,
        expiresIn = (j['expiresIn'] as num).toInt(),
        user = AppUser.fromJson(j['user'] as Map<String, dynamic>);
}

class AppUser {
  final int id;
  final String fullName;
  final String phone;
  final String role; // CLIENT | ADMIN

  bool get isAdmin => role == 'ADMIN';

  AppUser.fromJson(Map<String, dynamic> j)
      : id = (j['id'] as num).toInt(),
        fullName = j['fullName'] as String,
        phone = j['phone'] as String,
        role = j['role'] as String;
}

class ServiceItem {
  final int id;
  final String title;
  final int priceUzs;
  final int durationMinutes;

  ServiceItem.fromJson(Map<String, dynamic> j)
      : id = (j['id'] as num).toInt(),
        title = j['title'] as String,
        priceUzs = (j['priceUzs'] as num).toInt(),
        durationMinutes = (j['durationMinutes'] as num).toInt();
}

class BarberSummary {
  final int id;
  final String name;
  final String salonName;
  final String district;
  final String address;
  final double rating;
  final int reviewsCount;
  final String? imageUrl;
  final int experienceYears;
  final int? startingPrice;
  final List<int> availableServices;

  BarberSummary.fromJson(Map<String, dynamic> j)
      : id = (j['id'] as num).toInt(),
        name = j['name'] as String,
        salonName = j['salonName'] as String,
        district = j['district'] as String,
        address = j['address'] as String,
        rating = (j['rating'] as num).toDouble(),
        reviewsCount = (j['reviewsCount'] as num).toInt(),
        imageUrl = j['imageUrl'] as String?,
        experienceYears = (j['experienceYears'] as num).toInt(),
        startingPrice = (j['startingPrice'] as num?)?.toInt(),
        availableServices = ((j['availableServices'] as List?) ?? const [])
            .map((e) => (e as num).toInt())
            .toList();
}

class BarberDetail {
  final int id;
  final String name;
  final String salonName;
  final String district;
  final String address;
  final String? phone;
  final String? bio;
  final double rating;
  final int reviewsCount;
  final String? imageUrl;
  final int experienceYears;
  final String workStart; // "09:00"
  final String workEnd;   // "21:00"
  final int? startingPrice;
  final List<ServiceItem> services;

  BarberDetail.fromJson(Map<String, dynamic> j)
      : id = (j['id'] as num).toInt(),
        name = j['name'] as String,
        salonName = j['salonName'] as String,
        district = j['district'] as String,
        address = j['address'] as String,
        phone = j['phone'] as String?,
        bio = j['bio'] as String?,
        rating = (j['rating'] as num).toDouble(),
        reviewsCount = (j['reviewsCount'] as num).toInt(),
        imageUrl = j['imageUrl'] as String?,
        experienceYears = (j['experienceYears'] as num).toInt(),
        workStart = j['workStart'] as String,
        workEnd = j['workEnd'] as String,
        startingPrice = (j['startingPrice'] as num?)?.toInt(),
        services = ((j['services'] as List?) ?? const [])
            .map((e) => ServiceItem.fromJson(e as Map<String, dynamic>))
            .toList();
}

enum SlotPeriod { morning, afternoon, evening, unknown }

class TimeSlot {
  final String time; // "15:30"
  final bool isAvailable;
  final SlotPeriod period;

  TimeSlot.fromJson(Map<String, dynamic> j)
      : time = j['time'] as String,
        isAvailable = j['isAvailable'] as bool,
        period = switch (j['period'] as String?) {
          'morning' => SlotPeriod.morning,
          'afternoon' => SlotPeriod.afternoon,
          'evening' => SlotPeriod.evening,
          _ => SlotPeriod.unknown,
        };
}

class DaySlots {
  final int barberId;
  final DateTime date;
  final int slotMinutes;
  final int requiredMinutes;
  final List<TimeSlot> slots;

  DaySlots.fromJson(Map<String, dynamic> j)
      : barberId = (j['barberId'] as num).toInt(),
        date = DateTime.parse(j['date'] as String),
        slotMinutes = (j['slotMinutes'] as num).toInt(),
        requiredMinutes = (j['requiredMinutes'] as num).toInt(),
        slots = ((j['slots'] as List?) ?? const [])
            .map((e) => TimeSlot.fromJson(e as Map<String, dynamic>))
            .toList();

  List<TimeSlot> of(SlotPeriod p) => slots.where((s) => s.period == p).toList();
}

class BookingBarber {
  final int id;
  final String name;
  final String salonName;
  final String district;
  final String address;
  final String? phone;
  final String? imageUrl;
  final double rating;

  BookingBarber.fromJson(Map<String, dynamic> j)
      : id = (j['id'] as num).toInt(),
        name = j['name'] as String,
        salonName = j['salonName'] as String,
        district = j['district'] as String,
        address = j['address'] as String,
        phone = j['phone'] as String?,
        imageUrl = j['imageUrl'] as String?,
        rating = (j['rating'] as num).toDouble();
}

enum BookingStatus { confirmed, completed, cancelled, unknown }

class Booking {
  final int bookingId;
  final BookingBarber barber;
  final List<ServiceItem> services;
  final DateTime appointmentDate;
  final String slotTime; // "15:30"
  final String endTime;  // "16:30"
  final String clientName;
  final String clientPhone;
  final String? notes;
  final int totalPrice;
  final int totalDuration;
  final BookingStatus status;
  final bool canCancel;
  final bool canReview;
  final DateTime createdAt;

  Booking.fromJson(Map<String, dynamic> j)
      : bookingId = (j['bookingId'] as num).toInt(),
        barber = BookingBarber.fromJson(j['barber'] as Map<String, dynamic>),
        services = ((j['services'] as List?) ?? const [])
            .map((e) => ServiceItem.fromJson(e as Map<String, dynamic>))
            .toList(),
        appointmentDate = DateTime.parse(j['appointmentDate'] as String),
        slotTime = j['slotTime'] as String,
        endTime = j['endTime'] as String,
        clientName = j['clientName'] as String,
        clientPhone = j['clientPhone'] as String,
        notes = j['notes'] as String?,
        totalPrice = (j['totalPrice'] as num).toInt(),
        totalDuration = (j['totalDuration'] as num).toInt(),
        status = switch (j['status'] as String?) {
          'confirmed' => BookingStatus.confirmed,
          'completed' => BookingStatus.completed,
          'cancelled' => BookingStatus.cancelled,
          _ => BookingStatus.unknown,
        },
        canCancel = j['canCancel'] as bool,
        canReview = j['canReview'] as bool,
        createdAt = DateTime.parse(j['createdAt'] as String).toLocal();
}

class Review {
  final int id;
  final int bookingId;
  final int rating;
  final String? comment;
  final String authorName;
  final DateTime createdAt;

  Review.fromJson(Map<String, dynamic> j)
      : id = (j['id'] as num).toInt(),
        bookingId = (j['bookingId'] as num).toInt(),
        rating = (j['rating'] as num).toInt(),
        comment = j['comment'] as String?,
        authorName = j['authorName'] as String,
        createdAt = DateTime.parse(j['createdAt'] as String).toLocal();
}
```

### Error type

```dart
// lib/api/api_exception.dart
import 'dart:convert';

class ApiException implements Exception {
  final int status;
  final String message;                   // problem.detail — safe to show
  final Map<String, String> fieldErrors;  // problem.errors

  ApiException(this.status, this.message, [this.fieldErrors = const {}]);

  bool get isUnauthorized => status == 401;
  bool get isForbidden => status == 403;
  bool get isNotFound => status == 404;
  bool get isConflict => status == 409;   // slot taken, already reviewed, …

  factory ApiException.fromResponse(int status, String body) {
    try {
      final j = jsonDecode(body) as Map<String, dynamic>;
      final raw = (j['errors'] as Map?) ?? const {};
      return ApiException(
        status,
        (j['detail'] as String?) ?? 'Xatolik yuz berdi',
        raw.map((k, v) => MapEntry(k.toString(), v.toString())),
      );
    } catch (_) {
      return ApiException(status, 'Xatolik yuz berdi ($status)');
    }
  }

  @override
  String toString() => message;
}
```

### Client

```dart
// lib/api/api_client.dart
import 'dart:convert';
import 'dart:io' show Platform;
import 'package:http/http.dart' as http;

import 'api_exception.dart';
import 'models.dart';

class ApiClient {
  ApiClient({String? baseUrl, this.onUnauthorized})
      : baseUrl = baseUrl ?? _defaultBaseUrl();

  final String baseUrl;
  final void Function()? onUnauthorized; // e.g. clear token + go to login
  String? _token;

  static String _defaultBaseUrl() {
    if (Platform.isAndroid) return 'http://10.0.2.2:8080';
    return 'http://localhost:8080';
  }

  void setToken(String? token) => _token = token;

  Map<String, String> get _headers => {
        'Content-Type': 'application/json; charset=utf-8',
        'Accept': 'application/json',
        if (_token != null) 'Authorization': 'Bearer $_token',
      };

  Future<dynamic> _send(
    String method,
    String path, {
    Map<String, dynamic>? query,
    Object? body,
  }) async {
    var uri = Uri.parse('$baseUrl$path');
    if (query != null) {
      final params = <String, String>{};
      query.forEach((k, v) {
        if (v != null) params[k] = '$v';
      });
      if (params.isNotEmpty) uri = uri.replace(queryParameters: params);
    }

    final request = http.Request(method, uri)..headers.addAll(_headers);
    if (body != null) request.body = jsonEncode(body);

    final response =
        await http.Response.fromStream(await request.send()).timeout(
      const Duration(seconds: 20),
    );

    final text = utf8.decode(response.bodyBytes);

    if (response.statusCode >= 200 && response.statusCode < 300) {
      return text.isEmpty ? null : jsonDecode(text);
    }
    if (response.statusCode == 401) onUnauthorized?.call();
    throw ApiException.fromResponse(response.statusCode, text);
  }

  // ---------- auth ----------

  Future<AuthResult> register(
          {required String fullName,
          required String phone,
          required String password}) async =>
      AuthResult.fromJson(await _send('POST', '/api/auth/register', body: {
        'fullName': fullName,
        'phone': phone,
        'password': password,
      }) as Map<String, dynamic>);

  Future<AuthResult> login(
          {required String phone, required String password}) async =>
      AuthResult.fromJson(await _send('POST', '/api/auth/login', body: {
        'phone': phone,
        'password': password,
      }) as Map<String, dynamic>);

  // ---------- profile ----------

  Future<AppUser> me() async =>
      AppUser.fromJson(await _send('GET', '/api/users/me') as Map<String, dynamic>);

  Future<AppUser> updateName(String fullName) async => AppUser.fromJson(
      await _send('PUT', '/api/users/me', body: {'fullName': fullName})
          as Map<String, dynamic>);

  // ---------- catalogue ----------

  Future<List<String>> districts() async =>
      (await _send('GET', '/api/districts') as List).cast<String>();

  Future<List<BarberSummary>> barbers(
          {String? district, String? q, String sort = 'rating'}) async =>
      (await _send('GET', '/api/barbers',
              query: {'district': district, 'q': q, 'sort': sort}) as List)
          .map((e) => BarberSummary.fromJson(e as Map<String, dynamic>))
          .toList();

  Future<BarberDetail> barber(int id) async => BarberDetail.fromJson(
      await _send('GET', '/api/barbers/$id') as Map<String, dynamic>);

  Future<List<ServiceItem>> services(int barberId) async =>
      (await _send('GET', '/api/barbers/$barberId/services') as List)
          .map((e) => ServiceItem.fromJson(e as Map<String, dynamic>))
          .toList();

  Future<DaySlots> slots(int barberId, DateTime date, List<int> serviceIds) async =>
      DaySlots.fromJson(await _send('GET', '/api/barbers/$barberId/slots', query: {
        'date': _date(date),
        if (serviceIds.isNotEmpty) 'serviceIds': serviceIds.join(','),
      }) as Map<String, dynamic>);

  Future<List<Review>> barberReviews(int barberId) async =>
      (await _send('GET', '/api/barbers/$barberId/reviews') as List)
          .map((e) => Review.fromJson(e as Map<String, dynamic>))
          .toList();

  // ---------- bookings ----------

  Future<Booking> createBooking({
    required int barberId,
    required List<int> serviceIds,
    required DateTime date,
    required String slotTime,
    required String clientName,
    required String clientPhone,
    String? notes,
  }) async =>
      Booking.fromJson(await _send('POST', '/api/bookings', body: {
        'barberId': barberId,
        'serviceIds': serviceIds,
        'date': _date(date),
        'slotTime': slotTime,
        'clientName': clientName,
        'clientPhone': clientPhone,
        'notes': notes,
      }) as Map<String, dynamic>);

  /// [scope] = 'active' | 'past' | 'all'
  Future<List<Booking>> myBookings({String scope = 'all'}) async =>
      (await _send('GET', '/api/bookings/my', query: {'scope': scope}) as List)
          .map((e) => Booking.fromJson(e as Map<String, dynamic>))
          .toList();

  Future<Booking> booking(int id) async => Booking.fromJson(
      await _send('GET', '/api/bookings/$id') as Map<String, dynamic>);

  Future<Booking> cancelBooking(int id) async => Booking.fromJson(
      await _send('PATCH', '/api/bookings/$id/cancel') as Map<String, dynamic>);

  Future<Review> reviewBooking(int id, int rating, String? comment) async =>
      Review.fromJson(await _send('POST', '/api/bookings/$id/review',
          body: {'rating': rating, 'comment': comment}) as Map<String, dynamic>);

  static String _date(DateTime d) =>
      '${d.year.toString().padLeft(4, '0')}-'
      '${d.month.toString().padLeft(2, '0')}-'
      '${d.day.toString().padLeft(2, '0')}';
}
```

### Using it in the checkout flow

```dart
Future<void> confirm() async {
  try {
    final booking = await api.createBooking(
      barberId: barber.id,
      serviceIds: selected.map((s) => s.id).toList(),
      date: chosenDate,
      slotTime: chosenSlot.time,
      clientName: nameController.text.trim(),
      clientPhone: phoneController.text.trim(),
      notes: notesController.text.trim().isEmpty ? null : notesController.text.trim(),
    );
    Navigator.pushReplacement(context, BookingSuccessScreen.route(booking));
  } on ApiException catch (e) {
    if (e.isConflict) {
      // Someone took the slot. Refresh and send the user back to the picker.
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.message)));
      await reloadSlots();
      Navigator.pop(context);
    } else if (e.fieldErrors.isNotEmpty) {
      setState(() => fieldErrors = e.fieldErrors); // highlight inputs
    } else {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.message)));
    }
  }
}
```

### Formatting helpers

```dart
String formatUzs(int amount) {
  final s = amount.toString();
  final buf = StringBuffer();
  for (var i = 0; i < s.length; i++) {
    if (i > 0 && (s.length - i) % 3 == 0) buf.write(' ');
    buf.write(s[i]);
  }
  return "${buf.toString()} so'm"; // 95000 -> "95 000 so'm"
}

/// "2026-12-01" + "15:30" as a local DateTime for display only.
DateTime appointmentAt(Booking b) {
  final parts = b.slotTime.split(':');
  return DateTime(b.appointmentDate.year, b.appointmentDate.month,
      b.appointmentDate.day, int.parse(parts[0]), int.parse(parts[1]));
}
```

---

## 19. Gotchas

Things that will cost you an hour if you don't know them up front.

1. **`bookingId`, not `id`.** The booking object is the only one that names its primary key
   differently.
2. **Booking status case flips.** Responses use lowercase (`"confirmed"`), while the admin
   `?status=` filter and the admin status-update body use UPPERCASE (`"CONFIRMED"`).
   `User.role` is also UPPERCASE.
3. **`endTime` ≠ `slotTime + totalDuration`.** `endTime` is the reserved half-hour block;
   `totalDuration` is actual work time. Showing "15:30 – 16:30 (50 min)" is correct.
4. **Always send `serviceIds` to `/slots`.** Without them the backend assumes 30 minutes and
   marks slots available that will be rejected at checkout.
5. **Re-fetch slots whenever the service selection changes**, not just on date change.
6. **IDs are numbers.** If your models declare `String id`, `json['id'] as String` throws.
   Use `int`, or `json['id'].toString()`.
7. **No pagination, no envelope.** List endpoints return a bare JSON array. Don't look for
   `{"data": …}`.
8. **No refresh token, no logout endpoint.** Token lives 7 days; on `401`, delete it and
   re-login.
9. **Password and phone cannot be changed.** `PUT /api/users/me` only takes `fullName`.
10. **Someone else's booking is a `404`, not a `403`.** Don't interpret `404` as "deleted".
11. **`409` on booking is normal**, not a bug: another client won the slot. Refresh and retry
    with a new slot.
12. **Admin `PUT` is a full replace.** Omitted optional fields become `null` (and
    `experienceYears` becomes `0`). Send the whole object.
13. **No image upload endpoint.** `imageUrl` is a plain URL string you must host elsewhere.
14. **Soft deletes mean history can reference invisible rows.** Render booked services from the
    booking's own `services` array, never by looking the id up in the current menu.
15. **Timezone.** `createdAt` is UTC with `Z`; convert with `.toLocal()`. But *business* time is
    Tashkent — `appointmentDate`/`slotTime` are already local wall-clock values, so never apply
    a timezone conversion to them.
16. **Blank strings are not null.** A blank `notes` or `comment` is stored as `null`, so the
    response may return `null` where you sent `""`.
17. **Duplicate `serviceIds` are de-duplicated**, so `[1,1]` costs the price of one.
   Deduplicate in the UI so the displayed total matches.
18. **`startingPrice` can be `null`** (barber with no services) — guard before formatting.
19. **Trailing slashes break routing.** `/api/barbers/` is not `/api/barbers`.
20. **30-day booking window.** A date picker that allows further ahead will produce a `400`.
21. **A mistyped path returns `401`, not `404`.** Unmapped routes fall through to
    `anyRequest().authenticated()`, so `GET /api/barber/1` (missing the `s`) answers
    `401 Avtorizatsiyadan o'tish talab qilinadi` even with a perfectly good token. If you get an
    unexpected `401`, check the URL before you blame the token.
22. **Posting a review changes the barber.** `rating` and `reviewsCount` update immediately, so
    refresh any barber detail or list currently on screen.

---

## 20. Seed data for development

After a fresh start, Flyway inserts these. IDs are assigned in this order, so on a clean
database barber `1` is Alisher and his services are `1`–`4`.

| id | Barber | Salon | District | Hours | Rating | Reviews | Exp. | Service ids |
|---|---|---|---|---|---|---|---|---|
| 1 | Alisher Qosimov | Barber House Chilonzor | Chilanzar | 09:00–21:00 | 4.9 | 128 | 8 | 1–4 |
| 2 | Bobur Rahimov | Gentlemen's Club | Yunusabad | 10:00–22:00 | 4.8 | 96 | 6 | 5–8 |
| 3 | Sardor Aliyev | Mahalla Barbershop | Mirzo Ulugbek | 09:00–20:00 | 4.7 | 64 | 4 | 9–12 |
| 4 | Jasur Tursunov | Sharq Sartaroshxonasi | Chilanzar | 08:00–19:00 | 4.6 | 210 | 12 | 13–16 |
| 5 | Kamron Saidov | Urban Cut | Yunusabad | 11:00–22:00 | 4.5 | 41 | 5 | 17–20 |
| 6 | Doniyor Rasulov | Campus Barber | Almazar | 09:00–21:00 | 4.4 | 37 | 3 | 21–24 |

Each barber has the same four services at their own prices:

| Service | Duration | Price range across barbers |
|---|---|---|
| Erkaklar sochi olish (haircut) | 30 min | 45 000 – 70 000 |
| Soqol tekislash (beard trim) | 20 min | 27 500 – 40 000 |
| Qirol soqol olish va issiq sochiq (royal shave) | 25 min | 37 500 – 50 000 |
| Soch yuvish va styling (wash & style) | 15 min | 12 500 – 25 000 |

Accounts:

| Role | Phone | Password |
|---|---|---|
| ADMIN | `+998900000000` | `admin12345` |
| CLIENT | register your own | — |

There are **no seeded bookings or reviews** — every barber starts with its seeded rating and
review count but an empty review list, so `GET /api/barbers/1/reviews` returns `[]` until you
create one.

Reset the database:

```bash
cd backend && docker compose down -v && ./mvnw spring-boot:run
```

```bash
cd backend && rm -rf ./data && ./mvnw spring-boot:run -Dspring-boot.run.profiles=h2
```

---

*Questions the backend can't answer today: push notifications, rescheduling, barber-side
accept/decline, image upload, password reset, pagination, and availability-per-month. None of
those endpoints exist — raise them with the backend developer before designing screens for them.*
