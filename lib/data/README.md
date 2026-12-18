# lib/data

Networking, error parsing, AI requests, and local key-value storage.

## Files
- `api_exception.dart`: Parses HTTP error bodies (`detail`, `errors`) into readable `ApiException` objects.
- `api_client.dart`: REST client for auth, districts, barbers, slots, bookings, and reviews.
- `prefs_store.dart`: `SharedPreferences` wrapper for JWT token, user cache, server URL, Gemini key, last district, and last AI note.
- `ai_service.dart`: Calls Gemini `gemini-2.5-flash` REST endpoint to generate style advice JSON.

## Main flow
`ApiClient` attaches bearer tokens and converts network or HTTP failures into `ApiException`. `AiService` validates the API key and decodes structured JSON from Gemini. `PrefsStore` keeps state persisted across restarts.

## Dependencies
Uses `models/`. Used by `lib/main.dart`, `cubit/`, `screens/`, and `test/`.
