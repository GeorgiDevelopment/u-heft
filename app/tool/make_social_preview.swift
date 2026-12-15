// Erzeugt das Vorschaubild für Links auf das Projekt (GitHub „Social preview“, og:image der Projektseite),
// 1280×640, aus den fertigen Android-Store-Screenshots (Demo-Daten).
//
//   swift tool/make_social_preview.swift <ziel.png>
//
// Vorher ggf. tool/store_screenshots.sh android, damit die Screenshots aktuell sind.
import AppKit
import ImageIO
import UniformTypeIdentifiers

guard CommandLine.arguments.count == 2 else {
  print("Aufruf: swift tool/make_social_preview.swift <ziel.png>")
  exit(1)
}
let outPath = CommandLine.arguments[1]
let shots = "fastlane/metadata/android/de-DE/images/phoneScreenshots"

let yellowTop = NSColor(srgbRed: 0.965, green: 0.800, blue: 0.250, alpha: 1)
let yellowBottom = NSColor(srgbRed: 0.929, green: 0.698, blue: 0.122, alpha: 1)
let navy = NSColor(srgbRed: 0.122, green: 0.227, blue: 0.373, alpha: 1)

// Lage des Handyrahmens in den 1080×1920-Store-Screenshots (siehe make_store_graphics.swift), Ursprung unten links.
let phoneRect = CGRect(x: 198, y: 40, width: 684, height: 1520)

func phone(_ n: Int) -> CGImage {
  let src = CGImageSourceCreateWithURL(URL(fileURLWithPath: "\(shots)/\(n)_de-DE.png") as CFURL, nil)!
  let image = CGImageSourceCreateImageAtIndex(src, 0, nil)!
  // CGImage.cropping zählt von oben.
  let top = CGFloat(image.height) - phoneRect.maxY
  return image.cropping(to: CGRect(x: phoneRect.minX, y: top, width: phoneRect.width, height: phoneRect.height))!
}

func text(_ s: String, size: CGFloat, weight: NSFont.Weight, color: NSColor, in rect: NSRect) {
  let p = NSMutableParagraphStyle()
  p.lineBreakMode = .byWordWrapping
  NSAttributedString(string: s, attributes: [
    .font: NSFont.systemFont(ofSize: size, weight: weight), .foregroundColor: color, .paragraphStyle: p,
  ]).draw(with: rect, options: [.usesLineFragmentOrigin])
}

let w = 1280, h = 640
let ctx = CGContext(data: nil, width: w, height: h, bitsPerComponent: 8, bytesPerRow: 0,
                    space: CGColorSpace(name: CGColorSpace.sRGB)!, bitmapInfo: CGImageAlphaInfo.noneSkipLast.rawValue)!
NSGraphicsContext.saveGraphicsState()
NSGraphicsContext.current = NSGraphicsContext(cgContext: ctx, flipped: false)
NSGradient(starting: yellowTop, ending: yellowBottom)!.draw(in: NSRect(x: 0, y: 0, width: w, height: h), angle: -90)

// Links: Logo und Text.
NSImage(contentsOfFile: "assets/brand/icon_foreground.png")!.draw(in: NSRect(x: 40, y: 400, width: 200, height: 200))
text("U-Heft", size: 104, weight: .heavy, color: navy, in: NSRect(x: 72, y: 270, width: 600, height: 130))
text("Das gelbe Heft deines Kindes – als App", size: 38, weight: .semibold, color: navy,
     in: NSRect(x: 76, y: 150, width: 520, height: 110))
text("Kostenlos · quelloffen · ohne Cloud", size: 26, weight: .medium, color: navy.withAlphaComponent(0.75),
     in: NSRect(x: 76, y: 80, width: 560, height: 40))

// Rechts: zwei Handys, unten angeschnitten.
for (n, x, y) in [(5, 930.0, -230.0), (1, 615.0, -160.0)] {
  let width = 300.0, height = width * phoneRect.height / phoneRect.width
  let frame = CGRect(x: x, y: y, width: width, height: height)
  let path = CGPath(roundedRect: frame, cornerWidth: width * 0.08, cornerHeight: width * 0.08, transform: nil)
  ctx.saveGState()
  ctx.setShadow(offset: CGSize(width: 0, height: -10), blur: 36, color: NSColor.black.withAlphaComponent(0.28).cgColor)
  ctx.addPath(path)
  ctx.setFillColor(NSColor.white.cgColor)
  ctx.fillPath()
  ctx.restoreGState()
  ctx.saveGState()
  ctx.addPath(path)
  ctx.clip()
  ctx.interpolationQuality = .high
  ctx.draw(phone(n), in: frame)
  ctx.restoreGState()
}
NSGraphicsContext.restoreGraphicsState()

let dest = CGImageDestinationCreateWithURL(URL(fileURLWithPath: outPath) as CFURL, UTType.png.identifier as CFString, 1, nil)!
CGImageDestinationAddImage(dest, ctx.makeImage()!, nil)
CGImageDestinationFinalize(dest)
print("✓ \(outPath) \(w)×\(h)")
