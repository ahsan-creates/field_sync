# Implementation plan

Status of each task is in [PROGRESS_TRACKER.md](PROGRESS_TRACKER.md). Bug IDs are in [PROJECT_AUDIT.md](PROJECT_AUDIT.md).

Size: S is one small change, M touches several files, L is a new subsystem.

## P0: make it build and stop losing data

| ID | Task | Files | Needs | Size / risk | Done when |
|---|---|---|---|---|---|
| A1 | Upgrade Gradle, Android Gradle plugin and Kotlin | `android/` | None | S / Med | Release APK builds |
| A2 | Add `INTERNET` permission | Android manifest | A1 | S / Low | Present in the built manifest |
| A3 | Fix outbox states and make the mocks keep changes | sync provider and repository | None | S / Low | Retry, discard and add update the list; tests pass |
| A4 | Save on submit and await the result | form, observation repository | A3 | M / Low | Entry appears in History, Outbox and Dashboard during the session |
| A5 | Fix the endless spinner | form screen | None | S / Low | + works at any moment |
| A6 | Keep the selected project | active project provider | None | S / Low | Survives refresh |
| A7 | Truthful status messages; confirm before discarding | dashboard, outbox, form | A3 | S / Low | No false success or storage claims |
| A8 | Fix "synced today" and the History header | stats provider, history screen | None | S / Low | Tests pass |
| A9 | Tests for A3 to A8, plus CI | `test/`, `.github/` | A3 | M / Low | CI runs format check, analyze, test and Android build |

A4 keeps data only until the app closes. Surviving a restart needs B1.

## P1: required before release

| ID | Task | Files | Needs | Size / risk | Done when |
|---|---|---|---|---|---|
| B1 | Local database and saved settings | `shared/data` | Approval of Drift | L / Med | Data survives restart; migrations tested |
| B2 | Real GPS with permission handling | form, platform config | B1 | M / Med | Real position and accuracy; denial handled |
| B3 | Real photos | form, platform config | B1 | M / Med | Capture, preview, remove, persist |
| B4 | Observation detail and edit | history, router | B1 | M / Low | Opens from History and Dashboard |
| B5 | Authentication and secure token storage | auth, router | Backend decision | L / High | Real sign-in against our own API (built with it, separate repository); protected routes |
| B6 | Sync engine: retry, conflicts, connectivity, Wi-Fi only | `shared/` | B1, B5 | L / High | Offline entries upload once, without duplicates |
| B7 | App ID, icon, name, signing, version | platform config | Owner's values | M / Med | Release builds with the real identity; signing put off |
| B8 | Crash reporting and environments | app entry, config | Choice of service | M / Low | Test crash is received |

## P2: quality

| ID | Task | Files | Needs | Size / risk | Done when |
|---|---|---|---|---|---|
| C1 | Format, enable `riverpod_lint`, update lints | project-wide | None | S / Low | Clean run |
| C2 | Remove dead code and magic values | `lib/` | A9 | S / Low | No unused symbols |
| C3 | Move data providers out of widgets | history, dashboard | A9 | M / Low | One source for observations |
| C4 | Accessibility pass | screens, widgets | None | M / Low | Labels and 48px targets |
| C5 | Bundle the font | theme, assets | None | S / Low | Correct font offline |
| C6 | Dark theme | theme, widgets | C2 | M / Low | Every screen readable |
| C7 | Localization readiness | `lib/` | C2 | M / Low | No hard-coded UI text |

## New features

D1 to D7 are described in [FEATURE_ROADMAP.md](FEATURE_ROADMAP.md). Each needs its own approval.

## Rules for implementation

- Ask the owner to create a branch from `dev` before starting, and wait. Pull requests target `dev`; `dev` goes to `main` when a batch is complete.
- Never commit, push or deploy. List commit messages and files for the owner.
- Run format, analyze and tests after each task; update the tracker and `WORKLOG.md`.
- Ask before architectural changes, destructive migrations, new dependencies or work outside the plan.
- Do not invent backend contracts or credentials.
