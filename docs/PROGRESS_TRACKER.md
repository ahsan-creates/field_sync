# Progress tracker

Statuses: Pending, In Progress, Completed, Blocked, Requires Approval.

## Next step

B1 to B8 are in `main`; C1 to C7 are done. All still need a check on a real phone. The new features (D1 to D7) each need approval.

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
| B5 | Authentication | Completed | Branch `feat/auth` here and in `field_sync_api`; server not deployed; not yet on a device |
| B6 | Sync engine | Completed | Branch `feat/sync` here; server endpoints merged; checked against a local server, not yet on a device |
| B7 | Release identity | Completed | Branch `feat/app-identity`; signing put off; not yet on a device |
| B8 | Crash reporting and environments | Completed | Branch `feat/crash-reporting`; test crash received from an Android emulator in the development project on 2027-01-01 |
| C1 | Format, `riverpod_lint`, newer lints | Completed | Branch `chore/lint-rules` |
| C2 | Dead code and magic values | Completed | Branch `chore/dead-code` |
| C3 | Data providers out of widgets | Completed | Done as part of A4 |
| C4 | Accessibility pass | Completed | Branch `feat/accessibility`; automated checks only, not yet tried with TalkBack or VoiceOver |
| C5 | Bundle the font | Completed | Branch `feat/bundle-font` |
| C6 | Dark theme | Completed | Branch `feat/dark-theme`; checked in tests and rendered images, not yet on a phone |
| C7 | Localization readiness | Completed | Branch `chore/localization`; English only |
| E1–E4 | Design system: tokens, action hierarchy, glass and lighting, screen polish | Completed | Branch `feat/design-tokens`; checked on a Pixel 7 Pro |
| F1 | Android backup off | Completed | Branch `chore/android-backup`; checked in the merged manifest, not by running a backup |
| D1 | Draft autosave | Completed | Branch `feat/draft-autosave`; new observations only; tried on an iPhone |
| F2 | iPhone backup off | Completed | Branch `fix/ios-backup`; flags checked on a simulator, not by running a backup |
| G1 | Gaps from the 2027-01-02 review | Completed | Branch `fix/feature-gaps`; new-project notification seen on a phone |
| D3 | CSV or GeoJSON export | Pending | Approved 2027-01-02, first in order |
| D8 | Delete an observation | Pending | Approved, second; needs a server endpoint |
| D2 | Background sync | Pending | Approved, third |
| D9 | Change password in Settings | Pending | Approved, fourth; needs a server endpoint |
| D4 | Map of observations | Pending | Approved, fifth |
| D5 | Project-specific form templates | Pending | Approved, sixth |
| D6, D7 | Voice notes, team roles | Requires Approval | Wait until researchers ask |

"Not yet on a device" in the rows above was true when each task finished. The app has since been tested on a Pixel 7 Pro and an iPhone.

## External blockers

- The server is not deployed; production needs the Oracle machine and a domain.

## Follow-ups noticed

- Decide on database encryption before release: the database holds positions.
- Sync runs only while the app is open; background sync is not planned in B6.
- There is no way to delete an observation. If one is added, it must delete the photo files too.
- "Synced today" counts observations captured today, because there is no sync time to use. B6 did not add one, so this is still open.
- `package_info_plus` (pulled in by `geolocator`) still applies the Kotlin Gradle plugin; a future Flutter will refuse to build it. Check when updating `geolocator`.
- `android.newDsl=false` and `android.builtInKotlin=false` come from the Flutter template and are temporary. Revisit on a future Flutter upgrade.
