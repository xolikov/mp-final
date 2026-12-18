# lib/theme

Shared colors, Material theme setup, and price formatting helpers.

## Files
- `app_theme.dart`: Defines `AppColors`, `AppTheme.build()`, and `formatUzs()` matching the wireframes.

## Main flow
`AppTheme.build()` configures zero-radius inputs and buttons, a black `AppBar`, and pink accent colors, applied once in `MaterialApp` inside `main.dart`.

## Dependencies
Uses no local project directories. Used by `lib/main.dart`, `screens/`, and `widgets/`.
