package ir.mci.mygame.p2e

import android.Manifest
import android.content.ContentValues
import android.content.pm.PackageManager
import android.media.MediaScannerConnection
import android.os.Build
import android.os.Environment
import android.provider.MediaStore
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel
import java.io.File
import java.io.IOException
import java.util.UUID
import java.util.concurrent.Executors

internal class InviteGalleryHandler(private val activity: MainActivity) : MethodChannel.MethodCallHandler {
    companion object {
        const val WRITE_REQUEST = 7041
    }

    private val writer = Executors.newSingleThreadExecutor()
    private var pendingAccess: MethodChannel.Result? = null

    override fun onMethodCall(call: MethodCall, result: MethodChannel.Result) {
        when (call.method) {
            "ensureAccess" -> ensureAccess(result)
            "savePng" -> {
                val bytes = call.arguments as? ByteArray
                if (bytes == null || bytes.isEmpty()) {
                    result.error("invalid_image", null, null)
                    return
                }
                if (!hasAccess()) {
                    result.error("gallery_access_denied", null, null)
                    return
                }
                writer.execute {
                    try {
                        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.Q) {
                            saveModern(bytes)
                            activity.runOnUiThread { result.success(null) }
                        } else {
                            saveLegacy(bytes, result)
                        }
                    } catch (_: Exception) {
                        activity.runOnUiThread { result.error("gallery_write_failed", null, null) }
                    }
                }
            }
            else -> result.notImplemented()
        }
    }

    private fun hasAccess(): Boolean = Build.VERSION.SDK_INT >= Build.VERSION_CODES.Q ||
        activity.checkSelfPermission(Manifest.permission.WRITE_EXTERNAL_STORAGE) == PackageManager.PERMISSION_GRANTED

    private fun ensureAccess(result: MethodChannel.Result) {
        if (hasAccess()) {
            result.success(true)
        } else if (pendingAccess != null) {
            result.error("gallery_permission_pending", null, null)
        } else {
            pendingAccess = result
            activity.requestPermissions(arrayOf(Manifest.permission.WRITE_EXTERNAL_STORAGE), WRITE_REQUEST)
        }
    }

    fun onStoragePermission(granted: Boolean) {
        val result = pendingAccess
        pendingAccess = null
        result?.success(granted)
    }

    @Suppress("DEPRECATION")
    private fun saveLegacy(bytes: ByteArray, result: MethodChannel.Result) {
        val pictures = Environment.getExternalStoragePublicDirectory(Environment.DIRECTORY_PICTURES)
        if (!pictures.isDirectory && !pictures.mkdirs()) throw IOException("Pictures directory unavailable")
        val file = File(pictures, fileName())
        try {
            file.writeBytes(bytes)
            MediaScannerConnection.scanFile(activity.applicationContext, arrayOf(file.path), arrayOf("image/png")) { _, uri ->
                if (uri == null) file.delete()
                activity.runOnUiThread {
                    if (uri == null) result.error("gallery_index_failed", null, null)
                    else result.success(null)
                }
            }
        } catch (error: Exception) {
            file.delete()
            throw error
        }
    }

    @android.annotation.TargetApi(Build.VERSION_CODES.Q)
    private fun saveModern(bytes: ByteArray) {
        val resolver = activity.applicationContext.contentResolver
        val values = ContentValues().apply {
            put(MediaStore.Images.Media.DISPLAY_NAME, fileName())
            put(MediaStore.Images.Media.MIME_TYPE, "image/png")
            put(MediaStore.Images.Media.RELATIVE_PATH, Environment.DIRECTORY_PICTURES)
            put(MediaStore.Images.Media.IS_PENDING, 1)
        }
        val collection = MediaStore.Images.Media.getContentUri(MediaStore.VOLUME_EXTERNAL_PRIMARY)
        val item = resolver.insert(collection, values) ?: throw IOException("Gallery insert failed")
        try {
            resolver.openOutputStream(item)?.use { it.write(bytes) }
                ?: throw IOException("Gallery stream unavailable")
            val published = ContentValues().apply { put(MediaStore.Images.Media.IS_PENDING, 0) }
            if (resolver.update(item, published, null, null) != 1) {
                throw IOException("Gallery publish failed")
            }
        } catch (error: Exception) {
            resolver.delete(item, null, null)
            throw error
        }
    }

    private fun fileName() = "My-Game-Invite-${UUID.randomUUID()}.png"

    fun dispose() {
        onStoragePermission(false)
        writer.shutdown()
    }
}
