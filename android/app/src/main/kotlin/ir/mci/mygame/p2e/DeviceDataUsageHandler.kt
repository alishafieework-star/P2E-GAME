package ir.mci.mygame.p2e

import android.net.TrafficStats
import android.os.Process
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel

// PLATFORM(PE-020): only the current app UID is read, across all network types.
internal class DeviceDataUsageHandler : MethodChannel.MethodCallHandler {
    override fun onMethodCall(call: MethodCall, result: MethodChannel.Result) {
        if (call.method != "readUsage") {
            result.notImplemented()
            return
        }
        try {
            val uid = Process.myUid()
            val received = TrafficStats.getUidRxBytes(uid)
            val sent = TrafficStats.getUidTxBytes(uid)
            result.success(if (received < 0 || sent < 0) null else mapOf(
                "receivedBytes" to received, "sentBytes" to sent,
            ))
        } catch (_: SecurityException) {
            result.success(null)
        }
    }
}
