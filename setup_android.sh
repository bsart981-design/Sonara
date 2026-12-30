#!/usr/bin/env bash
set -e

# 1) إنشاء مشروع أندرويد لو ما موجود
if [ ! -d android ]; then
  flutter create --platforms=android --project-name sonara --org com.sonara .
fi

# 2) نسخ ملفات التجاوز لو موجودة
if [ -d android_overrides ]; then
  cp -r android_overrides/* android/ || true
fi

# 3) تعديل AndroidManifest: الاسم والأذونات وخدمة الصوت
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

# 4) MainActivity يرث من AudioServiceActivity
MAIN=$(find android/app/src/main/kotlin -name MainActivity.kt | head -1)
cat > "$MAIN" << 'KT'
package com.sonara.sonara

import com.ryanheise.audioservice.AudioServiceActivity

class MainActivity : AudioServiceActivity()
KT

# 5) minSdk 24
python3 - << 'PY'
import re, pathlib, glob
for f in glob.glob('android/app/build.gradle*'):
    p = pathlib.Path(f); s = p.read_text()
    s = re.sub(r'minSdk(Version)?\s*=?\s*[^\n]+', r'minSdk\1 = 24', s)
    s = s.replace('minSdk = flutter.minSdkVersion', 'minSdk = 24')
    p.write_text(s)
print('gradle ok')
PY

# 6) توليد أيقونة التطبيق الدائرية من assets/icon.png
flutter pub get
dart run flutter_launcher_icons

echo "setup done"
