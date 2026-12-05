import CoreLocation
import Flutter
import UIKit

// PLATFORM(PE-016): one foreground Core Location fix; no Always/background access.
final class AddressLocationController: NSObject, CLLocationManagerDelegate {
  private var manager: CLLocationManager?
  private var requestID: String?
  private var pending: FlutterResult?
  private var timeout: DispatchWorkItem?
  private var acquiring = false
  private var permissionRequested = false

  override init() {
    super.init()
    NotificationCenter.default.addObserver(self, selector: #selector(backgrounded),
      name: UIApplication.didEnterBackgroundNotification, object: nil)
  }
  deinit { NotificationCenter.default.removeObserver(self) }

  func handle(_ call: FlutterMethodCall, result: @escaping FlutterResult) {
    guard let args = call.arguments as? [String: Any], let id = args["id"] as? String,
      id.range(of: "^[a-f0-9]{32}$", options: .regularExpression) != nil else {
      result(FlutterError(code: "invalid_request", message: nil, details: nil)); return
    }
    switch call.method {
    case "cancel":
      if requestID == id { finish(error: "cancelled") }
      result(nil)
    case "locate":
      guard pending == nil else { result(FlutterError(code: "unavailable", message: nil, details: nil)); return }
      requestID = id
      pending = result
      permissionRequested = false
      // Query service state off the main queue; manager/delegate operations stay main.
      DispatchQueue.global(qos: .userInitiated).async { [weak self] in
        let enabled = CLLocationManager.locationServicesEnabled()
        DispatchQueue.main.async {
          guard let self, self.requestID == id else { return }
          guard UIApplication.shared.applicationState != .background else { self.finish(error: "cancelled"); return }
          guard enabled else { self.finish(error: "services_disabled"); return }
          let manager = CLLocationManager()
          self.manager = manager
          manager.delegate = self
          manager.desiredAccuracy = kCLLocationAccuracyBest
          self.authorize(manager)
        }
      }
    default: result(FlutterMethodNotImplemented)
    }
  }

  private func authorize(_ manager: CLLocationManager) {
    guard self.manager === manager, pending != nil else { return }
    switch manager.authorizationStatus {
    case .notDetermined:
      if !permissionRequested { permissionRequested = true; manager.requestWhenInUseAuthorization() }
    case .denied, .restricted: finish(error: "denied")
    case .authorizedAlways, .authorizedWhenInUse: acquire(manager)
    @unknown default: finish(error: "unavailable")
    }
  }

  func locationManagerDidChangeAuthorization(_ manager: CLLocationManager) {
    guard self.manager === manager, pending != nil else { return }
    DispatchQueue.global(qos: .userInitiated).async { [weak self, weak manager] in
      let enabled = CLLocationManager.locationServicesEnabled()
      DispatchQueue.main.async {
        guard let self, let manager, self.manager === manager else { return }
        if enabled { self.authorize(manager) } else { self.finish(error: "services_disabled") }
      }
    }
  }

  private func acquire(_ manager: CLLocationManager) {
    guard !acquiring, self.manager === manager, pending != nil else { return }
    guard UIApplication.shared.applicationState != .background else { finish(error: "cancelled"); return }
    acquiring = true
    let task = DispatchWorkItem { [weak self, weak manager] in
      guard let self, let manager, self.manager === manager else { return }
      self.finish(error: "unavailable")
    }
    timeout = task
    DispatchQueue.main.asyncAfter(deadline: .now() + 20, execute: task)
    manager.requestLocation()
  }

  func locationManager(_ manager: CLLocationManager, didUpdateLocations locations: [CLLocation]) {
    guard self.manager === manager, pending != nil else { return }
    guard UIApplication.shared.applicationState != .background else { finish(error: "cancelled"); return }
    guard manager.authorizationStatus == .authorizedWhenInUse || manager.authorizationStatus == .authorizedAlways else {
      finish(error: "denied"); return
    }
    guard let location = locations.last(where: {
      CLLocationCoordinate2DIsValid($0.coordinate) && $0.horizontalAccuracy.isFinite &&
      $0.horizontalAccuracy >= 0 && abs($0.timestamp.timeIntervalSinceNow) <= 30
    }) else {
      // A stale one-shot reply is not a usable point; wait for a fresh update
      // within the original foreground acquisition deadline, then stop.
      manager.startUpdatingLocation()
      return
    }
    finish(location: location)
  }

  func locationManager(_ manager: CLLocationManager, didFailWithError error: Error) {
    guard self.manager === manager, pending != nil else { return }
    let code = (error as? CLError)?.code == .denied ? "denied" : "unavailable"
    DispatchQueue.global(qos: .userInitiated).async { [weak self, weak manager] in
      let enabled = CLLocationManager.locationServicesEnabled()
      DispatchQueue.main.async {
        guard let self, let manager, self.manager === manager else { return }
        self.finish(error: enabled ? code : "services_disabled")
      }
    }
  }

  // D-285: retire permission/service-state waits as well as active acquisition.
  @objc private func backgrounded() { finish(error: "cancelled") }

  private func finish(error: String? = nil, location: CLLocation? = nil) {
    guard let result = pending, let id = requestID else { return }
    pending = nil
    requestID = nil
    timeout?.cancel()
    timeout = nil
    manager?.delegate = nil
    manager?.stopUpdatingLocation()
    manager = nil
    acquiring = false
    if let location {
      result(["id": id, "latitude": location.coordinate.latitude, "longitude": location.coordinate.longitude])
    } else {
      result(FlutterError(code: error ?? "unavailable", message: nil, details: nil))
    }
  }
}
