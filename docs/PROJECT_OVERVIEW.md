# Project overview

FieldSync is a Flutter app for field researchers: record observations offline, with GPS position and photos, sync them later, and browse project history.

**Stage (2026-12-31):** real sign-in and projects; observations sync with the server, which is not deployed yet. Not ready for production.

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

Step 4 does not work yet.

## Open questions

These are not answered by the code. Do not guess them.

| Question | Blocks |
|---|---|
| Language and database for the server | B5 |
| Single researchers or teams with roles? | D7, data model |

## Decisions

Made by the owner on 2026-12-31. The app is a prototype for now, so only free services are used.

| Area | Decision |
|---|---|
| Server | Our own API in a separate repository, hosted on Oracle Cloud Always Free |
| Accounts | Invite only, email and password; signed in once and kept signed in offline |
| Data | Private to each researcher; projects are created on the server; the latest edit wins |
| Settings | Data retention removes only uploaded records; the biometric lock switch goes until after release |
| App | FieldSync, `com.ahsan.creates.fieldsync`, Android and iOS, phones first, no store accounts |
| Crash reporting | Firebase, with development and production environments |
