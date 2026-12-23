import Flutter
import UIKit
import AVFoundation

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
    let registrar = engineBridge.pluginRegistry.registrar(forPlugin: "PlaylistMetadata")!
    let channel = FlutterMethodChannel(name: "playlist/platform", binaryMessenger: registrar.messenger())
    channel.setMethodCallHandler { call, result in
      guard call.method == "metadata" else {
        if call.method == "initialPlayerLink" { result(false) }
        else { result(FlutterMethodNotImplemented) }
        return
      }
      guard let args = call.arguments as? [String: Any], let path = args["path"] as? String else {
        result(FlutterError(code: "path", message: "Missing file path", details: nil))
        return
      }
      DispatchQueue.global(qos: .userInitiated).async {
        let asset = AVURLAsset(url: URL(fileURLWithPath: path))
        var data: [String: Any] = [:]
        for item in asset.commonMetadata {
          if item.commonKey == .commonKeyTitle { data["title"] = item.stringValue }
          if item.commonKey == .commonKeyArtist { data["artist"] = item.stringValue }
          if item.commonKey == .commonKeyArtwork, let bytes = item.dataValue, bytes.count <= 8 * 1024 * 1024 {
            data["artwork"] = FlutterStandardTypedData(bytes: bytes)
          }
        }
        let seconds = CMTimeGetSeconds(asset.duration)
        if seconds.isFinite && seconds > 0 { data["durationMs"] = Int(seconds * 1000) }
        DispatchQueue.main.async { result(data) }
      }
    }
  }
}
