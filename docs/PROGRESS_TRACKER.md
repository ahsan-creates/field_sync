# Progress tracker

Statuses: Pending, In Progress, Completed, Blocked, Requires Approval.

## Next step

The owner approves the P0 batch (A1 to A9). Then propose a branch name and wait for it to be created.

## Tasks

| ID | Task | Status | Note |
|---|---|---|---|
| AUDIT | Audit, plan and docs | Completed | Branch `docs/project-audit` |
| A1 | Android build upgrade | Requires Approval | |
| A2 | `INTERNET` permission | Requires Approval | |
| A3 | Outbox states | Requires Approval | |
| A4 | Save on submit | Requires Approval | |
| A5 | Endless spinner | Requires Approval | |
| A6 | Keep selected project | Requires Approval | |
| A7 | Truthful messages and confirmations | Requires Approval | |
| A8 | "Synced today" and History header | Requires Approval | |
| A9 | Tests and CI | Requires Approval | |
| B1 | Local database | Requires Approval | New dependency |
| B2 | Real GPS | Pending | After B1 |
| B3 | Real photos | Pending | After B1 |
| B4 | Detail and edit | Pending | After B1 |
| B5 | Authentication | Blocked | Backend decision |
| B6 | Sync engine | Blocked | Backend decision |
| B7 | Release identity and signing | Blocked | Owner's values |
| B8 | Crash reporting and environments | Blocked | Choice of service |
| C1–C7 | Quality tasks | Pending | |
| D1–D7 | New features | Requires Approval | |

## External blockers

- No backend, API contract or credentials.
- CocoaPods on the audit machine is broken, so iOS builds cannot be verified there.
- The audit machine's default Java (25) is too new for the current Gradle; JDK 21 is installed at `/opt/homebrew/opt/openjdk@21`.
