import AVFoundation
import CoreHaptics
import Flutter
import UIKit
import UserNotifications

// PLATFORM(PE-021): local notifications, sounds, vibration patterns and badge.
// iOS cannot give a background notification a custom haptic pattern, so the
// pattern plays through Core Haptics while the app is open; the system
// notification uses the default haptic. Timings are shared with Android.
final class NotificationDeliveryController {
  private var engine: CHHapticEngine?
  private var player: AVAudioPlayer?
  /// Payload of the notification the player tapped; Dart takes it once.
  var launchPayload: String?

  private static let sounds: [String: String] = [
    "chime": "notification_chime",
    "coinDrop": "notification_coin_drop",
    "levelUp": "notification_level_up",
    "softPop": "notification_soft_pop",
  ]

  func handle(_ call: FlutterMethodCall, result: @escaping FlutterResult) {
    let args = call.arguments as? [String: Any] ?? [:]
    switch call.method {
    case "vibrate":
      vibrate(timings(args))
      result(nil)
    case "previewSound":
      if let name = Self.sounds[args["sound"] as? String ?? ""] { preview(name) }
      result(nil)
    case "takeLaunchPayload":
      result(launchPayload)
      launchPayload = nil
    case "show": show(args, result: result)
    case "cancel":
      let id = args["id"] as? String ?? ""
      let center = UNUserNotificationCenter.current()
      center.removePendingNotificationRequests(withIdentifiers: [id])
      center.removeDeliveredNotifications(withIdentifiers: [id])
      result(nil)
    case "cancelAll":
      let center = UNUserNotificationCenter.current()
      center.removeAllPendingNotificationRequests()
      center.removeAllDeliveredNotifications()
      result(nil)
    case "setBadge":
      let count = max(0, (args["count"] as? NSNumber)?.intValue ?? 0)
      UNUserNotificationCenter.current().setBadgeCount(count) { error in
        DispatchQueue.main.async { result(error == nil) }
      }
    default: result(FlutterMethodNotImplemented)
    }
  }

  private func timings(_ args: [String: Any]) -> [Double] {
    ((args["timings"] as? [NSNumber]) ?? []).map { $0.doubleValue / 1000 }
  }

  private func vibrate(_ timings: [Double]) {
    guard !timings.isEmpty else { return }
    guard CHHapticEngine.capabilitiesForHardware().supportsHaptics else {
      UIImpactFeedbackGenerator(style: .medium).impactOccurred()
      return
    }
    do {
      if engine == nil {
        engine = try CHHapticEngine()
        engine?.resetHandler = { [weak self] in try? self?.engine?.start() }
        engine?.stoppedHandler = { _ in }
      }
      try engine?.start()
      var events: [CHHapticEvent] = []
      var cursor = 0.0
      var index = 0
      while index + 1 < timings.count {
        cursor += timings[index]
        let on = timings[index + 1]
        events.append(
          CHHapticEvent(
            eventType: .hapticContinuous,
            parameters: [
              CHHapticEventParameter(parameterID: .hapticIntensity, value: 1),
              CHHapticEventParameter(parameterID: .hapticSharpness, value: 0.5),
            ],
            relativeTime: cursor,
            duration: on))
        cursor += on
        index += 2
      }
      let pattern = try CHHapticPattern(events: events, parameters: [])
      try engine?.makePlayer(with: pattern).start(atTime: 0)
    } catch {
      UIImpactFeedbackGenerator(style: .medium).impactOccurred()
    }
  }

  private func assetPath(_ name: String) -> String? {
    let key = FlutterDartProject.lookupKey(forAsset: "assets/audio/notifications/\(name).wav")
    return Bundle.main.path(forResource: key, ofType: nil)
  }

  private func preview(_ name: String) {
    guard let path = assetPath(name) else { return }
    do {
      let audio = try AVAudioPlayer(contentsOf: URL(fileURLWithPath: path))
      player = audio
      audio.prepareToPlay()
      audio.play()
    } catch {}
  }

  /// UNNotificationSound only finds files in the bundle or Library/Sounds, so
  /// the Flutter asset is copied there once.
  private func installSound(_ name: String) -> String? {
    let file = "\(name).wav"
    guard let source = assetPath(name),
      let library = FileManager.default.urls(for: .libraryDirectory, in: .userDomainMask).first
    else { return nil }
    let folder = library.appendingPathComponent("Sounds", isDirectory: true)
    let target = folder.appendingPathComponent(file)
    do {
      try FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
      if !FileManager.default.fileExists(atPath: target.path) {
        try FileManager.default.copyItem(atPath: source, toPath: target.path)
      }
      return file
    } catch { return nil }
  }

  private func show(_ args: [String: Any], result: @escaping FlutterResult) {
    guard let id = args["id"] as? String else { result(false); return }
    let center = UNUserNotificationCenter.current()
    center.getNotificationSettings { [weak self] settings in
      guard let self,
        settings.authorizationStatus == .authorized
          || settings.authorizationStatus == .provisional
      else { DispatchQueue.main.async { result(false) }; return }
      let content = UNMutableNotificationContent()
      content.title = args["title"] as? String ?? ""
      content.body = args["body"] as? String ?? ""
      if let payload = args["payload"] as? String { content.userInfo = ["payload": payload] }
      if let name = Self.sounds[args["sound"] as? String ?? ""],
        let file = self.installSound(name)
      {
        content.sound = UNNotificationSound(named: UNNotificationSoundName(file))
      }
      center.add(UNNotificationRequest(identifier: id, content: content, trigger: nil)) { error in
        DispatchQueue.main.async { result(error == nil) }
      }
    }
  }
}
