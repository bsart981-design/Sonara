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
import pathlib, glob
for f in glob.glob('android/app/build.gradle*'):
    p = pathlib.Path(f); s = p.read_text()
    s = s.replace('minSdk = flutter.minSdkVersion', 'minSdk = 24')
    s = s.replace('minSdkVersion flutter.minSdkVersion', 'minSdkVersion 24')
    p.write_text(s)
print('gradle ok')
PY

# فرض Java/Kotlin 17 على كل الحزم + namespace للحزم القديمة
if [ -f android/build.gradle.kts ]; then
cat >> android/build.gradle.kts << 'KTS'

subprojects {
    afterEvaluate {
        extensions.findByName("android")?.let { ext ->
            val android = ext as com.android.build.gradle.BaseExtension
            android.compileOptions.sourceCompatibility = JavaVersion.VERSION_17
            android.compileOptions.targetCompatibility = JavaVersion.VERSION_17
            if (android.namespace == null) {
                android.namespace = "com.sonara.${project.name.replace("-", "_")}"
            }
        }
        tasks.withType<org.jetbrains.kotlin.gradle.tasks.KotlinCompile>().configureEach {
            kotlinOptions.jvmTarget = "17"
        }
    }
}
KTS
else
cat >> android/build.gradle << 'GR'

subprojects { project ->
    project.afterEvaluate {
        if (project.hasProperty('android')) {
            project.android {
                compileOptions {
                    sourceCompatibility JavaVersion.VERSION_17
                    targetCompatibility JavaVersion.VERSION_17
                }
                if (namespace == null) {
                    namespace = "com.sonara." + project.name.replace('-', '_')
                }
            }
        }
        project.tasks.withType(org.jetbrains.kotlin.gradle.tasks.KotlinCompile).configureEach {
            kotlinOptions.jvmTarget = '17'
        }
    }
}
GR
fi

flutter pub get
dart run flutter_launcher_icons

echo "setup done"
