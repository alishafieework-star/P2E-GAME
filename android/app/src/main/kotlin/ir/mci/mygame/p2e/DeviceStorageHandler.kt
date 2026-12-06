package ir.mci.mygame.p2e

import android.app.usage.StorageStatsManager
import android.content.Context
import android.content.pm.PackageManager
import android.os.Process
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel
import java.io.IOException

internal class DeviceStorageHandler(private val context: Context) : MethodChannel.MethodCallHandler {
    override fun onMethodCall(call: MethodCall, result: MethodChannel.Result) {
        if (call.method != "readUsage") {
            result.notImplemented()
            return
        }
        result.success(readUsage())
    }

    private fun readUsage(): Map<String, Long>? {
        val manager = context.getSystemService(StorageStatsManager::class.java) ?: return null
        val volume = context.applicationInfo.storageUuid
        return try {
            val stats = manager.queryStatsForPackage(volume, context.packageName, Process.myUserHandle())
            // dataBytes already includes the package's cache.
            mapOf("appBytes" to Math.addExact(stats.appBytes, stats.dataBytes),
                "volumeBytes" to manager.getTotalBytes(volume))
        } catch (_: IOException) {
            null
        } catch (_: PackageManager.NameNotFoundException) {
            null
        } catch (_: SecurityException) {
            null
        } catch (_: ArithmeticException) {
            null
        }
    }
}
