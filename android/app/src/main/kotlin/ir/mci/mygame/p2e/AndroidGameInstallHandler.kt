package ir.mci.mygame.p2e

import android.app.Activity
import android.app.Notification
import android.app.NotificationChannel
import android.app.NotificationManager
import android.app.PendingIntent
import android.content.BroadcastReceiver
import android.content.Context
import android.content.Intent
import android.content.IntentFilter
import android.content.pm.PackageInstaller
import android.content.pm.PackageManager
import android.net.Uri
import android.os.Build
import android.os.StatFs
import android.provider.Settings
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel
import java.io.File
import java.io.FileInputStream
import java.security.MessageDigest
import java.util.concurrent.ConcurrentHashMap

// PLATFORM(PE-006): the system installer owns consent. This handler does not
// hide Play Protect or install without a session commit.
class AndroidGameInstallHandler(
    private val context: Context,
) : MethodChannel.MethodCallHandler, BroadcastReceiver() {
    private val waiting = ConcurrentHashMap<Int, MethodChannel.Result>()
    private var pendingTitle: String? = null
    private var pendingBody: String? = null

    fun register() {
        val filter = IntentFilter(ACTION)
        if (Build.VERSION.SDK_INT >= 33) {
            context.registerReceiver(this, filter, Context.RECEIVER_NOT_EXPORTED)
        } else {
            context.registerReceiver(this, filter)
        }
    }

    fun dispose() {
        runCatching { context.unregisterReceiver(this) }
        waiting.clear()
    }

    override fun onMethodCall(call: MethodCall, result: MethodChannel.Result) {
        when (call.method) {
            "available" -> result.success(true)
            "deviceFacts" -> result.success(deviceFacts(call.argument<String>("packageName")))
            "downloadStorage" -> {
                val stat = StatFs(context.cacheDir.absolutePath)
                result.success(mapOf("totalBytes" to stat.totalBytes, "availableBytes" to stat.availableBytes))
            }
            "openInstallPermissionSettings" -> {
                openSettings()
                result.success(null)
            }
            "requestInstallPermission" -> {
                requestInstallPermission(
                    call.argument<String>("title") ?: "",
                    call.argument<String>("body") ?: "",
                )
                result.success(null)
            }
            "verifyArchive" -> result.success(verify(call))
            "commit" -> commit(call, result)
            "installedVersion" -> result.success(installed(call.argument<String>("packageName")))
            "launch" -> {
                launch(call.argument<String>("packageName"))
                result.success(null)
            }
            else -> result.notImplemented()
        }
    }

    private fun deviceFacts(packageName: String?): Map<String, Any?> {
        val stat = StatFs(context.cacheDir.absolutePath)
        return mapOf(
            "sdk" to Build.VERSION.SDK_INT,
            "abis" to Build.SUPPORTED_ABIS.toList(),
            "freeBytes" to stat.availableBytes,
            "canInstallPackages" to context.packageManager.canRequestPackageInstalls(),
            "installedVersionCode" to installed(packageName),
        )
    }

    fun onNotificationPermission(granted: Boolean) {
        val title = pendingTitle
        val body = pendingBody
        pendingTitle = null
        pendingBody = null
        if (granted && title != null && body != null) showInstallNotification(title, body)
    }

    private fun requestInstallPermission(title: String, body: String) {
        if (Build.VERSION.SDK_INT >= 33 &&
            context.checkSelfPermission(android.Manifest.permission.POST_NOTIFICATIONS) !=
            PackageManager.PERMISSION_GRANTED &&
            context is Activity
        ) {
            pendingTitle = title
            pendingBody = body
            context.requestPermissions(
                arrayOf(android.Manifest.permission.POST_NOTIFICATIONS),
                NOTIFICATION_REQUEST,
            )
            return
        }
        showInstallNotification(title, body)
    }

    private fun showInstallNotification(title: String, body: String) {
        val manager = context.getSystemService(NotificationManager::class.java)
        if (Build.VERSION.SDK_INT >= 26) {
            manager.createNotificationChannel(
                NotificationChannel(CHANNEL, title, NotificationManager.IMPORTANCE_HIGH),
            )
        }
        val settings = Intent(
            Settings.ACTION_MANAGE_UNKNOWN_APP_SOURCES,
            Uri.parse("package:${context.packageName}"),
        ).addFlags(Intent.FLAG_ACTIVITY_NEW_TASK)
        val pending = PendingIntent.getActivity(
            context,
            0,
            settings,
            PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE,
        )
        val notification = Notification.Builder(context, CHANNEL)
            .setSmallIcon(android.R.drawable.stat_sys_download_done)
            .setContentTitle(title)
            .setContentText(body)
            .setContentIntent(pending)
            .setAutoCancel(true)
            .build()
        manager.notify(NOTIFICATION_ID, notification)
    }

    private fun openSettings() {
        val intent = Intent(
            Settings.ACTION_MANAGE_UNKNOWN_APP_SOURCES,
            Uri.parse("package:${context.packageName}"),
        ).addFlags(Intent.FLAG_ACTIVITY_NEW_TASK)
        context.startActivity(intent)
    }

    private fun verify(call: MethodCall): String? {
        val path = call.argument<String>("path") ?: return "unknown"
        val expectedPackage = call.argument<String>("packageName") ?: return "packageName"
        val expectedVersion = call.argument<Int>("versionCode") ?: return "unknown"
        val expectedCert = call.argument<String>("signingCertDigest") ?: return "signature"
        val minSdk = call.argument<Int>("minSdk") ?: 1
        val abis = call.argument<List<String>>("abis").orEmpty()
        val info = archive(path) ?: return "packageName"
        if (info.packageName != expectedPackage) return "packageName"
        val version = if (Build.VERSION.SDK_INT >= 28) info.longVersionCode else {
            @Suppress("DEPRECATION")
            info.versionCode.toLong()
        }
        if (version.toInt() != expectedVersion) return "downgrade"
        val archiveMin = info.applicationInfo?.minSdkVersion ?: minSdk
        if (archiveMin > Build.VERSION.SDK_INT || minSdk > Build.VERSION.SDK_INT) return "minSdk"
        if (abis.isNotEmpty() && abis.none { Build.SUPPORTED_ABIS.contains(it) }) return "abi"
        val digest = certDigest(info) ?: return "signature"
        if (!digest.equals(expectedCert, ignoreCase = true)) return "signature"
        return null
    }

    private fun commit(call: MethodCall, result: MethodChannel.Result) {
        val path = call.argument<String>("path")
        val packageName = call.argument<String>("packageName")
        if (path == null || packageName == null) {
            result.success("unknown")
            return
        }
        val installer = context.packageManager.packageInstaller
        val params = PackageInstaller.SessionParams(PackageInstaller.SessionParams.MODE_FULL_INSTALL)
        params.setAppPackageName(packageName)
        val existing = installed(packageName)
        if (existing == null && Build.VERSION.SDK_INT >= 34) {
            params.setRequestUpdateOwnership(true)
        }
        if (existing != null && Build.VERSION.SDK_INT >= 31) {
            params.setRequireUserAction(PackageInstaller.SessionParams.USER_ACTION_NOT_REQUIRED)
        }
        val sessionId = installer.createSession(params)
        val session = installer.openSession(sessionId)
        session.openWrite("game.apk", 0, File(path).length()).use { output ->
            FileInputStream(path).use { input -> input.copyTo(output) }
            session.fsync(output)
        }
        waiting[sessionId] = result
        val intent = Intent(ACTION).setPackage(context.packageName).putExtra(SESSION, sessionId)
        val flags = if (Build.VERSION.SDK_INT >= 31) {
            PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_MUTABLE
        } else {
            PendingIntent.FLAG_UPDATE_CURRENT
        }
        val pending = PendingIntent.getBroadcast(context, sessionId, intent, flags)
        session.commit(pending.intentSender)
        session.close()
    }

    override fun onReceive(context: Context, intent: Intent) {
        val sessionId = intent.getIntExtra(SESSION, -1)
        val status = intent.getIntExtra(PackageInstaller.EXTRA_STATUS, PackageInstaller.STATUS_FAILURE)
        val result = waiting.remove(sessionId) ?: return
        when (status) {
            PackageInstaller.STATUS_PENDING_USER_ACTION -> {
                val confirm = if (Build.VERSION.SDK_INT >= 33) {
                    intent.getParcelableExtra(Intent.EXTRA_INTENT, Intent::class.java)
                } else {
                    @Suppress("DEPRECATION")
                    intent.getParcelableExtra(Intent.EXTRA_INTENT)
                }
                if (confirm == null) {
                    result.success("cancelled")
                } else {
                    waiting[sessionId] = result
                    confirm.addFlags(Intent.FLAG_ACTIVITY_NEW_TASK)
                    context.startActivity(confirm)
                }
            }
            PackageInstaller.STATUS_SUCCESS -> result.success(null)
            PackageInstaller.STATUS_FAILURE_ABORTED -> result.success("cancelled")
            PackageInstaller.STATUS_FAILURE_STORAGE -> result.success("space")
            else -> result.success("unknown")
        }
    }

    private fun installed(packageName: String?): Int? {
        if (packageName.isNullOrEmpty()) return null
        return try {
            val info = context.packageManager.getPackageInfo(packageName, 0)
            if (Build.VERSION.SDK_INT >= 28) info.longVersionCode.toInt() else {
                @Suppress("DEPRECATION")
                info.versionCode
            }
        } catch (_: PackageManager.NameNotFoundException) {
            null
        }
    }

    private fun launch(packageName: String?) {
        if (packageName.isNullOrEmpty()) return
        val intent = context.packageManager.getLaunchIntentForPackage(packageName) ?: return
        intent.addFlags(Intent.FLAG_ACTIVITY_NEW_TASK)
        context.startActivity(intent)
    }

    private fun archive(path: String) = context.packageManager.getPackageArchiveInfo(path, archiveFlags)?.also {
        it.applicationInfo?.sourceDir = path
        it.applicationInfo?.publicSourceDir = path
    }

    private val archiveFlags: Int
        get() = if (Build.VERSION.SDK_INT >= 28) {
            PackageManager.GET_SIGNING_CERTIFICATES
        } else {
            @Suppress("DEPRECATION")
            PackageManager.GET_SIGNATURES
        }

    private fun certDigest(info: android.content.pm.PackageInfo): String? {
        val signatures = if (Build.VERSION.SDK_INT >= 28) {
            info.signingInfo?.apkContentsSigners
        } else {
            @Suppress("DEPRECATION")
            info.signatures
        } ?: return null
        val first = signatures.firstOrNull() ?: return null
        val digest = MessageDigest.getInstance("SHA-256").digest(first.toByteArray())
        return digest.joinToString("") { "%02x".format(it) }
    }

    companion object {
        const val ACTION = "ir.mci.mygame.p2e.ANDROID_GAME_INSTALL"
        const val NOTIFICATION_REQUEST = 4106
        private const val SESSION = "sessionId"
        private const val CHANNEL = "game_install"
        private const val NOTIFICATION_ID = 4106
    }
}
