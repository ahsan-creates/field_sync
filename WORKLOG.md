# FieldSync Worklog

FieldSync is a Flutter app for field researchers: record observations, queue them for sync, and browse project history.

**Current state (2026-12-31):** researchers sign in against our own server, projects come from it, and observations are stored on the device. They upload to the server, and download to the researcher's other devices. The server is not deployed yet.

## Getting started

Last verified with Flutter 3.50.3 (Dart 3.14.3). The UI packages require Flutter 3.47 or newer. Android builds use Gradle 9.5.0, Android Gradle plugin 9.3.1 and Kotlin 2.4.20.

```sh
git config core.hooksPath .githooks   # once per clone; protects main
flutter pub get
dart run build_runner build   # regenerates *.g.dart and *.freezed.dart
flutter test
flutter run
```

Signing in needs the server from the `field_sync_api` repository running. Debug builds find it on this computer from the Android emulator and iOS simulator. On a phone, give its address:

```sh
flutter run --dart-define=API_URL=http://<this computer's IP>:3000
```

Release builds need `--dart-define=API_URL=https://...`; unencrypted addresses are refused.

**iPhone stuck on a white screen in debug mode** (Xcode 27.3, iOS 27.3, Flutter 3.50.3): this is [flutter#198588](https://github.com/flutter/flutter/issues/198588). The local workaround is to add `await _lldbProcess?.stdinWriteln('script lldb.debugger.CreateTarget("")');` after `_addSymbolSearchPaths(deviceSupport)` in the Flutter SDK's `packages/flutter_tools/lib/src/ios/lldb.dart`, then delete `bin/cache/flutter_tools.snapshot` and `flutter_tools.stamp`. It is per machine; revert it before `flutter upgrade`.

## Crash reporting (Firebase)

Debug builds report to the development project and release builds to the production one. Profile builds report nothing on Android and use development on iOS. A build without the files below runs normally and reports nothing.

Set up once, on the free Spark plan:

1. In the [Firebase console](https://console.firebase.google.com) create two projects, such as `fieldsync-dev` and `fieldsync-prod`. Google Analytics is not needed.
2. In each, add an Android app and an iOS app, both with the ID `com.ahsan.creates.fieldsync`, and download their files. Skip the console's SDK steps; they are done.
3. Open Crashlytics in each project.
4. Put the files here (they are not committed):

| File | Development | Production |
|---|---|---|
| `google-services.json` | `android/app/src/debug/` | `android/app/src/release/` |
| `GoogleService-Info.plist` | `ios/firebase/development/` | `ios/firebase/production/` |

Android needs both `google-services.json` files before it reports anything. Release builds then upload symbol files to Firebase, so they need a connection.

To check that reports arrive, run with `--dart-define=CRASH_TEST=true`, close the run, open the app from its icon, tap Settings → Send test crash, and open it again. Crashlytics does not catch crashes while a debugger is attached on iOS.

Reports hold the kind of error, where it happened and device details. Error messages are not sent, so observation text and positions stay on the phone.

## Git workflow

Work collects on `dev`. `main` receives `dev` only when a planned batch of tasks is complete. Nobody commits or pushes to `main` directly.

1. Branch from an up-to-date `dev`: `git switch dev && git pull`, then `git switch -c <type>/<name>` (`feat/`, `fix/`, `chore/`, `docs/`).
2. Commit on the branch and push it: `git push -u origin <branch>`.
3. Open a pull request **into `dev`** and merge it with a merge commit. CI does not run here, so run analysis and tests yourself first.
4. When the batch is complete, open a pull request from `dev` into `main`, wait for CI, then merge. Do not delete `dev`.

GitHub requires a pull request for `main` (admins included), blocks force-pushes and deletion, and has squash and rebase merging turned off. The hooks in `.githooks/` also stop commits and pushes to `main` on your machine.

## Automatic checks

`.github/workflows/ci.yml` runs on each pull request to `main` (not to `dev`): formatting, analysis and tests. It uses Flutter 3.50.3; change the version there when you upgrade. Changes that only touch `.md` files run nothing.

CI does not build the app or check generated code, so do both locally:

```sh
dart run build_runner build   # after changing models, providers or tables
flutter build apk --release   # after changing android/ or packages, and before a release
```

## Code layout

| Path | Contents |
|---|---|
| `lib/main.dart`, `lib/app/router.dart` | App entry, routes and bottom navigation |
| `lib/core/` | Theme, colors, spacing, constants, helpers |
| `lib/features/` | Screens and their widgets, one folder per feature |
| `lib/shared/application/` | Riverpod providers (app state) |
| `lib/shared/data/` | Local database and repositories |
| `lib/shared/domain/models/` | Freezed data models |
| `lib/shared/widgets/` | Reusable widgets |

Main libraries: Riverpod (state), go_router (navigation), Freezed and json_serializable (models), material_ui and flex_color_scheme (UI).

## Design rules

Apply these to all UI work. The tokens are in `lib/core/theme/`.

- One clear primary action on each screen, drawn solid.
- Spacing on the 8-point scale (`AppSpacing`); 4 only for small adjustments.
- Four text sizes, 32, 24, 16 and 12 (`AppTypography`). Use weight and color for more hierarchy; do not set sizes in widgets. A test checks every screen.
- Glass only on floating layers: navigation bar, bottom sheets, dialogs and the pinned Submit bar. Cards and fields stay solid.
- Faint light behind the content (`AppScaffold`). `AppLighting` tunes the glass and glow, or turns the glass off. Both are off when the phone asks for high contrast.
- Check new text colors in `test/core/contrast_test.dart`.

## Feature status

| Feature | What exists | What is mock or missing |
|---|---|---|
| Dashboard | Sync health, stats, project switcher, recent activity, Force Sync, floating New Entry | |
| New observation | Form with title, notes, health slider, photo grid | Real GPS position, accuracy and photos (camera or gallery, up to 6) |
| History | List with search and status filter; entries open a detail screen that can be edited | No delete |
| Outbox and sync | Uploads entries and photos, downloads changes, retries with backoff, Sync now and Force Sync; follows the Wi-Fi only and offline mode settings | Syncs only while the app is open; no background sync |
| Sign-in | Invite code, password, stays signed in offline, sign-out removes the account's data | Not deployed; works against a development server |
| Settings | Options are saved; server address; sign out | Options have no effect yet |

The server is our own API (NestJS and PostgreSQL) in the `field_sync_api` repository, to be hosted on Oracle Cloud.

## Local database

Drift (SQLite), in `lib/shared/data/local/`. A new install is empty. Tests fill theirs from `test/support/sample_data.dart`.

To change the schema: edit the tables, raise `schemaVersion`, add the step to `migration`, then run

```sh
dart run build_runner build
dart run drift_dev schema dump lib/shared/data/local/app_database.dart drift_schemas/
dart run drift_dev schema steps drift_schemas/ lib/shared/data/local/schema_versions.dart
dart run drift_dev schema generate drift_schemas/ test/drift/generated/
dart format test/drift/generated
```

and add a test that migrates from the previous version. Never edit a released schema file.

## Known issues

The full audit is in [docs/PROJECT_AUDIT.md](docs/PROJECT_AUDIT.md). These have not been checked on a device.

- **No background sync:** uploads happen while the app is open.
- "Synced today" counts observations captured today, not uploaded today.

## Work log

Newest first. Add an entry after each feature or fix.

### 2027-01-02: gaps between the screens and what they do

- The Notifications switch now works, with `flutter_local_notifications` (approved). Notifications are made on the phone: an upload that failed, waiting entries that were sent, and a new project. Nothing notifies while the app is closed; that needs background sync.
- Projects are now fetched after each sync, so a new one appears without restarting.
- The form has Weather and Additional notes fields.
- Dates show the year.
- A discarded upload is marked "Not uploaded", has its own History filter and can be uploaded from the observation. Entries discarded earlier are marked when the database opens.
- Android now compiles against SDK 37 with core library desugaring, both needed by the notification package.
- 141 tests pass; the Android release APK builds; the app starts on an iPhone simulator and asks for permission. The owner received the new-project notification on a phone; the two upload notifications have not been seen on one.
- Approved features, in order: export, delete an observation, background sync, change password, map, form templates.

### 2027-01-02: iPhone crash reports and their symbols

- A test crash from a release build on an iPhone arrived in `fieldsync-prod`. It could not be read: its symbol file had not been uploaded.
- Uploading by hand (`ios/Pods/FirebaseCrashlytics/upload-symbols -gsp ios/firebase/production/GoogleService-Info.plist -p ios build/ios/Release-iphoneos`) worked, and the crash then showed its file and line.
- `copy_config.sh` now uploads release symbols in the foreground as well, and warns without failing the build. Why Crashlytics' background upload did not deliver them was not confirmed.
- A release build with the change uploaded 24 symbol files, the app's among them. No new crash was sent from that build.

### 2027-01-02: publisher name in the privacy policy

- The publisher is Ahsan Creates. The policy stays a draft, with no effective date, until it has a public web address.

### 2027-01-02: iPhone data left out of backups

- `ios/Runner/AppDelegate.swift` marks the Documents folder and each item in it as excluded from iCloud and computer backups, at launch and when the app goes to the background. The database and photos are there.
- Checked on an iPhone simulator, including a file added after launch. No backup was run, and it was not tried on a real iPhone.
- The sign-in token is in the Keychain and can still be part of a backup.
- Observations that have not synced are now lost if the phone is lost. The privacy policy says so.
- `flutter build ios --simulator` failed here because the host of the Intel SQLite library did not resolve; `flutter run` on the simulator works.
- The server's account deletion and backup clean-up that the policy needs are done and released. The publisher name and date are still to fill in.

### 2027-01-02: privacy policy draft

- Added [docs/PRIVACY_POLICY.md](docs/PRIVACY_POLICY.md), written from what the app and server do. Not legal advice.
- Do not publish until: the publisher name and date are filled in, the server can delete an account, and deleted photos leave the backups (the deletion section promises both).
- On iPhone the app's data is not yet excluded from iCloud backup; the policy says so.

### 2027-01-02: tested on an iPhone

- Against a local server: sign-in, sync, camera, gallery, location and draft autosave work. This is the first run on a physical iOS device.
- Not checked on iOS: dark mode and layout, refused permissions, crash reporting, and a release build.

### 2027-01-02: draft autosave (D1)

- A new observation is saved on the phone as it is written, and comes back the next time the form opens. Submitting, discarding or signing out removes it.
- A restored draft keeps the time and position it was started with, and stays in its project. If it had no position yet, the position is read when it is reopened.
- On Android, a photo taken while the system had closed the app is recovered.
- Edits to saved observations are not autosaved.
- Stored in the existing preferences table, so there is no migration or new package.
- Covered by tests, and works on an iPhone. Recovering a photo is Android only and has not been tried on a device.

### 2027-01-01: Android backup off

- Android no longer backs up the app's data to the Google account or transfers it to a new phone: it holds positions and photos.
- Entries not yet synced therefore stay on the old phone.
- `allowBackup="false"` covers Android 11 and older; `data_extraction_rules.xml` covers Android 12 and newer, including device-to-device transfer.
- Checked in the merged debug manifest; no backup or transfer was run.

### 2027-01-01: tested on a Pixel 7 Pro

- The app was run on a physical Pixel 7 Pro against a local server; the 12 manual checks and the new design worked. iOS is still untried.

### 2027-01-01: design system (tokens, hierarchy, glass, polish)

The four planned steps, done together on `feat/design-tokens`.

- Tokens for type, spacing, radius, shadows and lighting. Text uses only four sizes; the 12-point spacing value and other off-grid values are gone.
- "New Entry" is a solid, labelled floating button on the dashboard and History, replacing the dashboard's second "New Entry" button. Force Sync is secondary.
- Submit is pinned to the bottom of the observation form.
- Glass navigation bar, bottom sheets, dialogs and Submit bar; faint glow behind screens.
- Polish: cards are white with an edge in the light theme; "Retry now" and "Sign out" are outlined; the Outbox title is "Outbox", as the longer one was cut off.
- Removed the dashboard's notification button, which did nothing.
- The screen tests' pixel contrast check now runs with the glow and glass off, as it mistook a glow for text. `contrast_test.dart` checks text over both.
- Analyze and 127 tests pass; the Android debug build works. Not yet tried on a phone: check readability outdoors and that scrolling is smooth.

### 2027-01-01: text contrast

- In the light theme, the synced, pending and failed colors and the gray secondary text are darker, so small text reaches 4.5:1. The synced and pending labels were well below it.
- `test/core/contrast_test.dart` checks both themes from the color values.
- The screen tests' pixel-sampling contrast check now runs on macOS only: on Linux (CI) it read near-black 12px text as gray.

### 2027-01-01: ready for translation (C7)

- On-screen text is in `lib/l10n/app_en.arb`; widgets read it as `context.l10n`. Run `flutter gen-l10n` (or `flutter pub get`) after editing it. Counts use plural forms.
- Upload failures are stored as codes and translated when shown.
- English only. Adding a language also needs: dates formatted for that language (`AppUtils`), translations for the built-in widgets from `material_ui`, and the languages listed in the iOS project. Project names and text researchers type are not translated.

### 2027-01-01: dark theme (C6)

- Settings → Appearance → Theme: same as the phone (the default), light or dark.
- Colors that change between themes are in `AppPalette`; widgets read them as `context.colors`, not `AppColors`.
- Fixed switches that showed no knob when on.
- The accessibility tests now check both themes.

### 2027-01-01: bundled font (C5)

- Outfit ships in `assets/fonts` (regular, medium, semi-bold, bold), from the [official repository](https://github.com/Outfitio/Outfit-Fonts) at commit `9027738`. Its licence is listed under Legal & Licenses.
- Removed `google_fonts`, which downloaded the font at run time.
- With the real font, the accessibility tests found the outbox buttons slightly too wide at double text size; they now stack when needed.

### 2027-01-01: accessibility (C4)

- Screen readers now get names for the add, notifications and photo buttons and the health slider; settings switches are read with their titles.
- Buttons have at least a 48-pixel touch area. "Force Sync" uses a darker orange so it can be read.
- Large text no longer overflows on the dashboard, outbox and observation form; the project picker scrolls.
- `test/accessibility/screens_test.dart` checks labels, touch targets, contrast and double-size text on each screen. Add new screens to it.

### 2027-01-01: dead code and repeated values (C2)

- Removed `AppConstants`, `AppButton`, unused date and mock-location helpers, and unused model members.
- Spacing, corner radius and gray values that matched the scale now use `AppSpacing` and `AppColors`. The error icon uses the app's red, a slightly different shade.
- Kept the stored theme setting for dark theme (C6), and `cupertino_icons`, which the iOS build still draws from.

### 2027-01-01: lint rules (C1)

- `riverpod_lint` now runs, as an analyzer plugin set in `analysis_options.yaml`; it was installed before but never enabled.
- `flutter_lints` went from 4 to 6. The code had no new findings and was already formatted.

### 2026-12-31: crash reporting and environments (B8)

- Firebase Crashlytics, with separate development (debug) and production (release) projects. No Flutter flavors.
- Uncaught errors, failing providers and unexpected sync errors are reported, by type and stack only.
- Added `firebase_core` and `firebase_crashlytics`, and a "Firebase config" build phase on iOS.
- Built for Android and iOS without the Firebase files and with made-up ones; without them it starts on an Android emulator. The Firebase projects are set up and Crashlytics starts on an Android emulator. A test crash from an Android emulator arrived in the development project on 2027-01-01. iOS and production reports are not checked.

### 2026-12-31: sync in the app (B6)

- Queued entries and photos upload on their own; changes from the researcher's other devices download. The latest edit wins.
- Follows the Wi-Fi only and offline mode settings; Sync now and Force Sync say why nothing happened.
- A refused entry is marked failed with the reason. Connection problems keep it queued and retry after 5 seconds, doubling to 5 minutes.
- Data retention now works: uploaded records older than the limit are removed from the phone, never unsent ones.
- Database version 3 adds the edit time. Added `connectivity_plus`. Photos must be JPEG or PNG; title and text lengths are limited to what the server accepts.
- Tested with a fake server, and two simulated phones synced through a local copy of the real server. Android and iOS build. Not yet tried on a device.

### 2026-12-31: sign-in in the app (B5)

- Sign-in and invite-code screens; nothing else opens without a signed-in researcher.
- The session is kept in secure storage and works offline. If the server rejects it, a banner asks for the password; the app stays usable.
- Projects come from the server and are stored on the device. Screens show project names instead of IDs.
- The first sign-in deletes the earlier sample and test entries. Signing out, or signing in as someone else, deletes the account's data after a warning.
- Sample data and the mock account are gone. The Biometric Lock switch, which did nothing, is removed.
- Added `dio` and `flutter_secure_storage`. Debug builds may use an unencrypted local server; release builds may not.
- Tested with a fake server, and the app's client was run against the real one. Not yet tried on a device.

### 2026-12-31: app identity (B7)

- App ID is `com.ahsan.creates.fieldsync` and the name is FieldSync, on both platforms. It installs as a new app; data from the old ID does not carry over.
- New icon: a map pin with a leaf. Change it in `tool/generate_icons.py`, then run `python3 tool/generate_icons.py`.
- Settings shows the real version from `pubspec.yaml`. Added `package_info_plus` as a direct dependency (already installed indirectly).
- Android and iOS release builds compile. iOS was built unsigned; neither has run on a device.
- Release signing is put off while there are no store accounts.
- Owner decisions for B5 to B8 are recorded in `docs/PROJECT_OVERVIEW.md`.

### 2026-12-31: observation detail and edit (B4)

- Entries in History and recent activity open a detail screen, with photos that can be viewed full screen and zoomed.
- Title, notes, health and photos can be edited. The time and position stay as recorded.
- A saved edit goes back into the upload queue as pending.
- A removed photo's file is deleted only once the edit is saved.
- Not yet tried on a device.

### 2026-12-31: real photos (B3)

- Photos come from the camera or gallery, show as thumbnails and are saved with the observation.
- The app keeps its own resized copy (longest side 2048 px) in its documents folder and stores only the file name, because iOS can move that folder on update.
- Removing a photo, or discarding the form, deletes its file.
- Added camera and photo library descriptions for iOS. Android needs no new permission.
- Added `path_provider` as a direct dependency (it was already installed indirectly).
- Not yet tried on a device; iOS has not been built.

### 2026-12-30: real GPS (B2)

- The observation form reads the device position and accuracy, with messages and settings shortcuts when location is off or refused.
- An observation can be submitted without a position, after confirming. It is stored as empty, not as 0, 0.
- Database schema version 2: adds accuracy and makes position optional. Existing rows are kept.
- Not yet tried on a physical device; iOS has not been built.

### 2026-12-30: simpler CI

- CI now only checks formatting, analysis and tests. The APK build, the generated-code check and the manual run are gone, to keep it fast.

### 2026-12-30: local database (B1)

- Observations, the upload queue, settings and the selected project are stored with Drift and survive restarts.
- An observation and its upload record are saved in one transaction.
- Retry and Force Sync no longer remove items: without a server, removing them would lose the upload for good.
- The in-memory mock repositories are gone; tests use an in-memory database.

### 2026-12-30: one CI run per change

- Removed the run after merging and the Gradle cache that depended on it. Added a manual run.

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
