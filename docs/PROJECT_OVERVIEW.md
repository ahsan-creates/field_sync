# Project overview

FieldSync is a Flutter app for field researchers: record observations offline, with GPS position and photos, sync them later, and browse project history.

**Stage (2026-12-30):** UI prototype on mock data. No backend, local database or real sign-in. Not ready for production.

## Where to start

| Document | Contents |
|---|---|
| [PROGRESS_TRACKER.md](PROGRESS_TRACKER.md) | Task status and what happens next |
| [IMPLEMENTATION_PLAN.md](IMPLEMENTATION_PLAN.md) | Tasks with scope and acceptance criteria |
| [PROJECT_AUDIT.md](PROJECT_AUDIT.md) | Findings with evidence |
| [ARCHITECTURE.md](ARCHITECTURE.md) | How the code is organised |
| [PRODUCTION_READINESS.md](PRODUCTION_READINESS.md) | Release checklist |
| [FEATURE_ROADMAP.md](FEATURE_ROADMAP.md) | Proposed features, not yet approved |

Setup, Git workflow and the work log are in [WORKLOG.md](../WORKLOG.md).

## Users and core flow

The intended user is a researcher working where connectivity is poor or absent.

1. Pick the active research project.
2. Capture an observation: title, notes, specimen health, position, photos.
3. Save it on the device and queue it for upload.
4. Upload when connectivity allows; retry failures from the Outbox.
5. Search and review past observations.

Steps 3 to 5 do not work yet.

## Open questions

These are not answered by the code. Do not guess them.

| Question | Blocks |
|---|---|
| Is AWS Amplify (named in `TODO` comments) still the backend, and does one exist? | B5, B6 |
| Is Drift (SQLite) approved for local storage? | B1 and everything after it |
| What app ID, app name and platforms? Tablet support? | B7 |
| Which crash reporting service and environments? | B8 |
| Single researchers or teams with roles? | D7, data model |
