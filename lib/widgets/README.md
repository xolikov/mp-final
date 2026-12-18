# lib/widgets

Reusable UI building blocks shared across multiple screens.

## Files
- `app_navbar.dart`: Top black navigation bar with tab switching (`Ustalar`, `Buyurtmalar`, `AI`, `Profil`).
- `barber_card.dart`: Directory row card showing initials avatar, salon, district, rating, and starting price.
- `booking_card.dart`: Appointment card with status badge, quick call, cancel, and review actions.
- `status_badge.dart`: Sharp status label (`Tasdiqlangan`, `Yakunlangan`, `Bekor qilindi`).
- `state_views.dart`: Shared loading spinner, empty state message, and error view with retry button.

## Main flow
Screens pass model objects and callbacks into these widgets so list items and top navigation look consistent everywhere.

## Dependencies
Uses `models/`, `theme/`, and `lib/app_routes.dart`. Used by `screens/`.
