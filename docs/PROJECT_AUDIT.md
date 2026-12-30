# Project audit, 2026-12-30

Audited at commit `4d93133`. Line numbers refer to that commit. This records the state at audit time; see [PROGRESS_TRACKER.md](PROGRESS_TRACKER.md) for what has been fixed since.

## Checks run

Run in a temporary copy of the repository with Flutter 3.50.3.

| Check | Result |
|---|---|
| `flutter analyze` | No issues |
| `dart format` check | 14 files need formatting |
| Code generation | Committed generated files match |
| Temporary probe tests (not kept in the repo) | Reproduced the items marked "Reproduced" below |
| Android release build | Fails |
| iOS release build | Not verified: CocoaPods on the audit machine is broken |
| Device or simulator run | Not done |

## Bugs

| ID | Bug | Where | Evidence | Task |
|---|---|---|---|---|
| BUG-01 | Android build fails: Flutter requires Gradle 9.3.1 or newer, project uses 8.14 | `android/gradle/wrapper/gradle-wrapper.properties` | Reproduced | A1 |
| BUG-02 | A submitted observation is not queued, and `saveObservation` is never called | `observation_form_screen.dart:261`, `sync_repository.dart:37` | Queue reproduced; missing save read in code | A4 |
| BUG-03 | Outbox spins forever: state is set to loading and never set again | `sync_queue_provider.dart:17-61` | Reproduced for Discard and Retry All; same pattern in Retry and add | A3 |
| BUG-04 | Tapping + before the project loads shows an endless spinner with no app bar | `observation_form_screen.dart:28-48` | Reproduced | A5 |
| BUG-05 | Refreshing switches the active project back to the first one | `active_project_provider.dart:10` | Reproduced at provider level | A6 |
| BUG-06 | "Synced today" compares only the day of the month | `dashboard_stats_provider.dart:24` | Read in code | A8 |
| BUG-07 | History header is taller than its 115px and squeezes the title bar by 13px | `history_screen.dart:31` | Reproduced | A8 |
| BUG-08 | UI says data is secured or backed up to the cloud when nothing is stored | `outbox_screen.dart:36`, `sync_health_card.dart:19`, `observation_form_screen.dart:268` | Read in code | A7 |
| BUG-09 | Force Sync reports success even if the sync failed | `dashboard_screen.dart:166-190` | Read in code | A7 |
| BUG-10 | Discard, close and back delete work without confirmation | `sync_queue_item.dart:98`, `observation_form_screen.dart:276` | Read in code | A7 |
| BUG-11 | Release manifest has no `INTERNET` permission; the plugins checked do not add it | `android/app/src/main/AndroidManifest.xml` | Confirmed 2026-12-30 during A1: the installed release app has no such permission and failed to download its font | A2 |

## Feature completion

| Feature | Status | Missing |
|---|---|---|
| Dashboard | Partial | Real numbers, honest Force Sync, notification button action |
| Project switching | Partial | Persistence; selection does not filter any data |
| New observation | Broken | Saving, real GPS and photos; no inputs for `weather` and `notes` |
| History | Partial | Detail screen |
| Outbox | Broken | Working retry and discard |
| Sign-in | Mock | Sign-in screen, real authentication, route protection |
| Settings | UI only | Persistence and effect of every option |
| Offline storage and sync | Missing | Database, network layer, connectivity handling |
| Dark theme | Missing | `themeMode` exists but is unused |

## Technical debt

- Versions disagree: `0.1.0+1` (pubspec), `0.1.0` (`AppConstants`), `0.9.1-beta` (`settings_screen.dart:112`).
- GPS accuracy is always 4.2 m; the project card always says "Synced".
- Unused: `AppButton`, `AppConstants`, `mockCoordinateShift`, `DashboardStats.empty`, `cupertino_icons`.
- `getProjectById` returns the first project when the ID is not found.
- The pending count would include `synced` items; `SyncStatus` has both `completed` and `synced`.
- `dynamic` parameters for stats and user.
- `riverpod_lint` is installed but not enabled; `flutter_lints` is two major versions behind.
- `pubspec.yaml` does not declare the Flutter 3.47 minimum.
- Colors, sizes and text are hard-coded in widgets.

## Dependencies

`geolocator` and `image_picker` are installed for features not built yet; keep them for B2 and B3. `cupertino_icons` has no references. Do not bulk-upgrade; change versions only with the task that needs it.

## Security

No private keys or cloud credentials found in tracked files or in a pattern search of git history.

| Finding | Severity | Task |
|---|---|---|
| No real authentication; hard-coded demo login (`settings_screen.dart:238`) | Release blocker | B5 |
| Android release is signed with debug keys | Release blocker | B7 |
| Biometric Lock switch does nothing | High | B5 |
| Router debug logging always on (`router.dart:19`) | Low | C2 |
| Fonts downloaded from Google at runtime | Low | C5 |

Once real data exists: secure token storage, a decision on encrypting the database (positions of rare species can be sensitive), and a privacy policy.

## Performance

Not profiled on a device; nothing measured as slow. Risks: History filters every record on each keystroke with no paging; photos will need resizing and thumbnails; the runtime font download can cause a visible font swap.

## Testing

No tests and no CI. Priority: saving an observation, sync queue states, form validation, dashboard calculations, then capture to history end to end.
