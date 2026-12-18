# test

Offline unit and widget test suite for models, networking, persistence, Cubits, and screens.

## Files
- `models_test.dart`: Tests JSON parsing, nullable fields, initials helper, slot period grouping, and AI round-trip.
- `api_client_test.dart`: Uses `MockClient` to check query parameters, `400`/`409` error parsing, `401` callback, and network exceptions.
- `ai_service_test.dart`: Verifies empty API key rejection, Gemini JSON response parsing, and non-200 handling.
- `prefs_store_test.dart`: Verifies saving, reloading, and clearing values with mock `SharedPreferences`.
- `cubits_test.dart`: `blocTest` cases for `BarbersCubit`, `CheckoutCubit`, `BookingsCubit`, `AiCubit`, and `AuthCubit`.
- `widget_flows_test.dart`: Widget tests for directory rendering, checkout form validation, and booking tabs.

## Main flow
All tests mock HTTP (`package:http/testing.dart`) and storage (`SharedPreferences.setMockInitialValues`) so the full suite runs offline with `flutter test`.

## Dependencies
Uses `lib/` (`models/`, `data/`, `cubit/`, `screens/`, `theme/`). Not imported by production code.
