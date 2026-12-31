# Architecture

## Layout

```
lib/
  main.dart            ProviderScope and MaterialApp.router
  app/router.dart      go_router, four-tab shell, /new-observation
  core/                theme, colors, spacing, constants, helpers
  features/<name>/     presentation (screens, widgets)
  shared/
    application/       Riverpod providers
    data/local/        Drift database, row mappers, sample data
    data/repositories/ abstract repositories and Drift implementations
    data/services/     device features behind an interface (location, photos)
    domain/models/     Freezed models
    widgets/           reusable widgets
```

## Stack

Flutter 3.47 or newer (checked with 3.50.3), Riverpod with code generation, go_router, Freezed and json_serializable, material_ui and flex_color_scheme.

`*.g.dart` and `*.freezed.dart` are generated and committed. Regenerate with `dart run build_runner build`.

## Data flow

Screen → Riverpod provider → repository interface → Drift database. Sign-in is still a mock.

Swap implementations in `shared/application/repository_providers.dart`. The database is the source of truth; after a write, the provider that made it invalidates the others.

## Current weaknesses

- `dashboard_screen.dart` calls the project repository directly.
- Screens reload after writes instead of watching database queries, so a new writer must remember to invalidate.
- There is no sync engine: the queue is stored but never sent.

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
| No separate use-case layer for now | It would add indirection without removing any problem found |
