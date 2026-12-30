#!/usr/bin/env bash
set -e

if [ ! -d android ]; then
  flutter create --platforms=android --project-name sonara --org com.sonara .
fi

if [ -d android_overrides ]; then
  cp -r android_overrides/* android/ || true
fi

python3 - << 'PY'
import re, pathlib
p = pathlib.Path('android/app/src/main/AndroidManifest.xml')
s = p.read_text()
perms = '''    <uses-permission android:name="android.permission.READ_MEDIA_AUDIO"/>
    <uses-permission android:name="android.permission.READ_EXTERNAL_STORAGE" android:maxSdkVersion="32"/>
    <uses-permission android:name="android.permission.POST_NOTIFICATIONS"/>
    <uses-permission android:name="android.permission.FOREGROUND_SERVICE"/>
    <uses-permission android:name="android.permission.FOREGROUND_SERVICE_MEDIA_PLAYBACK"/>
    <uses-permission android:name="android.permission.WAKE_LOCK"/>
'''
if 'READ_MEDIA_AUDIO' not in s:
    s = s.replace('<application', perms + '    <application', 1)
s = re.sub(r'android:label="[^"]*"', 'android:label="SONARA"', s)
s = re.sub(r'android:icon="[^"]*"', 'android:icon="@mipmap/ic_launcher"', s)
if 'android:roundIcon' not in s:
    s = s.replace('android:icon="@mipmap/ic_launcher"',
                  'android:icon="@mipmap/ic_launcher" android:roundIcon="@mipmap/ic_launcher_round"')
if 'com.ryanheise.audioservice.AudioService' not in s:
    service = '''        <service android:name="com.ryanheise.audioservice.AudioService"
            android:foregroundServiceType="mediaPlayback" android:exported="true">
            <intent-filter>
                <action android:name="android.media.session.MediaButtonReceiver"/>
            </intent-filter>
        </service>
        <receiver android:name="com.ryanheise.audioservice.MediaButtonReceiver"
            android:exported="true">
            <intent-filter>
                <action android:name="android.intent.action.MEDIA_BUTTON"/>
            </intent-filter>
        </receiver>
'''
    s = s.replace('</application>', service + '    </application>')
p.write_text(s)
print('manifest ok')
PY

MAIN=$(find android/app/src/main/kotlin -name MainActivity.kt | head -1)
cat > "$MAIN" << 'KT'
package com.sonara.sonara

import com.ryanheise.audioservice.AudioServiceActivity

class MainActivity : AudioServiceActivity()
KT

python3 - << 'PY'
import re, pathlib, glob
for f in glob.glob('android/app/build.gradle*'):
    p = pathlib.Path(f); s = p.read_text()
    s = s.replace('minSdk = flutter.minSdkVersion', 'minSdk = 24')
    s = s.replace('minSdkVersion flutter.minSdkVersion', 'minSdkVersion 24')
    p.write_text(s)
print('gradle ok')
PY

flutter pub get

# إصلاح namespace لحزمة on_audio_query القديمة
python3 - << 'PY'
import pathlib, glob, os
home = os.path.expanduser('~')
for f in glob.glob(home + '/.pub-cache/hosted/pub.dev/on_audio_query_android-*/android/build.gradle'):
    p = pathlib.Path(f); s = p.read_text()
    if 'namespace' not in s:
        s = s.replace('android {', 'android {\n    namespace "com.lucasjosino.on_audio_query"', 1)
        p.write_text(s)
        print('patched', f)
PY

dart run flutter_launcher_icons

echo "setup done"
