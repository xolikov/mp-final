# docs

Project planning, API contract, and UI design files for SartaroshGo.

## Files
- `proposal.pdf`: Team project proposal describing the problem, target users, and scope.
- `presentation.pdf`: Presentation slides covering the architecture, survey data, and demo plan.
- `MOBILE_API.md`: Spring Boot backend REST API specification, schemas, error rules, and seed accounts.
- `SartaroshGo-all-screens.svg`: Full wireframe and visual design reference for all mobile screens.

## Main flow
The Flutter app under `lib/` implements the screens from `SartaroshGo-all-screens.svg` and talks to the REST endpoints defined in `MOBILE_API.md`.

## Dependencies
Contains no Dart source code. Referenced by `lib/data/`, `lib/models/`, `lib/screens/`, and the root `README.md`.
