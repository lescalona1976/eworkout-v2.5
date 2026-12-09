// Un cuadro de un video en iOS, para el PDF del dossier de eAuction 2.0 (16-Nov-2026).
//
// AVAssetImageGenerator lee solo lo necesario del archivo (el índice va al principio en los videos de la subasta) y
// devuelve el cuadro sin reproducir el video. Corre en una cola de fondo: con un video de 27 MB por la red, el hilo
// principal no se toca. La orientación del video se respeta (appliesPreferredTrackTransform). Con una tolerancia de un
// segundo toma el cuadro clave más cercano, que es mucho más rápido que decodificar el exacto.
import AVFoundation
import Flutter
import UIKit

public class VideoFramePlugin: NSObject, FlutterPlugin {
  public static func register(with registrar: FlutterPluginRegistrar) {
    let channel = FlutterMethodChannel(name: "eauction/video_frame", binaryMessenger: registrar.messenger())
    registrar.addMethodCallDelegate(VideoFramePlugin(), channel: channel)
  }

  public func handle(_ call: FlutterMethodCall, result: @escaping FlutterResult) {
    guard call.method == "frameAt",
      let args = call.arguments as? [String: Any],
      let source = args["source"] as? String
    else {
      result(FlutterMethodNotImplemented)
      return
    }
    let isFile = args["isFile"] as? Bool ?? false
    let atMs = (args["atMs"] as? NSNumber)?.int64Value ?? 3000
    let maxWidth = (args["maxWidth"] as? NSNumber)?.intValue ?? 720
    guard let url = isFile ? URL(fileURLWithPath: source) : URL(string: source) else {
      result(nil)
      return
    }
    DispatchQueue.global(qos: .userInitiated).async {
      let data = VideoFramePlugin.frame(url: url, atMs: atMs, maxWidth: maxWidth)
      DispatchQueue.main.async {
        result(data.map { FlutterStandardTypedData(bytes: $0) })
      }
    }
  }

  // El cuadro en JPEG, o nil si no se pudo. Si el video dura menos que el segundo pedido, la mitad.
  static func frame(url: URL, atMs: Int64, maxWidth: Int) -> Data? {
    let asset = AVURLAsset(url: url)
    let generator = AVAssetImageGenerator(asset: asset)
    generator.appliesPreferredTrackTransform = true
    generator.maximumSize = CGSize(width: maxWidth, height: maxWidth)
    let tolerance = CMTime(seconds: 1, preferredTimescale: 600)
    generator.requestedTimeToleranceBefore = tolerance
    generator.requestedTimeToleranceAfter = tolerance
    var seconds = Double(atMs) / 1000
    let duration = CMTimeGetSeconds(asset.duration)
    if duration.isFinite && duration > 0 && duration <= seconds {
      seconds = duration / 2
    }
    guard let image = try? generator.copyCGImage(at: CMTime(seconds: seconds, preferredTimescale: 600), actualTime: nil)
    else {
      return nil
    }
    return UIImage(cgImage: image).jpegData(compressionQuality: 0.8)
  }
}
