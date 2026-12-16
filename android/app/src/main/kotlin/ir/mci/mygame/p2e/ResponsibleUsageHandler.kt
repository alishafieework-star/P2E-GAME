package ir.mci.mygame.p2e

import android.app.Activity
import android.app.AppOpsManager
import android.app.usage.UsageEvents
import android.app.usage.UsageStatsManager
import android.content.ActivityNotFoundException
import android.content.Intent
import android.os.Process
import android.os.SystemClock
import android.provider.Settings
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel
import java.time.Instant
import java.time.ZoneId

// PLATFORM(PE-018): Only the app's confirmed foreground durations leave Android.
internal class ResponsibleUsageHandler(private val activity: Activity) : MethodChannel.MethodCallHandler {
    override fun onMethodCall(call: MethodCall, result: MethodChannel.Result) {
        when (call.method) {
            "readWeek" -> result.success(readWeek())
            "readToday" -> result.success(
                NativeGameUsage.today(activity, packagesOf(call))?.milliseconds,
            )
            "watchLimit" -> activity.runOnUiThread {
                result.success(watchLimit(call))
            }
            "openSettings" -> activity.runOnUiThread {
                result.success(openSettings())
            }
            else -> result.notImplemented()
        }
    }

    private fun packagesOf(call: MethodCall): Set<String> =
        call.argument<List<String>>("packages").orEmpty().toSet()

    // PLATFORM(PE-023): started only while MyGame is in front, before a game opens.
    private fun watchLimit(call: MethodCall): Boolean {
        if (activity.isFinishing || activity.isDestroyed || !hasUsageAccess()) return false
        val other = call.argument<Number>("otherMilliseconds")?.toLong() ?: return false
        val limit = call.argument<Number>("limitMilliseconds")?.toLong() ?: return false
        if (limit <= 0L) return false
        return GamePlayLimitService.start(
            activity,
            packagesOf(call).toList(),
            other,
            limit,
        ) { key -> call.argument<String>(key).orEmpty() }
    }

    @Suppress("DEPRECATION")
    private fun hasUsageAccess(): Boolean {
        val appOps = activity.getSystemService(AppOpsManager::class.java)
        return appOps?.checkOpNoThrow(
            AppOpsManager.OPSTR_GET_USAGE_STATS,
            Process.myUid(),
            activity.packageName,
        ) == AppOpsManager.MODE_ALLOWED
    }

    private fun openSettings(): Boolean {
        if (activity.isFinishing || activity.isDestroyed) return false
        return try {
            activity.startActivity(Intent(Settings.ACTION_USAGE_ACCESS_SETTINGS))
            true
        } catch (_: ActivityNotFoundException) {
            false
        } catch (_: SecurityException) {
            false
        }
    }

    @Suppress("DEPRECATION") // MOVE_TO_* have the same codes on API 26–28.
    private fun readWeek(): Map<String, Any> {
        if (!hasUsageAccess()) return mapOf("status" to "accessRequired")
        val manager = activity.getSystemService(UsageStatsManager::class.java)
            ?: return mapOf("status" to "unavailable")
        val zone = ZoneId.systemDefault()
        val now = System.currentTimeMillis()
        val boot = now - SystemClock.elapsedRealtime()
        val today = Instant.ofEpochMilli(now).atZone(zone).toLocalDate()
        val days = (6L downTo 0L).map { today.minusDays(it) }
        val boundaries = (days + today.plusDays(1)).map {
            it.atStartOfDay(zone).toInstant().toEpochMilli()
        }
        val queryStart = days.first().minusDays(1).atStartOfDay(zone).toInstant().toEpochMilli()
        val events = try {
            manager.queryEvents(queryStart, now)
        } catch (_: SecurityException) {
            null
        }
        if (!hasUsageAccess()) return mapOf("status" to "accessRequired")
        if (events == null) return mapOf("status" to "unavailable")

        val totals = LongArray(days.size)
        val resumed = mutableSetOf<String>()
        var started: Long? = null
        val event = UsageEvents.Event()
        while (events.getNextEvent(event)) {
            val time = event.timeStamp
            // An incomplete interval at a reboot has no trustworthy end.
            if (event.eventType == UsageEvents.Event.DEVICE_SHUTDOWN ||
                event.eventType == UsageEvents.Event.DEVICE_STARTUP ||
                (started?.let { it < boot && time >= boot } == true)
            ) {
                resumed.clear()
                started = null
            }
            if (event.packageName != activity.packageName) continue
            val activityName = event.className ?: continue
            when (event.eventType) {
                UsageEvents.Event.MOVE_TO_FOREGROUND -> {
                    if (resumed.isEmpty()) started = time
                    resumed.add(activityName)
                }
                UsageEvents.Event.MOVE_TO_BACKGROUND -> {
                    if (!resumed.remove(activityName) || resumed.isNotEmpty()) continue
                    val start = started ?: continue
                    for (index in days.indices) {
                        val overlap = minOf(time, boundaries[index + 1]) -
                            maxOf(start, boundaries[index])
                        if (overlap > 0L) totals[index] += overlap
                    }
                    started = null
                }
            }
        }
        if (!hasUsageAccess()) return mapOf("status" to "accessRequired")
        return mapOf(
            "status" to "ready",
            "days" to days.mapIndexed { index, day ->
                mapOf("date" to day.toString(), "milliseconds" to totals[index].takeIf { it > 0L })
            },
        )
    }
}
