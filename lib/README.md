# lib

Root Flutter source folder for SartaroshGo.

## Files
- `main.dart`: Initializes `SharedPreferences`, `ApiClient`, `AiService`, repositories, and global Cubits.
- `app_routes.dart`: Central named route table (`onGenerateRoute`) and route argument checks.

## Main flow
`main.dart` builds the dependency graph (`PrefsStore`, `ApiClient`, `AuthCubit`, `BarbersCubit`, `BookingsCubit`, `AiCubit`), triggers initial session verification on `SplashScreen`, and hands navigation to `AppRoutes`.

## Dependencies
Uses `theme/`, `data/`, `cubit/`, `models/`, and `screens/`. Used by `test/`.
