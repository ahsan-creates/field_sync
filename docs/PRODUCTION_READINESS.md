# Production readiness

**Verdict (2026-12-31): not ready.** Tick an item only after it has been verified.

## Build and identity

- [x] Android release builds (A1; still signed with debug keys)
- [x] iOS release build compiles (B7; unsigned). The app runs on an iPhone
- [x] Real app ID, `com.ahsan.creates.fieldsync` (B7)
- [x] App icon (B7)
- [ ] Launch screen in place of the plain default
- [x] App name FieldSync (B7)
- [ ] Release signing for both platforms (put off: prototype, no store accounts)
- [x] One source for the version number, `pubspec.yaml` (B7)

## Permissions

- [x] Android `INTERNET` (A2)
- [x] Android location (B2)
- [x] iOS location usage description (B2)
- [x] iOS camera and photo library usage descriptions (B3). iOS terminates the app if these are missing when first requested.
- [x] Permission denial handled (B2, B3; not yet on a device)

## Function and data

- [x] No data loss on submit while the app is open (A4)
- [x] No data loss on restart (B1; tested on the host)
- [x] Real GPS (B2)
- [x] Real photos (B3)
- [x] Real authentication (B5; server not deployed)
- [x] Sync (B6), server not deployed
- [x] No mock data in production flows (B5)
- [x] Database schema verified by test (B1); migration tests start with version 2
- [x] Sample data removed (B5)
- [x] Android backup and device transfer off
- [ ] Database encryption decided

## Operations

- [x] CI for format, analyze and test (A9)
- [ ] Release builds are checked by hand before each release (not in CI)
- [x] Development and production environments (B8)
- [x] Crash reporting (B8); test crashes arrived from an Android emulator (development) and an iPhone (production, readable after a symbol upload)
- [ ] Analytics, if wanted (no decision yet)

## Quality

- [ ] Tests for critical flows (A9 onward)
- [x] Run on physical Android and iOS devices (Pixel 7 Pro and an iPhone, against a local server)
- [x] Accessibility pass (C4), automated checks only; not yet tried with a screen reader

## Stores and privacy

- [ ] Privacy policy
- [ ] Google Play data safety form and Apple privacy details
- [ ] Apple privacy manifest checked for app and plugins
- [ ] Account deletion, if accounts are added
