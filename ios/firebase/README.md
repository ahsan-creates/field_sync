# Firebase files for iOS

Put each project's `GoogleService-Info.plist` here. They are not committed.

- `development/` for debug and profile builds
- `production/` for release builds

The "Firebase config" build phase runs `copy_config.sh`. Release builds also upload their symbols and wait for it; if the build warns that this failed, crashes of that build cannot be read until the files are uploaded.
