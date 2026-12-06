import Flutter
import Foundation

final class DeviceStorageController {
  private let worker = DispatchQueue(label: "ir.mci.mygame.p2e.device-storage", qos: .utility)

  func handle(_ call: FlutterMethodCall, result: @escaping FlutterResult) {
    guard call.method == "readUsage" else {
      result(FlutterMethodNotImplemented)
      return
    }
    worker.async {
      let usage = self.readUsage()
      DispatchQueue.main.async { result(usage) }
    }
  }

  private func readUsage() -> [String: Int64]? {
    let home = URL(fileURLWithPath: NSHomeDirectory(), isDirectory: true)
    guard let volume = try? home.resourceValues(forKeys: [.volumeTotalCapacityKey]),
      let capacity = volume.volumeTotalCapacity, capacity > 0,
      let dataBytes = allocatedBytes(in: home),
      let appBytes = allocatedBytes(in: Bundle.main.bundleURL) else { return nil }
    let (used, overflow) = appBytes.addingReportingOverflow(dataBytes)
    guard !overflow, used <= Int64(capacity) else { return nil }
    return ["appBytes": used, "volumeBytes": Int64(capacity)]
  }

  private func allocatedBytes(in root: URL) -> Int64? {
    let keys: Set<URLResourceKey> = [
      .isRegularFileKey, .isSymbolicLinkKey, .totalFileAllocatedSizeKey, .fileAllocatedSizeKey,
    ]
    var failed = false
    guard let files = FileManager.default.enumerator(
      at: root, includingPropertiesForKeys: Array(keys), options: [],
      errorHandler: { _, _ in
        failed = true
        return false
      }
    ) else { return nil }

    var bytes: Int64 = 0
    for case let file as URL in files {
      guard let values = try? file.resourceValues(forKeys: keys) else { return nil }
      if values.isSymbolicLink == true {
        files.skipDescendants()
        continue
      }
      guard values.isRegularFile == true else { continue }
      guard let size = values.totalFileAllocatedSize ?? values.fileAllocatedSize,
        size >= 0 else { return nil }
      let (next, overflow) = bytes.addingReportingOverflow(Int64(size))
      guard !overflow else { return nil }
      bytes = next
    }
    return failed ? nil : bytes
  }
}
