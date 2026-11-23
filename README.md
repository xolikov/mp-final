# SartaroshGo

SartaroshGo is a Flutter barbershop booking app for Tashkent. Users can browse barbers by district, search by name or salon, pick services, choose a 30-minute time slot, submit a booking, view or cancel active bookings, leave ratings on completed visits, and ask the Gemini AI advisor for haircut notes.

## Team

Every member owns a complete vertical slice of the Flutter app (screens + Cubit + models/data/widgets + tests).

| Member | Role | Screens / Features they coded |
| --- | --- | --- |
| Abdulbosit Xolikov | Team Lead, Flutter Developer: Auth & Profile | Screens: `splash_screen`, `login_screen`, `register_screen` (form validation), `profile_screen`. State: `auth_cubit`. Data: `auth_models`, `prefs_store` (persistence across restarts), `app_routes` (named routes + arguments), `main.dart`. Tests: `prefs_store_test` |
| Otabek Abdumalikov | Flutter Developer: Barber Directory & REST API | Screens: `directory_screen`, `barber_detail_screen`. State: `barbers_cubit`, `barber_detail_cubit`. Data: `api_client`, `api_exception`, `barber`, `review`, `barber_card`. Tests: `api_client_test`, `models_test` |
| Ilnur Yamaletdinov | Flutter Developer: Booking Flow & UI System | Screens: `slots_screen`, `checkout_screen` (form validation), `booking_success_screen`. State: `slots_cubit`, `checkout_cubit`. Data/UI: `slot`, `app_theme`, `app_navbar`, `state_views` (loading / error + Retry / empty). Tests: `widget_flows_test` |
| Jaxongir Niyazmetov | Flutter Developer: My Bookings & AI Advisor | Screens: `my_bookings_screen`, `booking_detail_screen`, `ai_advisor_screen`. State: `bookings_cubit`, `ai_cubit`. Data: `ai_service` (Gemini), `booking`, `ai_suggestion`, `booking_card`, `status_badge`. Tests: `ai_service_test`, `cubits_test` |

Additional (ungraded) work: proposal and presentation (`docs/proposal.pdf`, `docs/presentation.pdf`), Spring Boot backend API contract (`docs/MOBILE_API.md`), and screen wireframes (`docs/SartaroshGo-all-screens.svg`).

## How to run

1. Start the Spring Boot backend on port `8080` (with the `h2` profile if running locally without MySQL).
2. Run Flutter from this folder:
   ```bash
   flutter pub get
   flutter run
   ```
   Optional: pass a Gemini key at build time or enter it inside the Profile or AI Advisor screen:
   ```bash
   flutter run --dart-define=GEMINI_API_KEY=your_key_here
   ```
   On Android emulator the default API base URL is `http://10.0.2.2:8080`, and on web or desktop it defaults to `http://localhost:8080`. You can also change the URL in the Profile screen.

## Tests

Run static analysis and offline unit/widget tests:
```bash
flutter analyze
flutter test
```

## Project folders

- `lib/` - App entry point, routes, theme, models, services, cubits, widgets, and screens.
- `test/` - Offline unit and widget tests using `http` MockClient and mock SharedPreferences.
- `docs/` - Proposal, presentation slides, API contract, and screen wireframes.
- `android/` - Generated Flutter Android project (manifest adds INTERNET, cleartext HTTP to the local backend, and `tel:` dial queries).
