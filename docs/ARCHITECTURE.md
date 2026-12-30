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
    data/repositories/ abstract repositories and mock implementations
    domain/models/     Freezed models
    widgets/           reusable widgets
```

## Stack

Flutter 3.47 or newer (checked with 3.50.3), Riverpod with code generation, go_router, Freezed and json_serializable, material_ui and flex_color_scheme.

`*.g.dart` and `*.freezed.dart` are generated and committed. Regenerate with `dart run build_runner build`.

## Data flow

Screen → Riverpod provider → repository interface → mock implementation.

Swap implementations in `shared/application/repository_providers.dart`.

## Current weaknesses

- `dashboard_screen.dart` calls the project repository directly.
- `history_screen.dart` and `recent_activity_list.dart` declare their own observation providers, so screens can drift apart.
- Nothing is a single source of truth linking observations to the sync queue.
- Only the mock sync repository keeps state (in memory). Observation writes still have no effect.

## Decisions

| Decision | Reason |
|---|---|
| Keep the feature-first layout and Riverpod | Sound for this size; no rewrite needed |
| The sync queue and its repository are kept alive | Actions start from screens that do not watch the queue |
| No separate use-case layer for now | It would add indirection without removing any problem found |

## Proposed, needs approval

Local-first storage with Drift: the database is the source of truth, screens watch it, and a sync engine uploads queued records. Saving an observation and queuing it should happen in one transaction.
