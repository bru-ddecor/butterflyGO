import Flutter
import UIKit
import Photos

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
        if call.method == "save", let png = call.arguments as? FlutterStandardTypedData {
          PHPhotoLibrary.shared().performChanges({
            let request = PHAssetCreationRequest.forAsset()
            request.addResource(with: .photo, data: png.data, options: nil)
          }) { success, error in
            DispatchQueue.main.async {
              if success {
                result(true)
              } else {
                var code = "save"
                if #available(iOS 14, *) {
                  let status = PHPhotoLibrary.authorizationStatus(for: .addOnly)
                  if status == .denied || status == .restricted { code = "permission" }
                }
                result(FlutterError(code: code, message: error?.localizedDescription, details: nil))
              }
            }
          }
          return
        }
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
