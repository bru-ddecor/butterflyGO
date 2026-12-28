import Flutter
import UIKit

@main
@objc class AppDelegate: FlutterAppDelegate {
  override func application(
    _ application: UIApplication,
    didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?
  ) -> Bool {
    GeneratedPluginRegistrant.register(with: self)
    if let controller = window?.rootViewController as? FlutterViewController {
      let channel = FlutterMethodChannel(name: "butterfly/card", binaryMessenger: controller.binaryMessenger)
      var observer: NSObjectProtocol?
      channel.setMethodCallHandler { call, result in
        guard call.method == "listen" else { result(FlutterMethodNotImplemented); return }
        let center = NotificationCenter.default
        if let token = observer { center.removeObserver(token); observer = nil }
        if call.arguments as? Bool == true {
          observer = center.addObserver(forName: UIApplication.userDidTakeScreenshotNotification,
                                        object: nil, queue: .main) { _ in
            channel.invokeMethod("screenshot", arguments: nil)
          }
        }
        result(nil)
      }
    }
    return super.application(application, didFinishLaunchingWithOptions: launchOptions)
  }
}
