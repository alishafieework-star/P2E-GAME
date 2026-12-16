package ir.mci.mygame.p2e

import android.app.Notification
import android.app.NotificationChannel
import android.app.NotificationManager
import android.app.PendingIntent
import android.app.Service
import android.content.Context
import android.content.Intent
import android.content.pm.ServiceInfo
import android.os.Build
import android.os.Handler
import android.os.HandlerThread
import android.os.IBinder
import android.os.SystemClock

// PLATFORM(PE-023): while an installed game opened from MyGame runs, watch the
// player's own daily limit and post one notification when it is reached. It
// never closes or covers the game.
class GamePlayLimitService : Service() {
    private var thread: HandlerThread? = null
    private var handler: Handler? = null
    private var packages: Set<String> = emptySet()
    private var otherMs = 0L
    private var limitMs = 0L
    private var reachedTitle = ""
    private var reachedBody = ""
    private var dayStart = 0L
    private var lastSeenInGame = 0L

    override fun onBind(intent: Intent?): IBinder? = null

    override fun onStartCommand(intent: Intent?, flags: Int, startId: Int): Int {
        if (intent == null) {
            stopSelf()
            return START_NOT_STICKY
        }
        packages = intent.getStringArrayListExtra(PACKAGES).orEmpty().toSet()
        otherMs = intent.getLongExtra(OTHER_MS, 0L)
        limitMs = intent.getLongExtra(LIMIT_MS, 0L)
        reachedTitle = intent.getStringExtra(REACHED_TITLE).orEmpty()
        reachedBody = intent.getStringExtra(REACHED_BODY).orEmpty()
        dayStart = NativeGameUsage.startOfToday()
        lastSeenInGame = SystemClock.elapsedRealtime()

        val manager = getSystemService(NotificationManager::class.java)
        val runningTitle = intent.getStringExtra(RUNNING_TITLE).orEmpty()
        manager.createNotificationChannel(
            NotificationChannel(RUNNING_CHANNEL, runningTitle, NotificationManager.IMPORTANCE_LOW),
        )
        manager.createNotificationChannel(
            NotificationChannel(REACHED_CHANNEL, reachedTitle, NotificationManager.IMPORTANCE_HIGH),
        )
        val running = builder(RUNNING_CHANNEL, runningTitle, intent.getStringExtra(RUNNING_BODY).orEmpty())
            .setOngoing(true)
            .build()
        try {
            if (Build.VERSION.SDK_INT >= 34) {
                startForeground(RUNNING_ID, running, ServiceInfo.FOREGROUND_SERVICE_TYPE_SPECIAL_USE)
            } else {
                startForeground(RUNNING_ID, running)
            }
        } catch (_: RuntimeException) {
            stopSelf()
            return START_NOT_STICKY
        }
        if (thread == null) {
            thread = HandlerThread("game-play-limit").also {
                it.start()
                handler = Handler(it.looper)
            }
        }
        handler?.removeCallbacks(tick)
        handler?.postDelayed(tick, POLL_MS)
        return START_NOT_STICKY
    }

    private val tick = object : Runnable {
        override fun run() {
            val usage = NativeGameUsage.today(this@GamePlayLimitService, packages)
            // Usage Access was revoked, or the day ended: nothing left to watch.
            if (usage == null || NativeGameUsage.startOfToday() != dayStart) {
                stopSelf()
                return
            }
            val now = SystemClock.elapsedRealtime()
            if (usage.gameInForeground) {
                lastSeenInGame = now
                if (otherMs + usage.milliseconds >= limitMs) {
                    val manager = getSystemService(NotificationManager::class.java)
                    manager.notify(
                        REACHED_ID,
                        builder(REACHED_CHANNEL, reachedTitle, reachedBody)
                            .setStyle(Notification.BigTextStyle().bigText(reachedBody))
                            .setAutoCancel(true)
                            .build(),
                    )
                    stopSelf()
                    return
                }
            } else if (now - lastSeenInGame > IDLE_MS) {
                stopSelf()
                return
            }
            handler?.postDelayed(this, POLL_MS)
        }
    }

    private fun builder(channel: String, title: String, body: String): Notification.Builder {
        val open = packageManager.getLaunchIntentForPackage(packageName)
        val result = Notification.Builder(this, channel)
            .setSmallIcon(applicationInfo.icon)
            .setContentTitle(title)
            .setContentText(body)
        if (open != null) {
            result.setContentIntent(
                PendingIntent.getActivity(
                    this,
                    0,
                    open,
                    PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE,
                ),
            )
        }
        return result
    }

    override fun onDestroy() {
        handler?.removeCallbacksAndMessages(null)
        thread?.quitSafely()
        thread = null
        handler = null
        @Suppress("DEPRECATION")
        stopForeground(true)
        super.onDestroy()
    }

    companion object {
        private const val PACKAGES = "packages"
        private const val OTHER_MS = "otherMilliseconds"
        private const val LIMIT_MS = "limitMilliseconds"
        private const val RUNNING_TITLE = "runningTitle"
        private const val RUNNING_BODY = "runningBody"
        private const val REACHED_TITLE = "reachedTitle"
        private const val REACHED_BODY = "reachedBody"
        private const val RUNNING_CHANNEL = "daily_play_limit_watch"
        private const val REACHED_CHANNEL = "daily_play_limit_reached"
        private const val RUNNING_ID = 4123
        private const val REACHED_ID = 4124
        private const val POLL_MS = 15_000L
        private const val IDLE_MS = 5 * 60_000L

        fun start(
            context: Context,
            packages: List<String>,
            otherMs: Long,
            limitMs: Long,
            text: (String) -> String,
        ): Boolean {
            val intent = Intent(context, GamePlayLimitService::class.java)
                .putStringArrayListExtra(PACKAGES, ArrayList(packages))
                .putExtra(OTHER_MS, otherMs)
                .putExtra(LIMIT_MS, limitMs)
            for (key in listOf(RUNNING_TITLE, RUNNING_BODY, REACHED_TITLE, REACHED_BODY)) {
                intent.putExtra(key, text(key))
            }
            return try {
                context.startForegroundService(intent)
                true
            } catch (_: RuntimeException) {
                false
            }
        }

        fun stop(context: Context) {
            context.stopService(Intent(context, GamePlayLimitService::class.java))
        }
    }
}
