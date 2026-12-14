import Flutter
import UIKit

class SceneDelegate: FlutterSceneDelegate {
  // PLATFORM(PE-022): cover secrets in the app-switcher snapshot.
  static var secureScreen = false
  private var cover: UIView?

  override func sceneWillResignActive(_ scene: UIScene) {
    super.sceneWillResignActive(scene)
    guard SceneDelegate.secureScreen, cover == nil, let window = window else { return }
    let view = UIView(frame: window.bounds)
    view.backgroundColor = .black
    view.autoresizingMask = [.flexibleWidth, .flexibleHeight]
    window.addSubview(view)
    cover = view
  }

  override func sceneDidBecomeActive(_ scene: UIScene) {
    super.sceneDidBecomeActive(scene)
    cover?.removeFromSuperview()
    cover = nil
  }
}
