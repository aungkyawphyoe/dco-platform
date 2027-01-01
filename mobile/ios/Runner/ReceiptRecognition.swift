import UIKit
import Vision

enum ReceiptRecognition {
  static func pdfPage(path: String, index: Int) -> (Int, Data)? {
    guard let pdf = CGPDFDocument(URL(fileURLWithPath: path) as CFURL),
          pdf.isUnlocked, let page = pdf.page(at: index + 1) else { return nil }
    let box = page.getBoxRect(.cropBox)
    guard box.width > 0, box.height > 0 else { return nil }
    let scale = 2200 / max(box.width, box.height)
    let rotated = page.rotationAngle % 180 != 0
    let size = CGSize(width: (rotated ? box.height : box.width) * scale,
                      height: (rotated ? box.width : box.height) * scale)
    let format = UIGraphicsImageRendererFormat()
    format.scale = 1
    format.opaque = true
    let bounds = CGRect(origin: .zero, size: size)
    let image = UIGraphicsImageRenderer(size: size, format: format).image { renderer in
      let cg = renderer.cgContext
      cg.setFillColor(UIColor.white.cgColor)
      cg.fill(bounds)
      cg.translateBy(x: 0, y: size.height)
      cg.scaleBy(x: 1, y: -1)
      cg.concatenate(page.getDrawingTransform(.cropBox, rect: bounds, rotate: 0, preserveAspectRatio: true))
      cg.drawPDFPage(page)
    }
    guard let bytes = image.jpegData(compressionQuality: 0.92) else { return nil }
    return (pdf.numberOfPages, bytes)
  }

  static func lines(at url: URL) throws -> [[Any]] {
    let request = VNRecognizeTextRequest()
    request.recognitionLanguages = ["en-US"]
    request.recognitionLevel = .accurate
    request.usesLanguageCorrection = false
    try VNImageRequestHandler(url: url, options: [:]).perform([request])
    return (request.results ?? []).compactMap { observation in
      guard let text = observation.topCandidates(1).first?.string else { return nil }
      let box = observation.boundingBox
      return [text, box.minX, 1 - box.maxY, box.height]
    }
  }
}
