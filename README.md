# ROUTTE

Modern Flutter travel planner for iOS and web. ROUTTE helps users create stylish local routes, preview trip stops, launch maps, manage profile preferences, and sign in with Supabase auth.

## Requirements

- Flutter SDK 3.x
- Xcode 16.x or newer for iOS
- CocoaPods
- A Supabase project with Email, Google, and Apple providers enabled

## Run

```sh
flutter pub get
flutter run
```

For iOS simulator:

```sh
flutter devices
flutter run -d <ios-simulator-id>
```

Open in Xcode:

```sh
open ios/Runner.xcworkspace
```

## Supabase Project

This app is configured for:

```text
SUPABASE_URL=https://hykhcatdsydtdhtgwrrb.supabase.co
SUPABASE_PUBLISHABLE_KEY=sb_publishable_BQ8-Q8MtMbZuQjTcwgKsaA_m9augZ5-
```

You can override these values without editing source code:

```sh
flutter run \
  --dart-define=SUPABASE_URL=https://hykhcatdsydtdhtgwrrb.supabase.co \
  --dart-define=SUPABASE_PUBLISHABLE_KEY=sb_publishable_BQ8-Q8MtMbZuQjTcwgKsaA_m9augZ5-
```

## Auth Setup

ROUTTE uses Supabase Auth. Configure these values in Supabase before testing OAuth:

- Site URL: `routte://login-callback`
- Redirect URL: `routte://login-callback`
- Enable Email provider
- Enable Google provider
- Enable Apple provider for iOS

The iOS project already includes the custom URL scheme `routte` in `ios/Runner/Info.plist`.

For Google and Apple OAuth, also add `routte://login-callback` to the allowed redirect URLs in each provider setup where required.

Supabase CLI is optional for this Flutter app. If you use it for database migrations, run:

```sh
supabase login
supabase init
supabase link --project-ref hykhcatdsydtdhtgwrrb
```

## Google Maps

The app opens Google Maps with `comgooglemaps://` on iOS when the app is installed, then falls back to the browser. The iOS project already allows querying the Google Maps URL scheme.

## Project Structure

```text
lib/
  app/                 App bootstrap and routing shell
  core/
    config/            Supabase and runtime config
    theme/             Modern ROUTTE design system
    utils/             Asset and platform helpers
  features/
    auth/              Login and OAuth flow
    onboarding/        First-run experience
    home/              Main planner dashboard
    generating/        Route loading experience
    explore/           Discovery and inspiration
    route_detail/      Generated route overview
    active_trip/       Live trip screen
    profile/           User profile and settings
    routes/            Route domain data and controller
  shared/widgets/      Reusable UI components
assets/images/         Travel imagery
ios/                   Native iOS runner
test/                  Flutter widget tests
web/                   Flutter web shell
```

## Quality Checks

```sh
flutter analyze
flutter test
flutter build ios --simulator
```

## Notes

- Native iOS OAuth requires the redirect URL above to be registered in Supabase and provider consoles.
- Apple Sign In requires a valid Apple Developer configuration when running on a physical device.
- Google Maps launch behavior depends on whether Google Maps is installed on the device.
