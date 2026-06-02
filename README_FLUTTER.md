# ROUTTE Flutter

This repository now contains a Flutter implementation of the ROUTTE travel planner alongside the original React source.

## What is included

- Feature-first Flutter structure under `lib/`
- Material 3 UI for onboarding, home, explore, route detail, active trip, and profile
- Local app state with `provider`
- Lightweight persistence with `shared_preferences`
- Original visual assets reused from `src/assets` via `assets/images`
- Google Maps handoff from active trip via `url_launcher`

## Run

Install Flutter, then run:

```bash
flutter pub get
flutter run
```

If platform folders are not present in your clone yet, generate them once:

```bash
flutter create .
flutter pub get
flutter run
```

## Structure

```text
lib/
  app/                      app shell and MaterialApp
  core/                     theme, constants, small utilities
  features/
    active_trip/            live trip flow
    explore/                POI browsing and picking
    home/                   route creation entry
    onboarding/             preference capture
    profile/                saved routes and taste profile
    route_detail/           generated route timeline
    routes/                 route domain, data, controller
  shared/widgets/           reusable app widgets
```
