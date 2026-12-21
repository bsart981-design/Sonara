#!/usr/bin/env bash
# Generates the Android scaffold (Gradle/Kotlin matched to the installed Flutter)
# and applies SONARA's manifest + minSdk. Safe to run repeatedly.
# Works on both macOS and Linux.
set -euo pipefail
if [ ! -d android ]; then
  TMP="$(mktemp -d)"
  flutter create --platforms=android --org com.sonara --project-name sonara "$TMP/gen"
  cp -r "$TMP/gen/android" ./android
fi
cp android_overrides/AndroidManifest.xml android/app/src/main/AndroidManifest.xml
for f in android/app/build.gradle.kts android/app/build.gradle; do
  if [ -f "$f" ]; then
    sed -i.bak 's/minSdk = flutter.minSdkVersion/minSdk = 24/; s/minSdkVersion flutter.minSdkVersion/minSdkVersion 24/' "$f"
    rm -f "$f.bak"
  fi
done
echo "Android setup done."
