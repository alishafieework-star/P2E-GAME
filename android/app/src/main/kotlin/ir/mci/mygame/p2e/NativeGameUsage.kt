package ir.mci.mygame.p2e

import android.app.AppOpsManager
import android.app.usage.UsageEvents
import android.app.usage.UsageStatsManager
import android.content.Context
import android.os.Process
import android.os.SystemClock
import java.time.LocalDate
import java.time.ZoneId

// PLATFORM(PE-023): foreground time today for the given packages only. Only the
// summed duration and whether one of them is in front leave this file.
internal object NativeGameUsage {
    class Today(val milliseconds: Long, val gameInForeground: Boolean)

    fun startOfToday(): Long =
        LocalDate.now().atStartOfDay(ZoneId.systemDefault()).toInstant().toEpochMilli()

    /** Null when Usage Access is off or the system cannot answer. */
    @Suppress("DEPRECATION") // MOVE_TO_* have the same codes on API 26–28.
    fun today(context: Context, packages: Set<String>): Today? {
        val appOps = context.getSystemService(AppOpsManager::class.java) ?: return null
        val allowed = appOps.checkOpNoThrow(
            AppOpsManager.OPSTR_GET_USAGE_STATS,
            Process.myUid(),
            context.packageName,
        ) == AppOpsManager.MODE_ALLOWED
        if (!allowed) return null
        val manager = context.getSystemService(UsageStatsManager::class.java) ?: return null
        val now = System.currentTimeMillis()
        val boot = now - SystemClock.elapsedRealtime()
        val midnight = startOfToday()
        // Look back past midnight so a session that crosses it has its start.
        val events = try {
            manager.queryEvents(midnight - 12 * 60 * 60_000L, now)
        } catch (_: SecurityException) {
            null
        } ?: return null
        val resumed = mutableMapOf<String, MutableSet<String>>()
        val started = mutableMapOf<String, Long>()
        var total = 0L
        val event = UsageEvents.Event()
        while (events.getNextEvent(event)) {
            val time = event.timeStamp
            // An interval left open by a reboot has no trustworthy end.
            if (event.eventType == UsageEvents.Event.DEVICE_SHUTDOWN ||
                event.eventType == UsageEvents.Event.DEVICE_STARTUP
            ) {
                resumed.clear()
                started.clear()
            }
            val name = event.packageName ?: continue
            if (name !in packages) continue
            val activity = event.className ?: continue
            when (event.eventType) {
                UsageEvents.Event.MOVE_TO_FOREGROUND -> {
                    val open = resumed.getOrPut(name) { mutableSetOf() }
                    if (open.isEmpty()) started[name] = time
                    open.add(activity)
                }
                UsageEvents.Event.MOVE_TO_BACKGROUND -> {
                    val open = resumed[name] ?: continue
                    if (!open.remove(activity) || open.isNotEmpty()) continue
                    val start = started.remove(name) ?: continue
                    total += (time - maxOf(start, midnight)).coerceAtLeast(0L)
                }
            }
        }
        var inFront = false
        for (start in started.values) {
            if (start < boot) continue
            inFront = true
            total += (now - maxOf(start, midnight)).coerceAtLeast(0L)
        }
        return Today(total, inFront)
    }
}
