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

# ===== SONARA home-screen widgets (8 designs) =====
python3 <<'PY'
import os

RES = "android/app/src/main/res"
KT = "android/app/src/main/kotlin/com/sonara/sonara"
for d in [RES + "/drawable", RES + "/layout", RES + "/xml", KT]:
    os.makedirs(d, exist_ok=True)

def write(path, text):
    with open(path, "w", encoding="utf-8") as f:
        f.write(text)

# name, provider class, cells w x h, bg color, corner radius, text color, sub color, accent, vertical?
WIDGETS = [
    ("material", "MaterialWidget", 2, 2, "#E8DEF8", 28, "#1D1B20", "#49454F", "#6750A4", True),
    ("pixel",    "PixelWidget",    2, 2, "#F2F7F2", 24, "#14231A", "#5A6B5E", "#2E7D32", True),
    ("island",   "IslandWidget",   4, 1, "#000000", 100, "#FFFFFF", "#AAAAAA", "#FFD54F", False),
    ("shortcuts","ShortcutsWidget",4, 1, "#1C1B1F", 28, "#FFFFFF", "#BBBBBB", "#FFD54F", False),
    ("glass",    "GlassWidget",    4, 2, "#CC2A2A30", 28, "#FFFFFF", "#DDDDDD", "#FFD54F", False),
    ("samsung",  "SamsungWidget",  4, 2, "#F7F7FA", 32, "#111111", "#666666", "#3861FB", False),
    ("apple",    "AppleWidget",    4, 3, "#1C1C1E", 28, "#FFFFFF", "#AEAEB2", "#FA2D48", False),
    ("spotify",  "SpotifyWidget",  4, 4, "#121212", 20, "#FFFFFF", "#B3B3B3", "#1DB954", True),
]

for name, cls, cw, ch, bg, radius, fg, sub, accent, vertical in WIDGETS:
    write(f"{RES}/drawable/widget_bg_{name}.xml", f'''<?xml version="1.0" encoding="utf-8"?>
<shape xmlns:android="http://schemas.android.com/apk/res/android" android:shape="rectangle">
    <solid android:color="{bg}"/>
    <corners android:radius="{radius}dp"/>
    <stroke android:width="1dp" android:color="#33FFFFFF"/>
</shape>
''')
    write(f"{RES}/drawable/widget_disc_{name}.xml", f'''<?xml version="1.0" encoding="utf-8"?>
<shape xmlns:android="http://schemas.android.com/apk/res/android" android:shape="oval">
    <solid android:color="{accent}"/>
    <stroke android:width="3dp" android:color="#55000000"/>
</shape>
''')
    disc = 64 if vertical else (44 if ch == 1 else 76)
    album = "" if ch == 1 else f'''
            <TextView android:id="@+id/widget_album" android:layout_width="wrap_content"
                android:layout_height="wrap_content" android:text="SONARA"
                android:textColor="{sub}" android:textSize="11sp" android:maxLines="1"
                android:ellipsize="end"/>'''
    progress = "" if ch == 1 else f'''
            <ProgressBar android:id="@+id/widget_progress" style="?android:attr/progressBarStyleHorizontal"
                android:layout_width="match_parent" android:layout_height="4dp"
                android:layout_marginTop="6dp" android:max="100" android:progress="0"/>
            <TextView android:id="@+id/widget_time" android:layout_width="wrap_content"
                android:layout_height="wrap_content" android:text="0:00 / 0:00"
                android:textColor="{sub}" android:textSize="10sp"/>'''
    controls = f'''
        <LinearLayout android:layout_width="wrap_content" android:layout_height="wrap_content"
            android:orientation="horizontal" android:gravity="center_vertical">
            <TextView android:id="@+id/widget_prev" android:layout_width="wrap_content"
                android:layout_height="wrap_content" android:text="⏮" android:textSize="20sp"
                android:textColor="{fg}" android:padding="6dp"/>
            <TextView android:id="@+id/widget_play" android:layout_width="wrap_content"
                android:layout_height="wrap_content" android:text="▶" android:textSize="26sp"
                android:textColor="{accent}" android:padding="6dp"/>
            <TextView android:id="@+id/widget_next" android:layout_width="wrap_content"
                android:layout_height="wrap_content" android:text="⏭" android:textSize="20sp"
                android:textColor="{fg}" android:padding="6dp"/>
        </LinearLayout>'''
    write(f"{RES}/layout/widget_{name}.xml", f'''<?xml version="1.0" encoding="utf-8"?>
<LinearLayout xmlns:android="http://schemas.android.com/apk/res/android"
    android:id="@+id/widget_root"
    android:layout_width="match_parent" android:layout_height="match_parent"
    android:orientation="{'vertical' if vertical else 'horizontal'}"
    android:gravity="center_vertical" android:padding="14dp"
    android:background="@drawable/widget_bg_{name}">
    <ImageView android:id="@+id/widget_disc"
        android:layout_width="{disc}dp" android:layout_height="{disc}dp"
        android:src="@drawable/ic_stat_music" android:padding="14dp"
        android:background="@drawable/widget_disc_{name}"/>
    <LinearLayout android:layout_width="0dp" android:layout_height="wrap_content"
        android:layout_weight="1" android:orientation="vertical"
        android:layout_marginStart="12dp" android:layout_marginTop="8dp">
        <TextView android:id="@+id/widget_title" android:layout_width="wrap_content"
            android:layout_height="wrap_content" android:text="SONARA"
            android:textColor="{fg}" android:textSize="16sp" android:textStyle="bold"
            android:maxLines="1" android:ellipsize="end"/>
        <TextView android:id="@+id/widget_artist" android:layout_width="wrap_content"
            android:layout_height="wrap_content" android:text="شغّل أغنية"
            android:textColor="{sub}" android:textSize="13sp" android:maxLines="1"
            android:ellipsize="end"/>{album}{progress}
    </LinearLayout>{controls}
</LinearLayout>
''')
    write(f"{RES}/xml/widget_{name}_info.xml", f'''<?xml version="1.0" encoding="utf-8"?>
<appwidget-provider xmlns:android="http://schemas.android.com/apk/res/android"
    android:minWidth="{cw * 70 - 30}dp" android:minHeight="{ch * 70 - 30}dp"
    android:targetCellWidth="{cw}" android:targetCellHeight="{ch}"
    android:updatePeriodMillis="0" android:initialLayout="@layout/widget_{name}"
    android:previewLayout="@layout/widget_{name}"
    android:resizeMode="horizontal|vertical"
    android:widgetCategory="home_screen"
    android:description="@string/widget_{name}_desc"/>
''')

write(f"{RES}/values/widget_strings.xml", '''<?xml version="1.0" encoding="utf-8"?>
<resources>
''' + "".join(
    f'    <string name="widget_{n}_desc">SONARA {n}</string>\n'
    for n, *_ in WIDGETS) + "</resources>\n")

classes = "\n".join(
    f"class {cls} : SonaraWidgetBase(R.layout.widget_{name})"
    for name, cls, *_ in WIDGETS)
write(f"{KT}/SonaraWidgets.kt", f'''package com.sonara.sonara

import android.app.PendingIntent
import android.appwidget.AppWidgetManager
import android.appwidget.AppWidgetProvider
import android.content.Context
import android.widget.RemoteViews

abstract class SonaraWidgetBase(private val layoutId: Int) : AppWidgetProvider() {{
    override fun onUpdate(context: Context, manager: AppWidgetManager, ids: IntArray) {{
        val launch = context.packageManager.getLaunchIntentForPackage(context.packageName)
        val pending = PendingIntent.getActivity(
            context, 0, launch,
            PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE
        )
        for (id in ids) {{
            val views = RemoteViews(context.packageName, layoutId)
            views.setOnClickPendingIntent(R.id.widget_root, pending)
            manager.updateAppWidget(id, views)
        }}
    }}
}}

{classes}
''')

# Register the 8 receivers in the manifest
manifest_path = "android/app/src/main/AndroidManifest.xml"
with open(manifest_path, encoding="utf-8") as f:
    manifest = f.read()
if "MaterialWidget" not in manifest:
    receivers = "".join(f'''
        <receiver android:name=".{cls}" android:exported="true"
            android:label="SONARA {name}">
            <intent-filter>
                <action android:name="android.appwidget.action.APPWIDGET_UPDATE"/>
            </intent-filter>
            <meta-data android:name="android.appwidget.provider"
                android:resource="@xml/widget_{name}_info"/>
        </receiver>''' for name, cls, *_ in WIDGETS)
    manifest = manifest.replace("</application>", receivers + "\n    </application>")
    write(manifest_path, manifest)
print("Widgets generated: 8")
PY
# ===== end widgets =====

for f in android/app/build.gradle.kts android/app/build.gradle; do
  if [ -f "$f" ]; then
    sed -i.bak 's/minSdk = flutter.minSdkVersion/minSdk = 24/; s/minSdkVersion flutter.minSdkVersion/minSdkVersion 24/' "$f"
    rm -f "$f.bak"
  fi
done
echo "Android setup done."
