#!/usr/bin/env bash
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
    android:width="24dp" android:height="24dp"
    android:viewportWidth="24" android:viewportHeight="24">
    <path android:fillColor="#FFFFFF"
        android:pathData="M12,3v10.55c-0.59,-0.34 -1.27,-0.55 -2,-0.55 -2.21,0 -4,1.79 -4,4s1.79,4 4,4 4,-1.79 4,-4V7h4V3h-6z"/>
</vector>
XML
python3 <<'PY'
import os
RES = "android/app/src/main/res"
KT = "android/app/src/main/kotlin/com/sonara/sonara"
for d in [RES+"/drawable", RES+"/layout", RES+"/xml", RES+"/values", KT]:
    os.makedirs(d, exist_ok=True)
def write(p, t):
    with open(p, "w", encoding="utf-8") as f: f.write(t)
WIDGETS = [
    ("material","MaterialWidget",2,2,"#E8DEF8",28,"#1D1B20","#49454F","#6750A4",True),
    ("pixel","PixelWidget",2,2,"#F2F7F2",24,"#14231A","#5A6B5E","#2E7D32",True),
    ("island","IslandWidget",4,1,"#000000",100,"#FFFFFF","#AAAAAA","#FFD54F",False),
    ("shortcuts","ShortcutsWidget",4,1,"#1C1B1F",28,"#FFFFFF","#BBBBBB","#FFD54F",False),
    ("glass","GlassWidget",4,2,"#CC2A2A30",28,"#FFFFFF","#DDDDDD","#FFD54F",False),
    ("samsung","SamsungWidget",4,2,"#F7F7FA",32,"#111111","#666666","#3861FB",False),
    ("apple","AppleWidget",4,3,"#1C1C1E",28,"#FFFFFF","#AEAEB2","#FA2D48",False),
    ("spotify","SpotifyWidget",4,4,"#121212",20,"#FFFFFF","#B3B3B3","#1DB954",True),
]
for name,cls,cw,ch,bg,radius,fg,sub,accent,vertical in WIDGETS:
    write(f"{RES}/drawable/widget_bg_{name}.xml", f'''<?xml version="1.0" encoding="utf-8"?>
<shape xmlns:android="http://schemas.android.com/apk/res/android" android:shape="rectangle">
    <solid android:color="{bg}"/><corners android:radius="{radius}dp"/>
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
    android:gravity="center" android:padding="14dp"
    android:background="@drawable/widget_bg_{name}">
    <ImageView android:id="@+id/widget_disc"
        android:layout_width="{disc}dp" android:layout_height="{disc}dp"
        android:src="@drawable/ic_stat_music" android:padding="14dp"
        android:background="@drawable/widget_disc_{name}"/>
    <LinearLayout android:layout_width="{'match_parent' if vertical else '0dp'}"
        android:layout_height="wrap_content"
        android:layout_weight="{'0' if vertical else '1'}" android:orientation="vertical"
        android:gravity="{'center_horizontal' if vertical else 'start'}"
        android:layout_marginStart="{'0dp' if vertical else '12dp'}"
        android:layout_marginTop="8dp">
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
    android:minWidth="{cw*70-30}dp" android:minHeight="{ch*70-30}dp"
    android:targetCellWidth="{cw}" android:targetCellHeight="{ch}"
    android:updatePeriodMillis="0" android:initialLayout="@layout/widget_{name}"
    android:previewLayout="@layout/widget_{name}"
    android:resizeMode="horizontal|vertical"
    android:widgetCategory="home_screen"
    android:description="@string/widget_{name}_desc"/>
''')
write(f"{RES}/values/widget_strings.xml", '''<?xml version="1.0" encoding="utf-8"?>
<resources>
''' + "".join(f'    <string name="widget_{n}_desc">SONARA {n}</string>\n'
    for n,*_ in WIDGETS) + "</resources>\n")
classes = "\n".join(f"class {cls} : SonaraWidgetBase(R.layout.widget_{name})"
    for name,cls,*_ in WIDGETS)
write(f"{KT}/SonaraWidgets.kt", '''package com.sonara.sonara
import android.app.PendingIntent
import android.appwidget.AppWidgetManager
import android.appwidget.AppWidgetProvider
import android.content.BroadcastReceiver
import android.content.ComponentName
import android.content.Context
import android.content.Intent
import android.graphics.Bitmap
import android.graphics.BitmapFactory
import android.graphics.Canvas
import android.graphics.Paint
import android.graphics.Path
import android.graphics.RectF
import android.view.KeyEvent
import android.widget.RemoteViews
import java.io.File

abstract class SonaraWidgetBase(private val layoutId: Int) : AppWidgetProvider() {
    override fun onUpdate(context: Context, manager: AppWidgetManager, ids: IntArray) {
        val prefs = context.getSharedPreferences("FlutterSharedPreferences", Context.MODE_PRIVATE)
        val title = prefs.getString("flutter.widget_title", "SONARA")
        val artist = prefs.getString("flutter.widget_artist", "شغّل أغنية")
        val album = prefs.getString("flutter.widget_album", "SONARA")
        val playing = prefs.getBoolean("flutter.widget_playing", false)
        val pos = prefs.getLong("flutter.widget_position", 0L)
        val dur = prefs.getLong("flutter.widget_duration", 0L)
        val art = prefs.getString("flutter.widget_art", null)?.let { circularBitmap(it) }
        val launch = context.packageManager.getLaunchIntentForPackage(context.packageName)
        val openApp = PendingIntent.getActivity(context, 0, launch,
            PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE)
        for (id in ids) {
            val views = RemoteViews(context.packageName, layoutId)
            views.setTextViewText(R.id.widget_title, title)
            views.setTextViewText(R.id.widget_artist, artist)
            views.setTextViewText(R.id.widget_album, album)
            views.setTextViewText(R.id.widget_play, if (playing) "⏸" else "▶")
            views.setProgressBar(R.id.widget_progress, 100,
                if (dur > 0) (pos * 100 / dur).toInt() else 0, false)
            views.setTextViewText(R.id.widget_time, fmt(pos) + " / " + fmt(dur))
            if (art != null) {
                views.setViewPadding(R.id.widget_disc, 0, 0, 0, 0)
                views.setImageViewBitmap(R.id.widget_disc, art)
            }
            views.setOnClickPendingIntent(R.id.widget_root, openApp)
            views.setOnClickPendingIntent(R.id.widget_prev, actionIntent(context, id, "prev"))
            views.setOnClickPendingIntent(R.id.widget_play, actionIntent(context, id, "play"))
            views.setOnClickPendingIntent(R.id.widget_next, actionIntent(context, id, "next"))
            manager.updateAppWidget(id, views)
        }
    }
    private fun actionIntent(context: Context, id: Int, action: String): PendingIntent {
        val intent = Intent(context, WidgetActionReceiver::class.java)
            .setAction("com.sonara.WIDGET_" + action.uppercase())
        return PendingIntent.getBroadcast(context, id * 10 + action.hashCode(), intent,
            PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE)
    }
    private fun fmt(ms: Long): String {
        val s = ms / 1000
        return "%d:%02d".format(s / 60, s % 60)
    }
    private fun circularBitmap(path: String): Bitmap? {
        if (!File(path).exists()) return null
        val src = BitmapFactory.decodeFile(path) ?: return null
        val size = minOf(src.width, src.height)
        val square = Bitmap.createBitmap(src, (src.width-size)/2, (src.height-size)/2, size, size)
        val out = Bitmap.createBitmap(size, size, Bitmap.Config.ARGB_8888)
        val canvas = Canvas(out)
        val clip = Path().apply {
            addOval(RectF(0f, 0f, size.toFloat(), size.toFloat()), Path.Direction.CW)
        }
        canvas.clipPath(clip)
        canvas.drawBitmap(square, 0f, 0f, Paint(Paint.ANTI_ALIAS_FLAG))
        return out
    }
}

class WidgetActionReceiver : BroadcastReceiver() {
    override fun onReceive(context: Context, intent: Intent) {
        val key = when (intent.action) {
            "com.sonara.WIDGET_PREV" -> KeyEvent.KEYCODE_MEDIA_PREVIOUS
            "com.sonara.WIDGET_NEXT" -> KeyEvent.KEYCODE_MEDIA_NEXT
            else -> KeyEvent.KEYCODE_MEDIA_PLAY_PAUSE
        }
        for (state in intArrayOf(KeyEvent.ACTION_DOWN, KeyEvent.ACTION_UP)) {
            val media = Intent(Intent.ACTION_MEDIA_BUTTON).apply {
                component = ComponentName(context.packageName,
                    "com.ryanheise.audioservice.MediaButtonReceiver")
                putExtra(Intent.EXTRA_KEY_EVENT, KeyEvent(state, key))
            }
            context.sendBroadcast(media)
        }
    }
}

''' + classes + "\n")
write(f"{KT}/LockActivity.kt", '''package com.sonara.sonara
import android.app.Activity
import android.content.ComponentName
import android.content.Intent
import android.graphics.BitmapFactory
import android.graphics.Color
import android.graphics.Typeface
import android.graphics.drawable.GradientDrawable
import android.os.Build
import android.os.Bundle
import android.os.Handler
import android.os.Looper
import android.view.Gravity
import android.view.KeyEvent
import android.view.WindowManager
import android.widget.ImageView
import android.widget.LinearLayout
import android.widget.ProgressBar
import android.widget.TextView
import java.io.File
import java.text.SimpleDateFormat
import java.util.Date
import java.util.Locale

class LockActivity : Activity() {
    private val handler = Handler(Looper.getMainLooper())
    private lateinit var titleView: TextView
    private lateinit var artistView: TextView
    private lateinit var playView: TextView
    private lateinit var timeView: TextView
    private lateinit var clockView: TextView
    private lateinit var progress: ProgressBar
    private lateinit var artView: ImageView
    private var lastArt: String? = null
    private val ticker = object : Runnable {
        override fun run() { refresh(); handler.postDelayed(this, 1000) }
    }
    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        if (Build.VERSION.SDK_INT >= 27) {
            setShowWhenLocked(true)
            setTurnScreenOn(true)
        } else {
            @Suppress("DEPRECATION")
            window.addFlags(
                WindowManager.LayoutParams.FLAG_SHOW_WHEN_LOCKED or
                WindowManager.LayoutParams.FLAG_TURN_SCREEN_ON)
        }
        window.addFlags(WindowManager.LayoutParams.FLAG_KEEP_SCREEN_ON)
        val root = LinearLayout(this).apply {
            orientation = LinearLayout.VERTICAL
            gravity = Gravity.CENTER_HORIZONTAL
            setPadding(64, 90, 64, 70)
            background = GradientDrawable(
                GradientDrawable.Orientation.TOP_BOTTOM,
                intArrayOf(Color.parseColor("#3A2418"), Color.parseColor("#0B0B10")))
        }
        clockView = TextView(this).apply {
            textSize = 54f; setTextColor(Color.WHITE)
            typeface = Typeface.create("sans-serif-light", Typeface.NORMAL)
            gravity = Gravity.CENTER
        }
        root.addView(clockView)
        artView = ImageView(this).apply {
            scaleType = ImageView.ScaleType.CENTER_CROP
            background = GradientDrawable().apply {
                cornerRadius = 56f; setColor(Color.parseColor("#2A2A30"))
            }
            clipToOutline = true
        }
        root.addView(artView, LinearLayout.LayoutParams(820, 820).apply {
            topMargin = 70; gravity = Gravity.CENTER_HORIZONTAL
        })
        titleView = TextView(this).apply {
            textSize = 27f; setTextColor(Color.WHITE)
            typeface = Typeface.DEFAULT_BOLD; gravity = Gravity.CENTER
            maxLines = 1; ellipsize = android.text.TextUtils.TruncateAt.END
        }
        root.addView(titleView, LinearLayout.LayoutParams(
            LinearLayout.LayoutParams.MATCH_PARENT,
            LinearLayout.LayoutParams.WRAP_CONTENT).apply { topMargin = 56 })
        artistView = TextView(this).apply {
            textSize = 17f; setTextColor(Color.parseColor("#FFB27A"))
            gravity = Gravity.CENTER; maxLines = 1
        }
        root.addView(artistView)
        progress = ProgressBar(this, null,
            android.R.attr.progressBarStyleHorizontal).apply {
            max = 100
            progressTintList = android.content.res.ColorStateList.valueOf(
                Color.parseColor("#FF7A1A"))
            progressBackgroundTintList = android.content.res.ColorStateList.valueOf(
                Color.parseColor("#55FFFFFF"))
        }
        root.addView(progress, LinearLayout.LayoutParams(
            LinearLayout.LayoutParams.MATCH_PARENT, 14).apply { topMargin = 44 })
        timeView = TextView(this).apply {
            textSize = 13f; setTextColor(Color.parseColor("#CCCCCC"))
            gravity = Gravity.CENTER
        }
        root.addView(timeView)
        val controls = LinearLayout(this).apply {
            orientation = LinearLayout.HORIZONTAL; gravity = Gravity.CENTER
        }
        fun button(label: String, size: Float, key: Int): TextView =
            TextView(this).apply {
                text = label; textSize = size; setTextColor(Color.WHITE)
                gravity = Gravity.CENTER; setPadding(44, 30, 44, 30)
                setOnClickListener { sendMediaKey(key) }
            }
        controls.addView(button("⏮", 34f, KeyEvent.KEYCODE_MEDIA_PREVIOUS))
        playView = button("⏸", 52f, KeyEvent.KEYCODE_MEDIA_PLAY_PAUSE)
        controls.addView(playView)
        controls.addView(button("⏭", 34f, KeyEvent.KEYCODE_MEDIA_NEXT))
        root.addView(controls, LinearLayout.LayoutParams(
            LinearLayout.LayoutParams.WRAP_CONTENT,
            LinearLayout.LayoutParams.WRAP_CONTENT).apply { topMargin = 26 })
        val hint = TextView(this).apply {
            text = "اسحب لفوق للإغلاق"
            textSize = 13f; setTextColor(Color.parseColor("#999999"))
            gravity = Gravity.CENTER
        }
        root.addView(hint, LinearLayout.LayoutParams(
            LinearLayout.LayoutParams.MATCH_PARENT,
            LinearLayout.LayoutParams.WRAP_CONTENT).apply { topMargin = 60 })
        var startY = 0f
        root.setOnTouchListener { _, event ->
            when (event.action) {
                android.view.MotionEvent.ACTION_DOWN -> startY = event.y
                android.view.MotionEvent.ACTION_UP ->
                    if (startY - event.y > 220) finish()
            }
            true
        }
        setContentView(root)
    }
    override fun onResume() { super.onResume(); handler.post(ticker) }
    override fun onPause() { handler.removeCallbacks(ticker); super.onPause() }
    private fun refresh() {
        val prefs = getSharedPreferences("FlutterSharedPreferences", MODE_PRIVATE)
        titleView.text = prefs.getString("flutter.widget_title", "SONARA")
        artistView.text = prefs.getString("flutter.widget_artist", "")
        val playing = prefs.getBoolean("flutter.widget_playing", false)
        playView.text = if (playing) "⏸" else "▶"
        val pos = prefs.getLong("flutter.widget_position", 0L)
        val dur = prefs.getLong("flutter.widget_duration", 0L)
        progress.progress = if (dur > 0) (pos * 100 / dur).toInt() else 0
        timeView.text = fmt(pos) + "  /  " + fmt(dur)
        clockView.text = SimpleDateFormat("h:mm", Locale.getDefault()).format(Date())
        val art = prefs.getString("flutter.widget_art", null)
        if (art != null && art != lastArt && File(art).exists()) {
            lastArt = art
            BitmapFactory.decodeFile(art)?.let { artView.setImageBitmap(it) }
        }
    }
    private fun fmt(ms: Long): String {
        val s = ms / 1000
        return "%d:%02d".format(s / 60, s % 60)
    }
    private fun sendMediaKey(key: Int) {
        for (state in intArrayOf(KeyEvent.ACTION_DOWN, KeyEvent.ACTION_UP)) {
            sendBroadcast(Intent(Intent.ACTION_MEDIA_BUTTON).apply {
                component = ComponentName(packageName,
                    "com.ryanheise.audioservice.MediaButtonReceiver")
                putExtra(Intent.EXTRA_KEY_EVENT, KeyEvent(state, key))
            })
        }
        handler.postDelayed({ refresh() }, 400)
    }
}
''')
write(f"{KT}/MainActivity.kt", '''package com.sonara.sonara
import android.appwidget.AppWidgetManager
import android.content.BroadcastReceiver
import android.content.ComponentName
import android.content.Context
import android.content.Intent
import android.content.IntentFilter
import android.os.Bundle
import com.ryanheise.audioservice.AudioServiceActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity : AudioServiceActivity() {
    private val screenOffReceiver = object : BroadcastReceiver() {
        override fun onReceive(context: Context, intent: Intent) {
            val prefs = context.getSharedPreferences(
                "FlutterSharedPreferences", Context.MODE_PRIVATE)
            val playing = prefs.getBoolean("flutter.widget_playing", false)
            val enabled = prefs.getBoolean("flutter.lock_enabled", true)
            if (playing && enabled) {
                context.startActivity(Intent(context, LockActivity::class.java)
                    .addFlags(Intent.FLAG_ACTIVITY_NEW_TASK))
            }
        }
    }
    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        registerReceiver(screenOffReceiver,
            IntentFilter(Intent.ACTION_SCREEN_OFF))
    }
    override fun onDestroy() {
        try { unregisterReceiver(screenOffReceiver) } catch (_: Exception) {}
        super.onDestroy()
    }
    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "sonara/widgets")
            .setMethodCallHandler { call, result ->
                if (call.method == "update") {
                    val manager = AppWidgetManager.getInstance(this)
                    val providers = listOf(
                        MaterialWidget::class.java, PixelWidget::class.java,
                        IslandWidget::class.java, ShortcutsWidget::class.java,
                        GlassWidget::class.java, SamsungWidget::class.java,
                        AppleWidget::class.java, SpotifyWidget::class.java)
                    for (provider in providers) {
                        val ids = manager.getAppWidgetIds(ComponentName(this, provider))
                        if (ids.isNotEmpty()) {
                            sendBroadcast(Intent(this, provider).apply {
                                action = AppWidgetManager.ACTION_APPWIDGET_UPDATE
                                putExtra(AppWidgetManager.EXTRA_APPWIDGET_IDS, ids)
                            })
                        }
                    }
                    result.success(null)
                } else result.notImplemented()
            }
    }
}
''')
mp = "android/app/src/main/AndroidManifest.xml"
manifest = open(mp, encoding="utf-8").read()
receivers = ""
if "MaterialWidget" not in manifest:
    receivers = "".join(f'''
        <receiver android:name=".{cls}" android:exported="true" android:label="SONARA {name}">
            <intent-filter>
                <action android:name="android.appwidget.action.APPWIDGET_UPDATE"/>
            </intent-filter>
            <meta-data android:name="android.appwidget.provider"
                android:resource="@xml/widget_{name}_info"/>
        </receiver>''' for name,cls,*_ in WIDGETS)
    receivers += '''
        <receiver android:name=".WidgetActionReceiver" android:exported="false">
            <intent-filter>
                <action android:name="com.sonara.WIDGET_PREV"/>
                <action android:name="com.sonara.WIDGET_PLAY"/>
                <action android:name="com.sonara.WIDGET_NEXT"/>
            </intent-filter>
        </receiver>'''
if "LockActivity" not in manifest:
    receivers += '''
        <activity android:name=".LockActivity"
            android:exported="false"
            android:showWhenLocked="true"
            android:turnScreenOn="true"
            android:excludeFromRecents="true"
            android:launchMode="singleTop"
            android:theme="@android:style/Theme.Black.NoTitleBar.Fullscreen"/>'''
if "com.ryanheise.audioservice.AudioService" not in manifest:
    receivers += '''
        <service android:name="com.ryanheise.audioservice.AudioService"
            android:foregroundServiceType="mediaPlayback"
            android:exported="true">
            <intent-filter>
                <action android:name="android.media.session.MediaButtonReceiver"/>
            </intent-filter>
        </service>
        <receiver android:name="com.ryanheise.audioservice.MediaButtonReceiver"
            android:exported="true">
            <intent-filter>
                <action android:name="android.intent.action.MEDIA_BUTTON"/>
            </intent-filter>
        </receiver>'''
if receivers:
    manifest = manifest.replace("</application>", receivers + "\n    </application>")
for perm in ["android.permission.FOREGROUND_SERVICE", "android.permission.FOREGROUND_SERVICE_MEDIA_PLAYBACK", "android.permission.POST_NOTIFICATIONS", "android.permission.WAKE_LOCK", "android.permission.SYSTEM_ALERT_WINDOW"]:
    if perm not in manifest:
        manifest = manifest.replace("<application", f'<uses-permission android:name="{perm}"/>\n    <application', 1)
write(mp, manifest)
print("Widgets + lock screen generated")
PY
for f in android/app/build.gradle.kts android/app/build.gradle; do
  if [ -f "$f" ]; then
    sed -i.bak 's/minSdk = flutter.minSdkVersion/minSdk = 24/; s/minSdkVersion flutter.minSdkVersion/minSdkVersion 24/' "$f"
    rm -f "$f.bak"
  fi
done
echo "Android setup done."
