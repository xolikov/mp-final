# lib/screens

All UI screens for the booking, account, and AI advisor flows.

## Files
- `splash_screen.dart`: Checks saved auth token on launch and opens the directory screen.
- `login_screen.dart`: Phone and password sign-in form with validation.
- `register_screen.dart`: Client sign-up form with `+998` phone and password confirmation.
- `directory_screen.dart`: Barber list with search bar, sort menu, and district filter chips.
- `barber_detail_screen.dart`: Barber header, bio, selectable service checkboxes, reviews, and sticky total footer.
- `slots_screen.dart`: 7-day date selector and Morning/Afternoon/Evening slot grid.
- `checkout_screen.dart`: Client info form, optional AI note prefill button, and order summary.
- `booking_success_screen.dart`: Confirmation screen showing the created booking code and summary.
- `my_bookings_screen.dart`: `Faol` and `Tarix` booking tabs with cancel and star-rating dialogs.
- `booking_detail_screen.dart`: Full appointment details, barber call link, cancel, and review actions.
- `profile_screen.dart`: User name edit form, server URL and Gemini key settings, and logout.
- `ai_advisor_screen.dart`: Face shape and hair type selector that queries Gemini and saves notes for checkout.

## Main flow
Users browse `DirectoryScreen`, pick services in `BarberDetailScreen`, choose a slot in `SlotsScreen`, confirm in `CheckoutScreen`, land on `BookingSuccessScreen`, and manage bookings in `MyBookingsScreen`.

## Dependencies
Uses `cubit/`, `data/`, `models/`, `theme/`, `widgets/`, and `lib/app_routes.dart`. Used by `lib/app_routes.dart` and `test/`.
