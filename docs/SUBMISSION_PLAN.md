# SartaroshGo — Ideal Member File Ownership & Daily Commit Plan

> **Work Period Starts:** Monday, 23 November 2026 (Week 11)  
> **Final Deadline:** Monday, 21 December 2026, 08:00 Tashkent time (UTC+5)  
> **Live Demo:** Week 15 lab session (21–24 December 2026)

---

## 1. File Ownership by Member

Every member owns complete vertical slices (screens + cubit/state + models/data/widgets + tests) and pushes commits under their own GitHub account.

| Member | Screens (`lib/screens/`) | Cubits (`lib/cubit/`) | Data & Models (`lib/data/`, `lib/models/`, `lib/widgets/`) | Tests (`test/`) |
| --- | --- | --- | --- | --- |
| **Abdulbosit Xolikov** | `splash_screen.dart`, `login_screen.dart`, `register_screen.dart`, `profile_screen.dart` | `auth_cubit.dart` | `auth_models.dart`, `prefs_store.dart`, `app_routes.dart`, `main.dart` | `prefs_store_test.dart` |
| **Otabek Abdumalikov** | `directory_screen.dart`, `barber_detail_screen.dart` | `barbers_cubit.dart`, `barber_detail_cubit.dart` | `api_client.dart`, `api_exception.dart`, `barber.dart`, `review.dart`, `barber_card.dart` | `api_client_test.dart`, `models_test.dart` |
| **Ilnur Yamaletdinov** | `slots_screen.dart`, `checkout_screen.dart`, `booking_success_screen.dart` | `slots_cubit.dart`, `checkout_cubit.dart` | `slot.dart`, `app_theme.dart`, `app_navbar.dart`, `state_views.dart` | `widget_flows_test.dart` |
| **Jaxongir Niyazmetov** | `my_bookings_screen.dart`, `booking_detail_screen.dart`, `ai_advisor_screen.dart` | `bookings_cubit.dart`, `ai_cubit.dart` | `ai_service.dart`, `booking.dart`, `ai_suggestion.dart`, `booking_card.dart`, `status_badge.dart` | `ai_service_test.dart`, `cubits_test.dart` |

---

## 2. Ideal Weekly & Daily Commit Schedule

### Week 11 (Mon 23 Nov – Sun 29 Nov): Setup & First Meaningful Commits
*Requirement: Repo created; team, roles & app idea in `README.md`; first meaningful commit in `lib/` by every member.*

| Day | Abdulbosit Xolikov | Otabek Abdumalikov | Ilnur Yamaletdinov | Jaxongir Niyazmetov |
| --- | --- | --- | --- | --- |
| **Mon 23 Nov** | Create GitHub repo, `pubspec.yaml`, initial `README.md` | — | — | — |
| **Tue 24 Nov** | `lib/main.dart`, `lib/app_routes.dart` | `lib/data/api_exception.dart` | `lib/theme/app_theme.dart` | `lib/models/booking.dart` |
| **Thu 26 Nov** | `lib/models/auth_models.dart` | `lib/models/barber.dart` | `lib/models/slot.dart` | `lib/models/ai_suggestion.dart` |
| **Sat 28 Nov** | `lib/screens/splash_screen.dart` | `lib/models/review.dart` | `lib/widgets/app_navbar.dart` | `lib/widgets/status_badge.dart` |
| **Sun 29 Nov** | Verify all 4 members have meaningful commits before 23:59 | — | — | — |

---

### Week 12 (Mon 30 Nov – Sun 6 Dec): Screens, Navigation & Models
*Requirement: Meaningful commits by every member (screens, navigation, models).*

| Day | Abdulbosit Xolikov | Otabek Abdumalikov | Ilnur Yamaletdinov | Jaxongir Niyazmetov |
| --- | --- | --- | --- | --- |
| **Mon 30 Nov** | `lib/screens/login_screen.dart` | `lib/widgets/barber_card.dart` | `lib/widgets/state_views.dart` | `lib/widgets/booking_card.dart` |
| **Wed 2 Dec** | `lib/screens/register_screen.dart` | `lib/screens/directory_screen.dart` | `lib/screens/slots_screen.dart` | `lib/screens/my_bookings_screen.dart` |
| **Fri 4 Dec** | `lib/screens/profile_screen.dart` | `lib/screens/barber_detail_screen.dart` | `lib/screens/checkout_screen.dart` | `lib/screens/booking_detail_screen.dart` |
| **Sun 6 Dec** | Wire all named routes & route arguments in `lib/app_routes.dart` | — | `lib/screens/booking_success_screen.dart` | `lib/screens/ai_advisor_screen.dart` |

---

### Week 13 (Mon 7 Dec – Sun 13 Dec): State Management & Data
*Requirement: Meaningful commits by every member (state management, data).*

| Day | Abdulbosit Xolikov | Otabek Abdumalikov | Ilnur Yamaletdinov | Jaxongir Niyazmetov |
| --- | --- | --- | --- | --- |
| **Mon 7 Dec** | `lib/cubit/auth_cubit.dart` | `lib/data/api_client.dart` | `lib/cubit/slots_cubit.dart` | `lib/data/ai_service.dart` |
| **Wed 9 Dec** | Connect `login_screen.dart` & `register_screen.dart` to `AuthCubit` | `lib/cubit/barbers_cubit.dart` | `lib/cubit/checkout_cubit.dart` | `lib/cubit/bookings_cubit.dart` |
| **Fri 11 Dec** | Connect `profile_screen.dart` to `AuthCubit` | `lib/cubit/barber_detail_cubit.dart` | Connect `slots_screen.dart` & `checkout_screen.dart` to cubits | `lib/cubit/ai_cubit.dart` |
| **Sun 13 Dec** | Add form validation messages on auth screens | Add loading, error (Retry), and empty states to directory/detail | Add loading, error (Retry), and empty states to slots/checkout | Connect `ai_advisor_screen.dart` & bookings screens to cubits |

---

### Week 14 (Mon 14 Dec – Sun 20 Dec): Persistence, Tests & Fixes
*Requirement: Meaningful commits by every member (persistence, tests, fixes).*

| Day | Abdulbosit Xolikov | Otabek Abdumalikov | Ilnur Yamaletdinov | Jaxongir Niyazmetov |
| --- | --- | --- | --- | --- |
| **Mon 14 Dec** | `lib/data/prefs_store.dart` (persist auth/settings across restart) | `test/models_test.dart` | `test/widget_flows_test.dart` | `test/ai_service_test.dart` |
| **Wed 16 Dec** | `test/prefs_store_test.dart` | `test/api_client_test.dart` | Fix UI/navigation edge cases | `test/cubits_test.dart` |
| **Fri 18 Dec** | Update `README.md` & `lib/README.md` | Update `lib/data/README.md` & `lib/models/README.md` | Update `lib/theme/README.md` & `lib/widgets/README.md` | Update `lib/cubit/README.md`, `lib/screens/README.md`, `test/README.md` |
| **Sat 19 Dec** | End-to-end test on emulator/phone + `flutter analyze` (0 warnings) | End-to-end test + `flutter test` (all passing) | End-to-end test of booking flow | End-to-end test of bookings & AI advisor |
| **Sun 20 Dec** | **Final pre-deadline check** (all commits pushed before 23:59) | **Final pre-deadline check** | **Final pre-deadline check** | **Final pre-deadline check** |

---

### Week 15 (Mon 21 Dec – Thu 24 Dec): Submission & Live Demo
- **Mon 21 Dec, 08:00 (UTC+5):** **HARD DEADLINE.** Last commit pushed before 08:00 is graded. Submit the GitHub link to the folder containing `pubspec.yaml` + every member's full name, IDSS, and role in the course submission sheet.
- **21–24 Dec (Lab Session):** **Live Demo & Defense.** No slides—run the app live, and each member explains their own screens, cubits, and 2 questions about their code.
