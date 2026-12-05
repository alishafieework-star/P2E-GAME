package ir.mci.mygame.p2e

import android.content.BroadcastReceiver
import android.content.Context
import android.content.Intent
import android.content.IntentFilter
import android.media.AudioManager
import io.flutter.plugin.common.EventChannel
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel

// PLATFORM(PE-014): read ringer mode only; never modify system volume or DND.
class GameAudioPolicyHandler(private val context: Context) : MethodChannel.MethodCallHandler,
    EventChannel.StreamHandler {
    private val audio = context.getSystemService(Context.AUDIO_SERVICE) as AudioManager
    private var sink: EventChannel.EventSink? = null
    private var listening = false
    private val receiver = object : BroadcastReceiver() {
        override fun onReceive(context: Context?, intent: Intent?) {
            if (intent?.action == AudioManager.RINGER_MODE_CHANGED_ACTION) sink?.success(isSilent())
        }
    }
    private fun isSilent() = audio.ringerMode != AudioManager.RINGER_MODE_NORMAL
    override fun onMethodCall(call: MethodCall, result: MethodChannel.Result) {
        when (call.method) {
            "configure" -> {
                val stage = call.argument<String>("stage")
                val mute = call.argument<Boolean>("muteWhenSilent")
                if (stage.isNullOrEmpty() || mute == null) result.error("invalid_policy", null, null)
                else result.success(isSilent())
            }
            "release" -> result.success(null)
            else -> result.notImplemented()
        }
    }
    override fun onListen(arguments: Any?, events: EventChannel.EventSink) {
        sink = events
        if (!listening) {
            context.registerReceiver(receiver, IntentFilter(AudioManager.RINGER_MODE_CHANGED_ACTION))
            listening = true
        }
        events.success(isSilent())
    }
    override fun onCancel(arguments: Any?) = dispose()
    fun dispose() {
        if (listening) context.unregisterReceiver(receiver)
        listening = false
        sink = null
    }
}
