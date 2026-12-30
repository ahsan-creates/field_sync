# FieldSync Worklog

FieldSync is a Flutter app for field researchers: record observations, queue them for sync, and browse project history.

**Current state (2026-12-30):** a UI prototype running on mock data. There is no backend, local database or real sign-in. Nothing the user enters survives an app restart.

## Getting started

Last verified with Flutter 3.50.3 (Dart 3.14.3). The UI packages require Flutter 3.47 or newer. Android builds use Gradle 9.5.0, Android Gradle plugin 9.3.1 and Kotlin 2.4.20.

```sh
git config core.hooksPath .githooks   # once per clone; protects main
flutter pub get
dart run build_runner build   # regenerates *.g.dart and *.freezed.dart
flutter test
flutter run
```

## Git workflow

`main` only receives merges. Nobody commits or pushes to it directly.

1. Create a branch from an up-to-date `main`: `git switch -c <type>/<name>` (`feat/`, `fix/`, `chore/`, `docs/`).
2. Commit on the branch and push it: `git push -u origin <branch>`.
3. Open a pull request and merge it with a merge commit.
4. Update your local copy: `git switch main && git pull`.

GitHub requires a pull request for `main` (admins included), blocks force-pushes and deletion, and has squash and rebase merging turned off. The hooks in `.githooks/` also stop commits and pushes to `main` on your machine.

## Automatic checks

`.github/workflows/ci.yml` runs on pull requests to `main` and after each merge: generated code is up to date, formatting, analysis and tests. It uses Flutter 3.50.3; change the version there when you upgrade.

- The Android release build runs after every merge, but on a pull request only if it changes `android/`, `pubspec.yaml`, `pubspec.lock` or a workflow.
- Changes that only touch `.md` files run nothing, so merge those without waiting for checks.

## Code layout

| Path | Contents |
|---|---|
| `lib/main.dart`, `lib/app/router.dart` | App entry, routes and bottom navigation |
| `lib/core/` | Theme, colors, spacing, constants, helpers |
| `lib/features/` | Screens and their widgets, one folder per feature |
| `lib/shared/application/` | Riverpod providers (app state) |
| `lib/shared/data/repositories/` | Repository interfaces and mock implementations |
| `lib/shared/domain/models/` | Freezed data models |
| `lib/shared/widgets/` | Reusable widgets |

Main libraries: Riverpod (state), go_router (navigation), Freezed and json_serializable (models), material_ui and flex_color_scheme (UI).

## Feature status

| Feature | What exists | What is mock or missing |
|---|---|---|
| Dashboard | Sync health, stats, project switcher, recent activity, Force Sync | Data is mostly hard-coded; Force Sync only clears the mock queue; notification button does nothing |
| New observation | Form with title, notes, health slider, photo grid | GPS is fixed at 0, 0; photos are placeholders; saved only until the app closes |
| History | List with search and status filter | Tapping an entry does nothing |
| Outbox | Sync queue with retry and remove | Mock queue lives in memory; retry always succeeds |
| Settings | Sync, security and retention options, sign in/out | Options are not saved and have no effect; sign-in accepts a built-in mock account |

The repositories are meant to be replaced with AWS Amplify (see the `TODO` comments). `geolocator` and `image_picker` are installed but not used yet.

## Known issues

The main ones are below; the full list with evidence is in [docs/PROJECT_AUDIT.md](docs/PROJECT_AUDIT.md). None has been checked on a device.

- **Observations are lost when the app closes.** There is no local database yet.
- **Outbox and History can disagree.** Retrying or discarding in the Outbox does not change the observation's status.

## Work log

Newest first. Add an entry after each feature or fix.

### 2026-12-30: faster CI

- Documentation-only changes no longer start CI.
- Pull requests build the Android APK only when the build's inputs change, and Gradle downloads are cached.

### 2026-12-30: continuous integration (A9)

- Added the CI workflow described above; it passed on its pull request. iOS is not built yet.
- This completes the P0 tasks (A1 to A9).
- Formatted the seven files that had not been formatted. Layout only, no behaviour change.

### 2026-12-30: "synced today" and History header (A8)

- "Synced today" counted any month's same day; it now compares the whole date.
- The History header reserved less height than it needed and squeezed the title bar.

### 2026-12-30: honest messages and discard confirmation (A7)

- Removed claims that data is secured or backed up. Messages now describe only what the app did.
- The project card badge now follows the project's observations instead of always saying "Synced".
- Discarding an upload, and leaving a form with input (close or back), asks first. On iOS the swipe-back gesture is disabled while the form has input.

### 2026-12-30: keep the selected project (A6)

- Refreshing the dashboard switched back to the first project. The chosen project is now kept until the app closes.
- If the chosen project no longer exists, the first one is used.

### 2026-12-30: observation form loading (A5)

- Opening the form before the project had loaded left a spinner with no way out. The form now waits for the project, then opens.
- While waiting it has a title and close button, with messages for a load failure (with retry) or no project.

### 2026-12-30: saving observations (A4)

- A submitted observation now appears in History, the Outbox and the dashboard; before, it was dropped.
- The form waits for the save: Submit is disabled while it runs, and on failure the input stays with a message.
- History and the dashboard's recent list share one provider, `observationsProvider`.

### 2026-12-30: Outbox actions (A3)

- Retry, Retry All, Discard and add now update the list; before, the Outbox stayed on a spinner.
- The mock sync repository keeps its queue in memory, and the queue provider is kept alive.
- A failed action keeps the list and shows a message; Force Sync no longer reports success when it fails.
- Added the first tests, in `test/`.

### 2026-12-30: Android internet permission (A2)

- Added `INTERNET` to the main Android manifest; before, only debug and profile builds had it.
- Confirmed the release APK declares it. The font download has not been re-checked on a device.

### 2026-12-30: Android build fix (A1)

- The release build failed because Gradle 8.14 is too old for Flutter 3.50.3. Upgraded Gradle to 9.5.0, the Android Gradle plugin to 9.3.1 and Kotlin to 2.4.20, matching what this Flutter version generates for a new project.
- Debug and release APKs build. The release APK was installed on an emulator: it started with no crash. The screen was not checked visually.

### 2026-12-30: project audit

- Audited the whole project and added `docs/`; start at [docs/PROJECT_OVERVIEW.md](docs/PROJECT_OVERVIEW.md). No source code changed.
- Found that the Android release build fails (Gradle 8.14 is older than Flutter 3.50.3 accepts).
- The plan is tracked in [docs/PROGRESS_TRACKER.md](docs/PROGRESS_TRACKER.md).

### 2026-12-30: build fix and Material migration

- Fixed `flutter pub get` failing on a version conflict: upgraded `freezed` to 4, `json_serializable` to 6.14+ and `json_annotation` to 4.12+.
- Moved from the deprecated `package:flutter/material.dart` to `package:material_ui`, which needed major upgrades of `flex_color_scheme` (9), `google_fonts` (9) and `go_router` (18).
- Regenerated code. `flutter analyze` reported no issues and `flutter build bundle` succeeded. Not yet run on a device or simulator.
- Also in the working tree: Flutter tooling added analyzer exclusions to `analysis_options.yaml`, and the iOS deployment target changed from 13.0 to 15.0.
- Added this worklog.
- Protected `main`: pull requests required on GitHub, plus local hooks in `.githooks/`.

### 2026-04-02 to 2026-04-04: initial build (from git history)

- App setup, theme, routing, shared widgets and dashboard.
- Observation form, outbox, history and settings screens.
- Providers for sync, active project, auth, observation draft and settings.
- Data models and mock repositories.

## Working rules

- Before work on a feature starts, the assistant proposes a branch name and waits until the owner has created the branch.
- The AI assistant does not commit; the project owner makes all commits.
- After each feature is implemented, the assistant reminds the owner to commit.
- This file is updated with each feature or fix.
- When changes need more than one commit, the assistant lists each commit message with its files.
