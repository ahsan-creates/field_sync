# Production readiness

**Verdict (2026-12-30): not ready.** Tick an item only after it has been verified.

## Build and identity

- [x] Android release builds (A1; still signed with debug keys)
- [ ] iOS release builds (not yet verified)
- [ ] Real app ID in place of `com.example.*` (B7)
- [ ] App icon and launch screen in place of Flutter defaults (B7)
- [ ] Android label in place of `field_sync` (B7)
- [ ] Release signing for both platforms (B7)
- [ ] One source for the version number (B7)

## Permissions

- [x] Android `INTERNET` (A2)
- [x] Android location (B2)
- [x] iOS location usage description (B2)
- [x] iOS camera and photo library usage descriptions (B3). iOS terminates the app if these are missing when first requested.
- [x] Permission denial handled (B2, B3; not yet on a device)

## Function and data

- [x] No data loss on submit while the app is open (A4)
- [x] No data loss on restart (B1; tested on the host)
- [x] Real GPS (B2; not yet on a physical device)
- [x] Real photos (B3; not yet on a device)
- [ ] Real authentication and sync (B5, B6)
- [ ] No mock data in production flows
- [x] Database schema verified by test (B1); migration tests start with version 2
- [ ] Sample data removed
- [ ] Android backup and database encryption decided

## Operations

- [x] CI for format, analyze and test (A9)
- [ ] Release builds are checked by hand before each release (not in CI)
- [ ] Development, staging and production environments (B8)
- [ ] Crash reporting and logging (B8)
- [ ] Analytics, if wanted (no decision yet)

## Quality

- [ ] Tests for critical flows (A9 onward)
- [ ] Run on physical Android and iOS devices
- [ ] Accessibility pass (C4)

## Stores and privacy

- [ ] Privacy policy
- [ ] Google Play data safety form and Apple privacy details
- [ ] Apple privacy manifest checked for app and plugins
- [ ] Account deletion, if accounts are added
