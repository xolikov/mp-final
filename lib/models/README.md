# lib/models

Plain Dart data classes matching the backend JSON payloads and AI output.

## Files
- `auth_models.dart`: `AppUser` and `AuthResult` for login, registration, and profile responses.
- `barber.dart`: `ServiceItem`, `BarberSummary`, and `BarberDetail` with initials helper.
- `slot.dart`: `SlotPeriod`, `TimeSlot`, and `DaySlots` with period grouping.
- `booking.dart`: `BookingBarber`, `BookingStatus`, `Booking`, and local `BookingDraft`.
- `review.dart`: `Review` model for barber and booking feedback.
- `ai_suggestion.dart`: `AiSuggestion` model for Gemini haircut recommendations.

## Main flow
Each model exposes `fromJson` (and `toJson` where local caching is needed) so `ApiClient`, `PrefsStore`, and `AiService` return typed objects to Cubits.

## Dependencies
Uses no other project directories (`booking.dart` imports `barber.dart`). Used by `data/`, `cubit/`, `screens/`, `widgets/`, and `test/`.
