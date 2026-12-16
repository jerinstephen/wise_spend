import Flutter
import UIKit
import BackgroundTasks

@main
@objc class AppDelegate: FlutterAppDelegate, FlutterImplicitEngineDelegate {
  override func application(
    _ application: UIApplication,
    didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?
  ) -> Bool {
    return super.application(application, didFinishLaunchingWithOptions: launchOptions)
  }

  func didInitializeImplicitFlutterEngine(_ engineBridge: FlutterImplicitEngineBridge) {
    GeneratedPluginRegistrant.register(with: engineBridge.pluginRegistry)
    if let registrar = engineBridge.pluginRegistry.registrar(forPlugin: "WorkbenchChannels") {
      let flavorChannel = FlutterMethodChannel(
        name: "com.wisespend/flavor",
        binaryMessenger: registrar.messenger()
      )
      flavorChannel.setMethodCallHandler { call, result in
        if call.method == "getFlavor" {
          result("manual")
        } else {
          result(FlutterMethodNotImplemented)
        }
      }
    }
  }
}
