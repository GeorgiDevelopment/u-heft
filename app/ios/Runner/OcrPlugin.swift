import Flutter
import UIKit
import Vision
import VisionKit

/// Dokumentenkamera (VisionKit) und Texterkennung (Vision) von Apple –
/// beides läuft vollständig auf dem Gerät, ohne Netzwerk.
final class OcrPlugin: NSObject, FlutterPlugin, VNDocumentCameraViewControllerDelegate {
  private var pendingScan: FlutterResult?

  static func register(with registrar: FlutterPluginRegistrar) {
    let channel = FlutterMethodChannel(name: "de.georgidevelopment.uheft/ocr", binaryMessenger: registrar.messenger())
    registrar.addMethodCallDelegate(OcrPlugin(), channel: channel)
  }

  func handle(_ call: FlutterMethodCall, result: @escaping FlutterResult) {
    if call.method == "scanDocument" {
      scanDocument(result: result)
      return
    }
    if call.method == "decodeQr", let args = call.arguments as? [String: Any], let path = args["path"] as? String {
      DispatchQueue.global(qos: .userInitiated).async {
        let text = Self.decodeQr(path: path)
        DispatchQueue.main.async { result(text) }
      }
      return
    }
    guard call.method == "recognize",
          let args = call.arguments as? [String: Any],
          let path = args["path"] as? String else {
      result(FlutterMethodNotImplemented)
      return
    }
    DispatchQueue.global(qos: .userInitiated).async {
      do {
        let lines = try Self.recognize(path: path)
        DispatchQueue.main.async { result(lines) }
      } catch {
        DispatchQueue.main.async {
          result(FlutterError(code: "ocr_failed", message: error.localizedDescription, details: nil))
        }
      }
    }
  }

  // MARK: QR-Code

  /// Inhalt des ersten QR-Codes im Bild (Kopplungscode für den Familien-Sync) oder `nil`.
  static func decodeQr(path: String) -> String? {
    guard let image = UIImage(contentsOfFile: path)?.cgImage else { return nil }
    let request = VNDetectBarcodesRequest()
    request.symbologies = [.qr]
    try? VNImageRequestHandler(cgImage: image, options: [:]).perform([request])
    return request.results?.compactMap { $0.payloadStringValue }.first
  }

  // MARK: Dokumentenkamera

  private func scanDocument(result: @escaping FlutterResult) {
    guard VNDocumentCameraViewController.isSupported else {
      result(FlutterError(code: "unsupported", message: "Dokumentenkamera nicht verfügbar", details: nil))
      return
    }
    guard pendingScan == nil, let presenter = Self.topViewController() else {
      result(FlutterError(code: "busy", message: "Scanner bereits geöffnet", details: nil))
      return
    }
    pendingScan = result
    let scanner = VNDocumentCameraViewController()
    scanner.delegate = self
    presenter.present(scanner, animated: true)
  }

  func documentCameraViewController(_ controller: VNDocumentCameraViewController, didFinishWith scan: VNDocumentCameraScan) {
    var paths: [String] = []
    for i in 0..<scan.pageCount {
      let url = FileManager.default.temporaryDirectory.appendingPathComponent("scan-\(UUID().uuidString).jpg")
      if let data = scan.imageOfPage(at: i).jpegData(compressionQuality: 0.85), (try? data.write(to: url, options: .completeFileProtection)) != nil {
        paths.append(url.path)
      }
    }
    controller.dismiss(animated: true)
    finishScan(paths)
  }

  func documentCameraViewControllerDidCancel(_ controller: VNDocumentCameraViewController) {
    controller.dismiss(animated: true)
    finishScan([])
  }

  func documentCameraViewController(_ controller: VNDocumentCameraViewController, didFailWithError error: Error) {
    controller.dismiss(animated: true)
    pendingScan?(FlutterError(code: "scan_failed", message: error.localizedDescription, details: nil))
    pendingScan = nil
  }

  private func finishScan(_ paths: [String]) {
    pendingScan?(paths)
    pendingScan = nil
  }

  private static func topViewController() -> UIViewController? {
    let window = UIApplication.shared.connectedScenes
      .compactMap { $0 as? UIWindowScene }
      .flatMap { $0.windows }
      .first { $0.isKeyWindow }
    var top = window?.rootViewController
    while let presented = top?.presentedViewController { top = presented }
    return top
  }

  // MARK: Texterkennung

  private static func recognize(path: String) throws -> [[String: Any]] {
    guard let image = UIImage(contentsOfFile: path), let cgImage = normalized(image).cgImage else {
      throw NSError(domain: "OcrPlugin", code: 1, userInfo: [NSLocalizedDescriptionKey: "Bild nicht lesbar"])
    }
    let request = VNRecognizeTextRequest()
    request.recognitionLevel = .accurate
    request.recognitionLanguages = ["de-DE"]
    request.usesLanguageCorrection = true
    try VNImageRequestHandler(cgImage: cgImage, options: [:]).perform([request])
    let width = CGFloat(cgImage.width)
    let height = CGFloat(cgImage.height)
    return (request.results ?? []).compactMap { observation in
      guard let text = observation.topCandidates(1).first?.string else { return nil }
      // Vision liefert normierte Koordinaten mit Ursprung unten links.
      let box = observation.boundingBox
      return [
        "text": text,
        "left": Double(box.minX * width),
        "top": Double((1 - box.maxY) * height),
        "right": Double(box.maxX * width),
        "bottom": Double((1 - box.minY) * height),
      ]
    }
  }

  /// Dreht das Bild in die Normalausrichtung, damit Koordinaten stimmen.
  private static func normalized(_ image: UIImage) -> UIImage {
    if image.imageOrientation == .up { return image }
    let format = UIGraphicsImageRendererFormat()
    format.scale = image.scale
    return UIGraphicsImageRenderer(size: image.size, format: format).image { _ in
      image.draw(in: CGRect(origin: .zero, size: image.size))
    }
  }
}
