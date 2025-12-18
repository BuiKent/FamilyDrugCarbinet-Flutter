import Flutter
import UIKit
import FirebaseCore

@main
@objc class AppDelegate: FlutterAppDelegate {
  override func application(
    _ application: UIApplication,
    didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?
  ) -> Bool {
    GeneratedPluginRegistrant.register(with: self)
    FirebaseApp.configure()
    
    // Setup MethodChannel for config
    setupMethodChannel()
    
    return super.application(application, didFinishLaunchingWithOptions: launchOptions)
  }
  
  private func setupMethodChannel() {
    guard let controller = window?.rootViewController as? FlutterViewController else {
      return
    }
    
    let channel = FlutterMethodChannel(
      name: "com.superkent.familydrugcarbinet/config",
      binaryMessenger: controller.binaryMessenger
    )
    
    channel.setMethodCallHandler { [weak self] (call, result) in
      if call.method == "getAdConfig" {
        // Read from Info.plist or return test IDs
        // For iOS, you can add custom keys to Info.plist or use environment
        let config: [String: String] = [
          "bannerId": self?.getAdId(key: "ADMOB_BANNER_ID") ?? "ca-app-pub-3940256099942544/2435281174",
          "interstitialId": self?.getAdId(key: "ADMOB_INTERSTITIAL_ID") ?? "ca-app-pub-3940256099942544/4411468910",
          "appOpenId": self?.getAdId(key: "ADMOB_APP_OPEN_ID") ?? "ca-app-pub-3940256099942544/5575463023"
        ]
        result(config)
      } else {
        result(FlutterMethodNotImplemented)
      }
    }
  }
  
  private func getAdId(key: String) -> String? {
    // Try to read from Info.plist custom keys
    return Bundle.main.object(forInfoDictionaryKey: key) as? String
  }
}
