# Progress tracker

Statuses: Pending, In Progress, Completed, Blocked, Requires Approval.

## Next step

B1 to B3 are done; all still need a check on a device. Next is B4 (observation detail and edit): propose a branch name and wait for it to be created.

Branches start from `dev`. Merge `dev` into `main` when B1 to B4 are done (B5 to B8 wait on the owner's decisions).

## Tasks

| ID | Task | Status | Note |
|---|---|---|---|
| AUDIT | Audit, plan and docs | Completed | Branch `docs/project-audit` |
| A1 | Android build upgrade | Completed | Branch `fix/android-build`; debug and release APKs build |
| A2 | `INTERNET` permission | Completed | Branch `fix/android-internet-permission`; checked in the release APK |
| A3 | Outbox states | Completed | Branch `fix/outbox-states`; 7 tests |
| A4 | Save on submit | Completed | Branch `fix/save-observation`; kept until the app closes |
| A5 | Endless spinner | Completed | Branch `fix/form-endless-spinner` |
| A6 | Keep selected project | Completed | Branch `fix/keep-selected-project`; not kept across restarts (B1) |
| A7 | Truthful messages and confirmations | Completed | Branch `fix/status-messages`; BUG-08 to BUG-10 |
| A8 | "Synced today" and History header | Completed | Branch `fix/stats-and-history-header` |
| A9 | Tests and CI | Completed | Pull request #11. The Android build was later removed from CI at the owner's request |
| B1 | Local database | Completed | Drift; tested on the host, not yet on a device |
| B2 | Real GPS | Completed | Branch `feat/gps-location`; not yet on a physical device or iOS |
| B3 | Real photos | Completed | Branch `feat/photos`; not yet on a device or iOS |
| B4 | Detail and edit | Pending | |
| B5 | Authentication | Blocked | Backend decision |
| B6 | Sync engine | Blocked | Backend decision |
| B7 | Release identity and signing | Blocked | Owner's values |
| B8 | Crash reporting and environments | Blocked | Choice of service |
| C1–C7 | Quality tasks | Pending | C3 (data providers out of widgets) was done as part of A4 |
| D1–D7 | New features | Requires Approval | |

## External blockers

- No backend, API contract or credentials.
- CocoaPods on the audit machine is broken, so iOS builds cannot be verified there.

## Follow-ups noticed

- Remove `sample_data.dart` once a backend supplies projects (B5, B6).
- Decide on Android backup and database encryption before release: the database holds positions.
- B6 must upload the queued items and their photos; until then Retry and Force Sync only re-queue them.
- B4 must delete photo files when an edit removes them or an observation is deleted.
- "Synced today" counts observations captured today, because there is no sync time to use. Record one with the sync engine (B6).
- `package_info_plus` (pulled in by `geolocator`) still applies the Kotlin Gradle plugin; a future Flutter will refuse to build it. Check when updating `geolocator`.
- `android.newDsl=false` and `android.builtInKotlin=false` come from the Flutter template and are temporary. Revisit on a future Flutter upgrade.
