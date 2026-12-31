# Progress tracker

Statuses: Pending, In Progress, Completed, Blocked, Requires Approval.

## Next step

B1 to B4 are in `main`; B7 is done. Next is B5 (authentication), which starts with the server's design, then B6 and B8. All still need a check on a device.

Branches start from `dev`.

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
| B4 | Detail and edit | Completed | Branch `feat/observation-detail`; not yet on a device |
| B5 | Authentication | Pending | Own API on Oracle Cloud; language and database to agree |
| B6 | Sync engine | Pending | After B5 |
| B7 | Release identity | Completed | Branch `feat/app-identity`; signing put off; not yet on a device |
| B8 | Crash reporting and environments | Pending | Firebase |
| C1–C7 | Quality tasks | Pending | C3 (data providers out of widgets) was done as part of A4 |
| D1–D7 | New features | Requires Approval | |

## External blockers

- No server exists yet; it is part of B5 and B6.

## Follow-ups noticed

- Remove `sample_data.dart` once a backend supplies projects (B5, B6).
- Decide on Android backup and database encryption before release: the database holds positions.
- B6 must upload the queued items and their photos; until then Retry and Force Sync only re-queue them.
- There is no way to delete an observation. If one is added, it must delete the photo files too.
- "Synced today" counts observations captured today, because there is no sync time to use. Record one with the sync engine (B6).
- `package_info_plus` (pulled in by `geolocator`) still applies the Kotlin Gradle plugin; a future Flutter will refuse to build it. Check when updating `geolocator`.
- `android.newDsl=false` and `android.builtInKotlin=false` come from the Flutter template and are temporary. Revisit on a future Flutter upgrade.
