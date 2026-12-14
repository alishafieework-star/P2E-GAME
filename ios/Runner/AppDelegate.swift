import AVFoundation
import Flutter
import ImageIO
import Photos
import PhotosUI
import UIKit
import UniformTypeIdentifiers
import UserNotifications

@main
@objc class AppDelegate: FlutterAppDelegate, FlutterImplicitEngineDelegate {
  private let profilePhoto = ProfilePhotoController()
  private var menuFeedback: AVAudioPlayer?
  private let gameAudioPolicy = GameAudioPolicyController()
  private let addressLocation = AddressLocationController()
  private let deviceStorage = DeviceStorageController()
  private let notificationDelivery = NotificationDeliveryController()
  override func application(
    _ application: UIApplication,
    didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?
  ) -> Bool {
    return super.application(application, didFinishLaunchingWithOptions: launchOptions)
  }

  // PLATFORM(PE-021): remember which notification opened the app.
  override func userNotificationCenter(
    _ center: UNUserNotificationCenter,
    didReceive response: UNNotificationResponse,
    withCompletionHandler completionHandler: @escaping () -> Void
  ) {
    if let payload = response.notification.request.content.userInfo["payload"] as? String {
      notificationDelivery.launchPayload = payload
    }
    super.userNotificationCenter(center, didReceive: response, withCompletionHandler: completionHandler)
  }

  func didInitializeImplicitFlutterEngine(_ engineBridge: FlutterImplicitEngineBridge) {
    GeneratedPluginRegistrant.register(with: engineBridge.pluginRegistry)
    let secureScreen = FlutterMethodChannel(
      name: "ir.mci.mygame.p2e/secure_screen",
      binaryMessenger: engineBridge.applicationRegistrar.messenger()
    )
    secureScreen.setMethodCallHandler { call, result in
      if call.method == "set" {
        SceneDelegate.secureScreen = (call.arguments as? Bool) ?? false
        result(nil)
      } else {
        result(FlutterMethodNotImplemented)
      }
    }
    let location = FlutterMethodChannel(
      name: "ir.mci.mygame.p2e/address_location",
      binaryMessenger: engineBridge.applicationRegistrar.messenger()
    )
    location.setMethodCallHandler(addressLocation.handle)
    let storage = FlutterMethodChannel(
      name: "ir.mci.mygame.p2e/device_storage",
      binaryMessenger: engineBridge.applicationRegistrar.messenger()
    )
    storage.setMethodCallHandler(deviceStorage.handle)
    let delivery = FlutterMethodChannel(
      name: "ir.mci.mygame.p2e/notification_delivery",
      binaryMessenger: engineBridge.applicationRegistrar.messenger()
    )
    delivery.setMethodCallHandler(notificationDelivery.handle)
    let gamePolicy = FlutterMethodChannel(
      name: "ir.mci.mygame.p2e/game_audio_policy",
      binaryMessenger: engineBridge.applicationRegistrar.messenger()
    )
    gamePolicy.setMethodCallHandler(gameAudioPolicy.handle)
    let feedback = FlutterMethodChannel(
      name: "ir.mci.mygame.p2e/menu_feedback",
      binaryMessenger: engineBridge.applicationRegistrar.messenger()
    )
    feedback.setMethodCallHandler { [weak self] call, result in
      guard let self else { result(false); return }
      // PLATFORM(PE-012): same bundled PCM; ambient honors silent/lock and mixes.
      switch call.method {
      case "prepare":
        guard let bytes = call.arguments as? FlutterStandardTypedData,
          (44...65536).contains(bytes.data.count) else {
          result(FlutterError(code: "invalid_audio", message: nil, details: nil))
          return
        }
        do {
          try self.gameAudioPolicy.refresh()
          self.menuFeedback = try AVAudioPlayer(data: bytes.data)
          guard self.menuFeedback?.prepareToPlay() == true else {
            result(FlutterError(code: "audio_load_failed", message: nil, details: nil))
            return
          }
          result(nil)
        } catch {
          self.menuFeedback = nil
          result(FlutterError(code: "audio_load_failed", message: nil, details: nil))
        }
      case "play":
        guard let args = call.arguments as? [String: Any],
          let gain = args["gain"] as? NSNumber,
          gain.doubleValue.isFinite, gain.doubleValue > 0, gain.doubleValue <= 1 else {
          result(FlutterError(code: "invalid_gain", message: nil, details: nil))
          return
        }
        guard UIApplication.shared.applicationState == .active,
          !self.gameAudioPolicy.hasGame,
          let player = self.menuFeedback else { result(false); return }
        player.currentTime = 0
        player.volume = gain.floatValue
        result(player.play())
      default: result(FlutterMethodNotImplemented)
      }
    }
    let photo = FlutterMethodChannel(
      name: "ir.mci.mygame.p2e/profile_photo",
      binaryMessenger: engineBridge.applicationRegistrar.messenger()
    )
    photo.setMethodCallHandler(profilePhoto.handle)
    let gallery = FlutterMethodChannel(
      name: "ir.mci.mygame.p2e/invite_gallery",
      binaryMessenger: engineBridge.applicationRegistrar.messenger()
    )
    gallery.setMethodCallHandler { call, result in
      switch call.method {
      case "ensureAccess":
        PHPhotoLibrary.requestAuthorization(for: .addOnly) { status in
          DispatchQueue.main.async { result(status == .authorized) }
        }
      case "savePng":
        guard PHPhotoLibrary.authorizationStatus(for: .addOnly) == .authorized,
          let bytes = call.arguments as? FlutterStandardTypedData, !bytes.data.isEmpty else {
          result(FlutterError(code: "gallery_access_denied", message: nil, details: nil))
          return
        }
        PHPhotoLibrary.shared().performChanges {
          let request = PHAssetCreationRequest.forAsset()
          let options = PHAssetResourceCreationOptions()
          options.originalFilename = "My-Game-Invite.png"
          request.addResource(with: .photo, data: bytes.data, options: options)
        } completionHandler: { success, _ in
          DispatchQueue.main.async {
            if success {
              result(nil)
            } else {
              result(FlutterError(code: "gallery_write_failed", message: nil, details: nil))
            }
          }
        }
      default:
        result(FlutterMethodNotImplemented)
      }
    }
  }
}

// PLATFORM(PE-014): iOS has no public Ring/Silent reader; categories honor policy.
private final class GameAudioPolicyController {
  private var stages: [String: Bool] = [:]
  var hasGame: Bool { !stages.isEmpty }

  func refresh() throws { try apply(stages) }

  private func apply(_ proposed: [String: Bool]) throws {
    let session = AVAudioSession.sharedInstance()
    if proposed.isEmpty || proposed.values.contains(true) {
      try session.setCategory(.ambient, mode: .default)
    } else {
      try session.setCategory(.playback, mode: .default, options: [.mixWithOthers])
    }
    if !proposed.isEmpty { try session.setActive(true) }
  }

  func handle(_ call: FlutterMethodCall, result: @escaping FlutterResult) {
    var proposed = stages
    switch call.method {
    case "configure":
      guard let args = call.arguments as? [String: Any],
        let stage = args["stage"] as? String, !stage.isEmpty,
        let mute = args["muteWhenSilent"] as? Bool else {
        result(FlutterError(code: "invalid_policy", message: nil, details: nil)); return
      }
      proposed[stage] = mute
    case "release":
      guard let stage = call.arguments as? String else {
        result(FlutterError(code: "invalid_policy", message: nil, details: nil)); return
      }
      proposed.removeValue(forKey: stage)
    default: result(FlutterMethodNotImplemented); return
    }
    do {
      try apply(proposed)
      stages = proposed
      // Actual Silent behavior is enforced by the category, not a guessed flag.
      result(call.method == "configure" ? false : nil)
    } catch {
      result(FlutterError(code: "audio_policy_failed", message: nil, details: nil))
    }
  }
}

private final class ProfilePhotoController: NSObject, PHPickerViewControllerDelegate,
  UIImagePickerControllerDelegate, UINavigationControllerDelegate, UIAdaptivePresentationControllerDelegate {
  private let photoEdge = 512
  private var pending: FlutterResult?

  func handle(_ call: FlutterMethodCall, result: @escaping FlutterResult) {
    guard call.method == "select" else {
      result(FlutterMethodNotImplemented)
      return
    }
    guard pending == nil else {
      result(FlutterError(code: "photo_busy", message: nil, details: nil))
      return
    }
    pending = result
    switch call.arguments as? String {
    case "library": openLibrary()
    case "camera": openCamera()
    default: finish(error: "photo_source")
    }
  }

  private var presenter: UIViewController? {
    let root = UIApplication.shared.connectedScenes
      .compactMap { $0 as? UIWindowScene }
      .filter { $0.activationState == .foregroundActive || $0.activationState == .foregroundInactive }
      .flatMap(\.windows)
      .first(where: \.isKeyWindow)?.rootViewController
    var top = root
    while let presented = top?.presentedViewController { top = presented }
    return top
  }

  private func openLibrary() {
    guard let presenter else { finish(error: "photo_unavailable"); return }
    var config = PHPickerConfiguration()
    config.filter = .images
    config.selectionLimit = 1
    let picker = PHPickerViewController(configuration: config)
    picker.delegate = self
    presenter.present(picker, animated: true)
    picker.presentationController?.delegate = self
  }

  private func openCamera() {
    guard UIImagePickerController.isSourceTypeAvailable(.camera) else {
      finish(error: "photo_unavailable")
      return
    }
    switch AVCaptureDevice.authorizationStatus(for: .video) {
    case .authorized: presentCamera()
    case .notDetermined:
      AVCaptureDevice.requestAccess(for: .video) { [weak self] allowed in
        DispatchQueue.main.async {
          guard let self else { return }
          if allowed { self.presentCamera() } else { self.finish(error: "camera_denied") }
        }
      }
    default: finish(error: "camera_denied")
    }
  }

  private func presentCamera() {
    guard let presenter else { finish(error: "photo_unavailable"); return }
    let picker = UIImagePickerController()
    picker.sourceType = .camera
    picker.mediaTypes = [UTType.image.identifier]
    picker.cameraCaptureMode = .photo
    picker.modalPresentationStyle = .fullScreen
    picker.delegate = self
    presenter.present(picker, animated: true)
  }

  func picker(_ picker: PHPickerViewController, didFinishPicking results: [PHPickerResult]) {
    picker.presentationController?.delegate = nil
    picker.dismiss(animated: true) { [weak self] in
      guard let self else { return }
      guard let provider = results.first?.itemProvider else { self.finish(); return }
      guard let type = provider.registeredTypeIdentifiers.first(where: {
        UTType($0)?.conforms(to: .image) == true
      }) else { self.finish(error: "photo_unreadable"); return }
      provider.loadFileRepresentation(forTypeIdentifier: type) { [weak self] url, _ in
        guard let self else { return }
        let photo = url.flatMap { self.thumbnail(at: $0) }
        DispatchQueue.main.async { self.finish(photo, error: photo == nil ? "photo_unreadable" : nil) }
      }
    }
  }

  func presentationControllerDidDismiss(_ presentationController: UIPresentationController) {
    finish()
  }

  func imagePickerControllerDidCancel(_ picker: UIImagePickerController) {
    picker.dismiss(animated: true) { [weak self] in self?.finish() }
  }

  func imagePickerController(
    _ picker: UIImagePickerController,
    didFinishPickingMediaWithInfo info: [UIImagePickerController.InfoKey: Any]
  ) {
    picker.dismiss(animated: true) { [weak self] in
      guard let self else { return }
      let jpeg = (info[.originalImage] as? UIImage).flatMap(self.cameraThumbnail)
      self.finish(jpeg, error: jpeg == nil ? "photo_unreadable" : nil)
    }
  }

  private func thumbnail(at url: URL) -> Data? {
    guard let source = CGImageSourceCreateWithURL(url as CFURL, nil) else { return nil }
    let options = [
      kCGImageSourceCreateThumbnailFromImageAlways: true,
      kCGImageSourceCreateThumbnailWithTransform: true,
      kCGImageSourceThumbnailMaxPixelSize: photoEdge
    ] as CFDictionary
    guard let image = CGImageSourceCreateThumbnailAtIndex(source, 0, options) else { return nil }
    return UIImage(cgImage: image).jpegData(compressionQuality: 0.9)
  }

  private func cameraThumbnail(_ image: UIImage) -> Data? {
    let length = max(image.size.width, image.size.height)
    guard length > 0 else { return nil }
    let ratio = min(1, CGFloat(photoEdge) / length)
    let target = CGSize(width: max(1, (image.size.width * ratio).rounded()),
                        height: max(1, (image.size.height * ratio).rounded()))
    let format = UIGraphicsImageRendererFormat()
    format.scale = 1
    format.opaque = true
    return UIGraphicsImageRenderer(size: target, format: format).jpegData(withCompressionQuality: 0.9) { _ in
      image.draw(in: CGRect(origin: .zero, size: target))
    }
  }

  private func finish(_ bytes: Data? = nil, error: String? = nil) {
    let result = pending
    pending = nil
    if let error {
      result?(FlutterError(code: error, message: nil, details: nil))
    } else if let bytes {
      result?(FlutterStandardTypedData(bytes: bytes))
    } else {
      result?(nil)
    }
  }
}
