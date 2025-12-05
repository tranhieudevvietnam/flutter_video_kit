import Flutter
import UIKit

public class FlutterVideoKitIosPlugin: NSObject, FlutterPlugin {
    public static func register(with registrar: FlutterPluginRegistrar) {
        let channel = FlutterMethodChannel(name: "flutter_video_kit_ios", binaryMessenger: registrar.messenger())
        let instance = FlutterVideoKitIosPlugin()
        registrar.addMethodCallDelegate(instance, channel: channel)
    }
    
    public func handle(_ call: FlutterMethodCall, result: @escaping FlutterResult) {
        guard let args = call.arguments as? [String: Any] else {
            result(FlutterError(code: "InvalidArgsType", message: "Invalid args type", details: nil))
            return
        }
        switch call.method {
        case "getPlatformVersion":
            result("iOS " + UIDevice.current.systemVersion)
        case "getThumbnail":
            // result("iOS " + UIDevice.current.systemVersion)
            let srcFile = args["srcFile"] as! String
            let destFile = args["destFile"] as! String
            let width = args["width"] as! Int
            let height = args["height"] as! Int
            VideoHelper.generateThumbnail(from: srcFile, to: destFile, width: width, height: height) { success in
                if success {
                    print("Create thumbnail success")
                    result(true)
                    
                } else {
                    print("Create thumbnail fail")
                    result(false)
                }
            }
        case "convertVideo":
            // Validate arguments
            guard let args = call.arguments as? [String: Any],
                  let inputPath = args["srcFile"] as? String else {
                result(FlutterError(code: "INVALID_ARGS", message: "Missing inputPath argument", details: nil))
                return
            }
            
            // Execute conversion logic
            VideoHelper.convertVideo(inputPath: inputPath) { outputPath, error in
                if let output = outputPath {
                    result(output) // Return the path of the converted file
                } else {
                    result(FlutterError(code: "CONVERT_FAILED", message: error, details: nil))
                }
            }
        case "checkHDR":
            guard let args = call.arguments as? [String: Any],
                  let inputPath = args["srcFile"] as? String else {
                result(FlutterError(code: "INVALID_ARGS", message: "Missing inputPath argument", details: nil))
                return
            }
            
            let isHdr = VideoHelper.isHDR(filePath: inputPath)
            result(isHdr)
        default:
            result(FlutterMethodNotImplemented)
        }
    }
}
