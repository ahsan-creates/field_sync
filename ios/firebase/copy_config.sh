#!/bin/sh
# Puts the Firebase file for this build into the app and uploads its symbols.
# Debug and profile builds use development, release builds use production.
set -e
if [ "$CONFIGURATION" = "Release" ]; then
  environment=production
else
  environment=development
fi
plist="$SRCROOT/firebase/$environment/GoogleService-Info.plist"
destination="$BUILT_PRODUCTS_DIR/$UNLOCALIZED_RESOURCES_FOLDER_PATH/GoogleService-Info.plist"

if [ ! -f "$plist" ]; then
  # Never leave the other environment's file from an earlier build.
  rm -f "$destination"
  echo "warning: No Firebase file for $environment; crash reporting is off."
  exit 0
fi
cp "$plist" "$destination"
"$PODS_ROOT/FirebaseCrashlytics/run"
