package ir.mci.mygame.p2e

import android.app.Activity
import android.content.Context
import android.media.AudioAttributes
import android.media.AudioManager
import android.media.SoundPool
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel
import java.io.File

// PLATFORM(PE-012): source-identical PCM feedback with app-local gain.
class MenuFeedbackHandler(private val activity: Activity) : MethodChannel.MethodCallHandler {
    private var pool: SoundPool? = null
    private var sample = 0
    private var ready = false
    private var pending: MethodChannel.Result? = null
    private var temporary: File? = null

    override fun onMethodCall(call: MethodCall, result: MethodChannel.Result) {
        when (call.method) {
            "prepare" -> prepare(call.arguments as? ByteArray, result)
            "play" -> {
                val gain = call.argument<Number>("gain")?.toFloat()
                val manager = activity.getSystemService(Context.AUDIO_SERVICE) as AudioManager
                if (gain == null || !gain.isFinite() || gain <= 0f || gain > 1f) {
                    result.error("invalid_gain", null, null)
                } else if (!ready || !activity.hasWindowFocus() ||
                    manager.ringerMode != AudioManager.RINGER_MODE_NORMAL) {
                    result.success(false)
                } else {
                    result.success((pool?.play(sample, gain, gain, 1, 0, 1f) ?: 0) > 0)
                }
            }
            else -> result.notImplemented()
        }
    }

    private fun prepare(bytes: ByteArray?, result: MethodChannel.Result) {
        if (ready) { result.success(null); return }
        if (pending != null) { result.error("preparing", null, null); return }
        if (bytes == null || bytes.size !in 44..65536) {
            result.error("invalid_audio", null, null); return
        }
        try {
            pool?.release()
            val sound = SoundPool.Builder().setMaxStreams(2).setAudioAttributes(
                AudioAttributes.Builder()
                    .setUsage(AudioAttributes.USAGE_ASSISTANCE_SONIFICATION)
                    .setContentType(AudioAttributes.CONTENT_TYPE_SONIFICATION).build(),
            ).build()
            pool = sound
            pending = result
            val file = File.createTempFile("mygame-menu-", ".wav", activity.cacheDir)
            temporary = file
            file.writeBytes(bytes)
            sound.setOnLoadCompleteListener { _, id, status ->
                if (pool !== sound) return@setOnLoadCompleteListener
                temporary?.delete()
                temporary = null
                ready = status == 0 && id == sample
                val completion = pending
                pending = null
                if (ready) completion?.success(null)
                else completion?.error("audio_load_failed", null, null)
            }
            sample = sound.load(file.absolutePath, 1)
            if (sample == 0) throw IllegalStateException("audio_load_failed")
        } catch (_: Exception) {
            val completion = pending ?: result
            pending = null
            temporary?.delete()
            temporary = null
            pool?.release()
            pool = null
            completion.error("audio_load_failed", null, null)
        }
    }

    fun dispose() {
        ready = false
        pool?.setOnLoadCompleteListener(null)
        pool?.release()
        pool = null
        temporary?.delete()
        temporary = null
        pending?.error("audio_disposed", null, null)
        pending = null
    }
}
