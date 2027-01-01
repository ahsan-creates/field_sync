# Architecture

## Layout

```
lib/
  main.dart            ProviderScope and MaterialApp.router
  app/router.dart      go_router, sign-in guard, four-tab shell, /new-observation
  core/                theme, colors, spacing, constants, helpers
  features/<name>/     presentation (screens, widgets)
  shared/
    application/       Riverpod providers
    data/local/        Drift database and row mappers
    data/repositories/ abstract repositories and Drift implementations
    data/services/     server client, session storage, location, photos
    domain/models/     Freezed models
    widgets/           reusable widgets, with glass/ for floating layers
```

Design tokens are in `core/theme/`, and the rules for using them are in `WORKLOG.md`.

## Stack

Flutter 3.47 or newer (checked with 3.50.3), Riverpod with code generation, go_router, Freezed and json_serializable, material_ui and flex_color_scheme.

`*.g.dart` and `*.freezed.dart` are generated and committed. Regenerate with `dart run build_runner build`.

## Data flow

Screen → Riverpod provider → repository interface → Drift database. Sign-in and projects go through `ApiClient`, which renews tokens and keeps projects in the database for offline use. The server is in the `field_sync_api` repository.

Sync: `SyncController` decides when to run (new queued item, network change, sign-in, resume, button; backoff from 5 seconds to 5 minutes). `SyncEngine` uploads the queue with photos, downloads changes after a saved cursor, then removes uploaded records older than the retention setting from the phone. The latest edit wins.

Crash reporting: `CrashReporter` sends the type and stack of uncaught errors to Firebase, never messages. The build mode picks the development or production project; without the configuration files nothing is sent.

Swap implementations in `shared/application/repository_providers.dart`. The database is the source of truth; after a write, the provider that made it invalidates the others.

## Current weaknesses

- `dashboard_screen.dart` calls the project repository directly.
- Screens reload after writes instead of watching database queries, so a new writer must remember to invalidate.
- Sync runs only while the app is open.

## Decisions

| Decision | Reason |
|---|---|
| Keep the feature-first layout and Riverpod | Sound for this size; no rewrite needed |
| Drift for local storage (approved) | Queries, transactions and testable migrations |
| Settings and single values are stored as key and value | A new setting needs no migration |
| Device features sit behind a service interface | Tests run without the platform plugin |
| No position is stored as null, never 0, 0 | 0, 0 is a real place |
| Providers that write are kept alive | Actions can outlive the screen that started them |
| `observationsProvider` is the shared source for observations; submit goes through it | One refresh reaches History and the dashboard |
| An ended session does not close the app | Field work must go on, and a redirect could lose a half-filled form |
| Data belongs to one account at a time | Another researcher on the same phone must not see it |
| No separate use-case layer for now | It would add indirection without removing any problem found |
