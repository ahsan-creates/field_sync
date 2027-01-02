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

# "run" uploads in the background, and release symbols did not arrive that way.
# Send them again here and wait, so a failure is seen. It does not stop the
# build, which may be made without a connection.
if [ "$CONFIGURATION" = "Release" ]; then
  log="$TARGET_TEMP_DIR/upload-symbols.log"
  if "$PODS_ROOT/FirebaseCrashlytics/upload-symbols" -gsp "$plist" -p ios \
    "$DWARF_DSYM_FOLDER_PATH" >"$log" 2>&1 &&
    grep -q "Successfully uploaded" "$log"; then
    echo "Crash symbols uploaded."
  else
    echo "warning: Crash symbols were not uploaded, so crashes of this build cannot be read. See $log"
  fi
fi
