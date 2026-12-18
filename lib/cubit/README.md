# lib/cubit

BLoC Cubit classes and sealed state definitions for each feature.

## Files
- `auth_cubit.dart`: Session check, login, register, rename profile, logout, and 401 handling.
- `barbers_cubit.dart`: Barber directory loading with district filter persistence, search, and sort.
- `barber_detail_cubit.dart`: Single barber profile, reviews loading, and multi-service selection toggles.
- `slots_cubit.dart`: Loads available 30-minute time slots per date and selected services.
- `checkout_cubit.dart`: Submits booking requests and separates `409` slot conflicts from field errors.
- `bookings_cubit.dart`: Loads active and past bookings, cancels appointments, and submits reviews.
- `ai_cubit.dart`: Sends prompts to `AiService` and saves the latest suggestion in `PrefsStore`.

## Main flow
Screens trigger methods on Cubits, Cubits call `ApiClient` or `AiService`, update `PrefsStore` when needed, and emit sealed states listened to by `BlocBuilder` or `BlocConsumer`.

## Dependencies
Uses `data/` and `models/`. Used by `lib/main.dart`, `screens/`, and `test/`.
