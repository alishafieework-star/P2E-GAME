package ir.mci.mygame.p2e

import android.app.Activity
import android.app.Notification
import android.app.NotificationChannel
import android.app.NotificationManager
import android.app.PendingIntent
import android.content.Context
import android.content.Intent
import android.media.AudioAttributes
import android.media.MediaPlayer
import android.net.Uri
import android.os.Build
import android.os.VibrationEffect
import android.os.Vibrator
import android.os.VibratorManager
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel

// PLATFORM(PE-021): local notifications, sounds and vibration patterns.
// Channels are immutable once created, so every sound + pattern pair gets its
// own versioned channel and unused ones are removed.
class NotificationDeliveryHandler(private val activity: Activity) : MethodChannel.MethodCallHandler {
    private var player: MediaPlayer? = null
    private var launchPayload: String? = null

    /** Remembers the payload of the notification that opened or resumed the app. */
    fun capture(intent: Intent?) {
        if (intent == null) return
        val payload = intent.getStringExtra(PAYLOAD_EXTRA)
        val token = intent.getStringExtra(TOKEN_EXTRA)
        intent.removeExtra(PAYLOAD_EXTRA)
        intent.removeExtra(TOKEN_EXTRA)
        // Only an intent this app built carries the private token; any other
        // app that can start MainActivity cannot make the app open a route.
        if (payload != null && token != null && token == tapToken()) {
            launchPayload = payload
        }
    }

    /** A random secret kept in private storage; survives process death. */
    private fun tapToken(): String {
        val prefs = activity.getSharedPreferences("notification_delivery", Context.MODE_PRIVATE)
        prefs.getString(TOKEN_EXTRA, null)?.let { return it }
        val created = java.util.UUID.randomUUID().toString()
        prefs.edit().putString(TOKEN_EXTRA, created).apply()
        return created
    }

    override fun onMethodCall(call: MethodCall, result: MethodChannel.Result) {
        when (call.method) {
            "vibrate" -> {
                vibrate(timings(call))
                result.success(null)
            }
            "previewSound" -> {
                val raw = rawName(call.argument<String>("sound"))
                if (raw != null) play(raw)
                result.success(null)
            }
            "takeLaunchPayload" -> {
                result.success(launchPayload)
                launchPayload = null
            }
            "show" -> result.success(show(call))
            "cancel" -> {
                manager().cancel(call.argument<String>("id").orEmpty().hashCode())
                result.success(null)
            }
            "cancelAll" -> {
                manager().cancelAll()
                result.success(null)
            }
            // Android has no portable app-icon badge API (launcher-specific).
            "setBadge" -> result.success(false)
            else -> result.notImplemented()
        }
    }

    private fun manager() =
        activity.getSystemService(Context.NOTIFICATION_SERVICE) as NotificationManager

    private fun timings(call: MethodCall): LongArray =
        (call.argument<List<Number>>("timings") ?: emptyList()).map { it.toLong() }.toLongArray()

    private fun rawName(sound: String?): String? = when (sound) {
        "chime" -> "notification_chime"
        "coinDrop" -> "notification_coin_drop"
        "levelUp" -> "notification_level_up"
        "softPop" -> "notification_soft_pop"
        else -> null
    }

    private fun vibrator(): Vibrator? =
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.S) {
            (activity.getSystemService(Context.VIBRATOR_MANAGER_SERVICE) as? VibratorManager)
                ?.defaultVibrator
        } else {
            @Suppress("DEPRECATION")
            activity.getSystemService(Context.VIBRATOR_SERVICE) as? Vibrator
        }

    private fun vibrate(timings: LongArray) {
        if (timings.isEmpty()) return
        val vibrator = vibrator() ?: return
        if (!vibrator.hasVibrator()) return
        vibrator.vibrate(VibrationEffect.createWaveform(timings, -1))
    }

    private fun play(raw: String) {
        val id = activity.resources.getIdentifier(raw, "raw", activity.packageName)
        if (id == 0) return
        player?.release()
        player = MediaPlayer.create(
            activity,
            id,
            AudioAttributes.Builder()
                .setUsage(AudioAttributes.USAGE_NOTIFICATION)
                .setContentType(AudioAttributes.CONTENT_TYPE_SONIFICATION)
                .build(),
            0,
        )?.also { p ->
            p.setOnCompletionListener { it.release(); if (player === it) player = null }
            p.start()
        }
    }

    private fun channelFor(sound: String, vibration: String, timings: LongArray): String {
        val id = "mygame_${sound}_${vibration}_v1"
        val manager = manager()
        if (manager.getNotificationChannel(id) == null) {
            val channel = NotificationChannel(
                id, "MyGame", NotificationManager.IMPORTANCE_HIGH,
            )
            val raw = rawName(sound)
            if (raw == null) {
                channel.setSound(null, null)
            } else {
                channel.setSound(
                    Uri.parse("android.resource://${activity.packageName}/raw/$raw"),
                    AudioAttributes.Builder()
                        .setUsage(AudioAttributes.USAGE_NOTIFICATION)
                        .setContentType(AudioAttributes.CONTENT_TYPE_SONIFICATION)
                        .build(),
                )
            }
            if (timings.isEmpty()) {
                channel.enableVibration(false)
            } else {
                channel.enableVibration(true)
                channel.vibrationPattern = timings
            }
            manager.createNotificationChannel(channel)
        }
        // Drop channels of earlier choices so Settings shows only the active one.
        for (old in manager.notificationChannels) {
            if (old.id.startsWith("mygame_") && old.id != id) manager.deleteNotificationChannel(old.id)
        }
        return id
    }

    private fun show(call: MethodCall): Boolean {
        val manager = manager()
        if (!manager.areNotificationsEnabled()) return false
        val rawId = call.argument<String>("id") ?: return false
        val timings = timings(call)
        val channel = channelFor(
            call.argument<String>("sound") ?: "none",
            call.argument<String>("vibration") ?: "off",
            timings,
        )
        val launch = Intent(activity, MainActivity::class.java).apply {
            flags = Intent.FLAG_ACTIVITY_SINGLE_TOP or Intent.FLAG_ACTIVITY_CLEAR_TOP
            putExtra(PAYLOAD_EXTRA, call.argument<String>("payload"))
            putExtra(TOKEN_EXTRA, tapToken())
        }
        val tap = PendingIntent.getActivity(
            activity, rawId.hashCode(), launch,
            PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE,
        )
        val notification = Notification.Builder(activity, channel)
            .setSmallIcon(R.mipmap.ic_launcher)
            .setContentTitle(call.argument<String>("title"))
            .setContentText(call.argument<String>("body"))
            .setAutoCancel(true)
            .setContentIntent(tap)
            .build()
        manager.notify(rawId.hashCode(), notification)
        return true
    }

    companion object {
        private const val PAYLOAD_EXTRA = "notification_payload"
        private const val TOKEN_EXTRA = "notification_tap_token"
    }

    fun dispose() {
        player?.release()
        player = null
    }
}
