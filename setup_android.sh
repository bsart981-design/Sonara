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
mkdir -p android/app/src/main/res/drawable
cat > android/app/src/main/res/drawable/ic_stat_music.xml <<'XML'
<vector xmlns:android="http://schemas.android.com/apk/res/android"
    android:width="24dp"
    android:height="24dp"
    android:viewportWidth="24"
    android:viewportHeight="24">
    <path
        android:fillColor="#FFFFFF"
        android:pathData="M12,3v10.55c-0.59,-0.34 -1.27,-0.55 -2,-0.55 -2.21,0 -4,1.79 -4,4s1.79,4 4,4 4,-1.79 4,-4V7h4V3h-6z"/>
</vector>
XML
for f in android/app/build.gradle.kts android/app/build.gradle; do
  if [ -f "$f" ]; then
    sed -i.bak 's/minSdk = flutter.minSdkVersion/minSdk = 24/; s/minSdkVersion flutter.minSdkVersion/minSdkVersion 24/' "$f"
    rm -f "$f.bak"
  fi
done
echo "Android setup done."
