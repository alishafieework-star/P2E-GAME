package ir.mci.mygame.p2e

import android.content.Intent
import android.view.WindowManager
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.EventChannel
import io.flutter.plugin.common.MethodChannel
import io.flutter.plugin.common.StandardMethodCodec

class MainActivity : FlutterActivity() {
    private var sms: SmsUserConsentHandler? = null
    private var installs: AndroidGameInstallHandler? = null
    private var inviteGallery: InviteGalleryHandler? = null
    private var profilePhoto: ProfilePhotoHandler? = null
    private var menuFeedback: MenuFeedbackHandler? = null
    private var gameAudioPolicy: GameAudioPolicyHandler? = null
    private var notificationDelivery: NotificationDeliveryHandler? = null
    private var addressLocation: AddressLocationHandler? = null
    private var responsibleUsage: MethodChannel? = null
    private var deviceStorage: MethodChannel? = null
    private var deviceDataUsage: MethodChannel? = null

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        val messenger = flutterEngine.dartExecutor.binaryMessenger
        // PLATFORM(PE-022): no screenshots or recents preview of secrets.
        MethodChannel(messenger, "ir.mci.mygame.p2e/secure_screen")
            .setMethodCallHandler { call, result ->
                if (call.method != "set") {
                    result.notImplemented()
                } else {
                    if (call.arguments == true) {
                        window.addFlags(WindowManager.LayoutParams.FLAG_SECURE)
                    } else {
                        window.clearFlags(WindowManager.LayoutParams.FLAG_SECURE)
                    }
                    result.success(null)
                }
            }
        responsibleUsage = MethodChannel(
            messenger,
            "ir.mci.mygame.p2e/responsible_usage",
            StandardMethodCodec.INSTANCE,
            messenger.makeBackgroundTaskQueue(),
        ).also { it.setMethodCallHandler(ResponsibleUsageHandler(this)) }
        deviceStorage = MethodChannel(
            messenger,
            "ir.mci.mygame.p2e/device_storage",
            StandardMethodCodec.INSTANCE,
            messenger.makeBackgroundTaskQueue(),
        ).also { it.setMethodCallHandler(DeviceStorageHandler(applicationContext)) }
        deviceDataUsage = MethodChannel(
            messenger,
            "ir.mci.mygame.p2e/device_data_usage",
            StandardMethodCodec.INSTANCE,
            messenger.makeBackgroundTaskQueue(),
        ).also { it.setMethodCallHandler(DeviceDataUsageHandler()) }
        val location = AddressLocationHandler(this)
        addressLocation = location
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "ir.mci.mygame.p2e/address_location")
            .setMethodCallHandler(location)
        val audioPolicy = GameAudioPolicyHandler(this)
        gameAudioPolicy = audioPolicy
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "ir.mci.mygame.p2e/game_audio_policy")
            .setMethodCallHandler(audioPolicy)
        EventChannel(flutterEngine.dartExecutor.binaryMessenger, "ir.mci.mygame.p2e/game_audio_silent")
            .setStreamHandler(audioPolicy)
        val feedback = MenuFeedbackHandler(this)
        menuFeedback = feedback
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "ir.mci.mygame.p2e/menu_feedback")
            .setMethodCallHandler(feedback)
        val delivery = NotificationDeliveryHandler(this)
        notificationDelivery = delivery
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "ir.mci.mygame.p2e/notification_delivery")
            .setMethodCallHandler(delivery)
        val gallery = InviteGalleryHandler(this)
        inviteGallery = gallery
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "ir.mci.mygame.p2e/invite_gallery")
            .setMethodCallHandler(gallery)
        val photo = ProfilePhotoHandler(this)
        profilePhoto = photo
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "ir.mci.mygame.p2e/profile_photo")
            .setMethodCallHandler(photo)
        val installHandler = AndroidGameInstallHandler(this)
        installs = installHandler
        installHandler.register()
        MethodChannel(
            flutterEngine.dartExecutor.binaryMessenger,
            "ir.mci.mygame.p2e/android_game_install",
        ).setMethodCallHandler(installHandler)
        val handler = SmsUserConsentHandler(this)
        sms = handler
        EventChannel(
            flutterEngine.dartExecutor.binaryMessenger,
            "ir.mci.mygame.p2e/otp_sms",
        ).setStreamHandler(handler)
        MethodChannel(
            flutterEngine.dartExecutor.binaryMessenger,
            "ir.mci.mygame.p2e/otp_sms_access",
        ).setMethodCallHandler { call, result ->
            // PLATFORM(PE-005): User Consent does not use an inbox permission.
            if (call.method == "ensure" || call.method == "status") {
                result.success(true)
            } else {
                result.notImplemented()
            }
        }
    }

    override fun onCreate(savedInstanceState: android.os.Bundle?) {
        super.onCreate(savedInstanceState)
        notificationDelivery?.capture(intent)
    }

    override fun onNewIntent(intent: Intent) {
        super.onNewIntent(intent)
        notificationDelivery?.capture(intent)
    }

    override fun cleanUpFlutterEngine(flutterEngine: FlutterEngine) {
        deviceStorage?.setMethodCallHandler(null)
        deviceStorage = null
        deviceDataUsage?.setMethodCallHandler(null)
        deviceDataUsage = null
        responsibleUsage?.setMethodCallHandler(null)
        responsibleUsage = null
        super.cleanUpFlutterEngine(flutterEngine)
    }

    override fun onRequestPermissionsResult(
        requestCode: Int,
        permissions: Array<out String>,
        grantResults: IntArray,
    ) {
        if (profilePhoto?.onPermissionResult(requestCode, grantResults) == true) return
        if (requestCode == AddressLocationHandler.PERMISSION_REQUEST) {
            addressLocation?.onPermissionResult()
            return
        }
        if (requestCode == AndroidGameInstallHandler.NOTIFICATION_REQUEST) {
            installs?.onNotificationPermission(
                grantResults.firstOrNull() == android.content.pm.PackageManager.PERMISSION_GRANTED,
            )
            return
        }
        if (requestCode == InviteGalleryHandler.WRITE_REQUEST) {
            inviteGallery?.onStoragePermission(
                grantResults.firstOrNull() == android.content.pm.PackageManager.PERMISSION_GRANTED,
            )
            return
        }
        super.onRequestPermissionsResult(requestCode, permissions, grantResults)
    }

    override fun onResume() {
        super.onResume()
        // PLATFORM(PE-023): back in MyGame, so no installed game is being timed.
        GamePlayLimitService.stop(this)
    }

    override fun onStart() {
        super.onStart()
        addressLocation?.onStart()
    }

    override fun onStop() {
        addressLocation?.onStop()
        super.onStop()
    }

    override fun onDestroy() {
        addressLocation?.dispose()
        addressLocation = null
        gameAudioPolicy?.dispose()
        gameAudioPolicy = null
        menuFeedback?.dispose()
        menuFeedback = null
        notificationDelivery?.dispose()
        notificationDelivery = null
        profilePhoto?.dispose()
        profilePhoto = null
        inviteGallery?.dispose()
        inviteGallery = null
        installs?.dispose()
        installs = null
        super.onDestroy()
    }

    @Deprecated("FlutterActivity still delivers the consent result here.")
    override fun onActivityResult(requestCode: Int, resultCode: Int, data: Intent?) {
        if (profilePhoto?.onActivityResult(requestCode, resultCode, data) == true) return
        if (sms?.onActivityResult(requestCode, resultCode, data) == true) return
        super.onActivityResult(requestCode, resultCode, data)
    }
}
