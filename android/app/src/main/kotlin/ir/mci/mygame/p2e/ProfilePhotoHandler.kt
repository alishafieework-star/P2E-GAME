package ir.mci.mygame.p2e

import android.app.Activity
import android.Manifest
import android.content.pm.PackageManager
import android.content.ActivityNotFoundException
import android.content.ClipData
import android.content.Intent
import android.graphics.Bitmap
import android.graphics.BitmapFactory
import android.graphics.ImageDecoder
import android.graphics.Matrix
import android.media.ExifInterface
import android.net.Uri
import android.os.Build
import android.os.ext.SdkExtensions
import android.provider.MediaStore
import androidx.core.content.FileProvider
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel
import java.io.ByteArrayOutputStream
import java.io.File
import java.nio.file.Files
import java.util.concurrent.Executors

class ProfilePhotoFileProvider : FileProvider()

internal class ProfilePhotoHandler(private val activity: Activity) : MethodChannel.MethodCallHandler {
    private val worker = Executors.newSingleThreadExecutor()
    private val directory = File(activity.cacheDir, "profile-photo")
    private var pending: MethodChannel.Result? = null
    private var captureFile: File? = null
    private var captureUri: Uri? = null

    init {
        // A process interruption can leave a disposable camera capture.
        // Only retire files created by this handler, outside the UI thread.
        val openedAt = System.currentTimeMillis()
        worker.execute {
            if (!Files.isSymbolicLink(directory.toPath())) {
                directory.listFiles()?.forEach { file ->
                    if (file.name.startsWith("capture-") && file.extension == "jpg" &&
                        file.isFile && !Files.isSymbolicLink(file.toPath()) &&
                        file.lastModified() in 1 until openedAt) {
                        file.delete()
                    }
                }
            }
        }
    }

    override fun onMethodCall(call: MethodCall, result: MethodChannel.Result) {
        if (call.method != "select") {
            result.notImplemented()
            return
        }
        if (pending != null) {
            result.error("photo_busy", null, null)
            return
        }
        pending = result
        try {
            when (call.arguments) {
                "library" -> openLibrary()
                "camera" -> openCamera()
                else -> finish(error = "photo_source")
            }
        } catch (_: Exception) {
            finish(error = "photo_unavailable")
        }
    }

    @Suppress("DEPRECATION")
    private fun openLibrary() {
        val hasPhotoPicker = Build.VERSION.SDK_INT >= 33 ||
            (Build.VERSION.SDK_INT >= 30 && SdkExtensions.getExtensionVersion(30) >= 2)
        if (hasPhotoPicker) {
            try {
                activity.startActivityForResult(Intent(MediaStore.ACTION_PICK_IMAGES).setType("image/*"), LIBRARY)
                return
            } catch (_: ActivityNotFoundException) {
                // Older or restricted devices can still return a single document URI.
            }
        }
        val document = Intent(Intent.ACTION_OPEN_DOCUMENT)
            .addCategory(Intent.CATEGORY_OPENABLE)
            .setType("image/*")
        activity.startActivityForResult(document, LIBRARY)
    }

    @Suppress("DEPRECATION")
    private fun openCamera() {
        // PLATFORM(PE-010/PE-017): the live camera SDK declares CAMERA; an app
        // declaring it must hold access even when using ACTION_IMAGE_CAPTURE.
        if (activity.checkSelfPermission(Manifest.permission.CAMERA) != PackageManager.PERMISSION_GRANTED) {
            activity.requestPermissions(arrayOf(Manifest.permission.CAMERA), CAMERA_ACCESS)
            return
        }
        launchCamera()
    }

    @Suppress("DEPRECATION")
    private fun launchCamera() {
        directory.mkdirs()
        val file = File.createTempFile("capture-", ".jpg", directory)
        captureFile = file
        val uri = FileProvider.getUriForFile(activity, "${activity.packageName}.profile-photo", file)
        captureUri = uri
        val intent = Intent(MediaStore.ACTION_IMAGE_CAPTURE)
            .putExtra(MediaStore.EXTRA_OUTPUT, uri)
            .addFlags(GRANTS)
        intent.clipData = ClipData.newRawUri("profile-photo", uri)
        activity.startActivityForResult(intent, CAMERA)
    }

    fun onPermissionResult(requestCode: Int, grantResults: IntArray): Boolean {
        if (requestCode != CAMERA_ACCESS) return false
        if (pending == null) return true
        if (grantResults.firstOrNull() != PackageManager.PERMISSION_GRANTED) {
            finish(error = "camera_denied")
            return true
        }
        try { launchCamera() } catch (_: Exception) { finish(error = "photo_unavailable") }
        return true
    }

    fun onActivityResult(requestCode: Int, resultCode: Int, data: Intent?): Boolean {
        if (requestCode != LIBRARY && requestCode != CAMERA) return false
        val operation = pending ?: return true
        if (resultCode != Activity.RESULT_OK) {
            finish()
            return true
        }
        val uri = (if (requestCode == CAMERA) captureUri else data?.data)
        if (uri == null) {
            finish(error = "photo_unavailable")
            return true
        }
        worker.execute {
            val bytes = try {
                readPhoto(uri)
            } catch (_: Exception) {
                null
            }
            activity.runOnUiThread {
                if (pending === operation) finish(bytes, if (bytes == null) "photo_unreadable" else null)
            }
        }
        return true
    }

    private fun readPhoto(uri: Uri): ByteArray? {
        val bitmap = if (Build.VERSION.SDK_INT >= 28) {
            ImageDecoder.decodeBitmap(ImageDecoder.createSource(activity.contentResolver, uri)) { decoder, info, _ ->
                val size = info.size
                val ratio = minOf(1.0, PHOTO_EDGE.toDouble() / maxOf(size.width, size.height))
                decoder.setTargetSize(maxOf(1, (size.width * ratio).toInt()), maxOf(1, (size.height * ratio).toInt()))
                decoder.allocator = ImageDecoder.ALLOCATOR_SOFTWARE
            }
        } else {
            legacyPhoto(uri) ?: return null
        }
        val output = ByteArrayOutputStream()
        return try {
            if (bitmap.compress(Bitmap.CompressFormat.JPEG, 90, output)) output.toByteArray() else null
        } finally {
            bitmap.recycle()
        }
    }

    private fun legacyPhoto(uri: Uri): Bitmap? {
        val resolver = activity.contentResolver
        val options = BitmapFactory.Options().apply { inJustDecodeBounds = true }
        resolver.openInputStream(uri)?.use { BitmapFactory.decodeStream(it, null, options) }
        if (options.outWidth <= 0 || options.outHeight <= 0) return null
        options.inSampleSize = 1
        while (maxOf(options.outWidth, options.outHeight) / options.inSampleSize > PHOTO_EDGE) {
            options.inSampleSize *= 2
        }
        options.inJustDecodeBounds = false
        val bitmap = resolver.openInputStream(uri)?.use { BitmapFactory.decodeStream(it, null, options) }
            ?: return null
        val orientation = try {
            resolver.openInputStream(uri)?.use {
                ExifInterface(it).getAttributeInt(ExifInterface.TAG_ORIENTATION, ExifInterface.ORIENTATION_NORMAL)
            }
        } catch (_: Exception) {
            null
        }
        val transform = Matrix().apply {
            when (orientation) {
                ExifInterface.ORIENTATION_FLIP_HORIZONTAL -> setScale(-1f, 1f)
                ExifInterface.ORIENTATION_ROTATE_180 -> setRotate(180f)
                ExifInterface.ORIENTATION_FLIP_VERTICAL -> setScale(1f, -1f)
                ExifInterface.ORIENTATION_TRANSPOSE -> {
                    setRotate(90f)
                    postScale(-1f, 1f)
                }
                ExifInterface.ORIENTATION_ROTATE_90 -> setRotate(90f)
                ExifInterface.ORIENTATION_TRANSVERSE -> {
                    setRotate(270f)
                    postScale(-1f, 1f)
                }
                ExifInterface.ORIENTATION_ROTATE_270 -> setRotate(270f)
            }
        }
        if (transform.isIdentity) return bitmap
        return Bitmap.createBitmap(bitmap, 0, 0, bitmap.width, bitmap.height, transform, true).also {
            if (it !== bitmap) bitmap.recycle()
        }
    }

    private fun finish(bytes: ByteArray? = null, error: String? = null) {
        val result = pending
        pending = null
        captureUri?.let { activity.revokeUriPermission(it, GRANTS) }
        captureUri = null
        captureFile?.delete()
        captureFile = null
        if (error == null) result?.success(bytes) else result?.error(error, null, null)
    }

    fun dispose() {
        finish()
        worker.shutdownNow()
    }

    private companion object {
        const val LIBRARY = 6130
        const val CAMERA = 6131
        const val CAMERA_ACCESS = 6132
        const val PHOTO_EDGE = 512
        const val GRANTS = Intent.FLAG_GRANT_READ_URI_PERMISSION or Intent.FLAG_GRANT_WRITE_URI_PERMISSION
    }
}
