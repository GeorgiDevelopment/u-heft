// Erzeugt Store-Grafiken: gerahmte Screenshots mit Überschrift (ohne Alphakanal)
// und optional die Feature-Grafik für Google Play.
//
//   swift tool/make_store_graphics.swift <bildunterschriften.json> <screenshot-ordner> <ziel-ordner> \
//         <breite> <höhe> <dateiname-muster> [--feature-graphic <pfad>]
//
// Muster: z. B. "{n}_de-DE.png" oder "{n}_iphone69.png" ({n} = laufende Nummer ab 1).
import AppKit
import ImageIO
import UniformTypeIdentifiers

let args = CommandLine.arguments
guard args.count >= 7 else {
  print("Aufruf: swift tool/make_store_graphics.swift <json> <shots> <out> <breite> <höhe> <muster> [--feature-graphic <pfad>]")
  exit(1)
}
let captionsPath = args[1], shotsDir = args[2], outDir = args[3]
let width = Int(args[4])!, height = Int(args[5])!, pattern = args[6]
let featurePath = args.firstIndex(of: "--feature-graphic").map { args[$0 + 1] }

let yellowTop = NSColor(srgbRed: 0.965, green: 0.800, blue: 0.250, alpha: 1)
let yellowBottom = NSColor(srgbRed: 0.929, green: 0.698, blue: 0.122, alpha: 1)
let navy = NSColor(srgbRed: 0.122, green: 0.227, blue: 0.373, alpha: 1)

struct Caption: Decodable { let shot: String; let title: String; let subtitle: String }
let captions = try! JSONDecoder().decode([Caption].self, from: Data(contentsOf: URL(fileURLWithPath: captionsPath)))

/// Zeichnet auf gelbem Verlauf und speichert als PNG ohne Alphakanal (Store-Vorgabe).
func render(_ w: Int, _ h: Int, to path: String, draw: (CGFloat, CGFloat) -> Void) {
  let ctx = CGContext(data: nil, width: w, height: h, bitsPerComponent: 8, bytesPerRow: 0,
                      space: CGColorSpace(name: CGColorSpace.sRGB)!,
                      bitmapInfo: CGImageAlphaInfo.noneSkipLast.rawValue)!
  NSGraphicsContext.saveGraphicsState()
  NSGraphicsContext.current = NSGraphicsContext(cgContext: ctx, flipped: false)
  NSGradient(starting: yellowTop, ending: yellowBottom)!.draw(in: NSRect(x: 0, y: 0, width: w, height: h), angle: -90)
  draw(CGFloat(w), CGFloat(h))
  NSGraphicsContext.restoreGraphicsState()
  let url = URL(fileURLWithPath: path)
  let dest = CGImageDestinationCreateWithURL(url as CFURL, UTType.png.identifier as CFString, 1, nil)!
  CGImageDestinationAddImage(dest, ctx.makeImage()!, nil)
  CGImageDestinationFinalize(dest)
  print("✓ \(url.lastPathComponent) \(w)×\(h)")
}

func text(_ s: String, size: CGFloat, weight: NSFont.Weight, color: NSColor, in rect: NSRect, align: NSTextAlignment) {
  let p = NSMutableParagraphStyle()
  p.alignment = align
  p.lineBreakMode = .byWordWrapping
  NSAttributedString(string: s, attributes: [
    .font: NSFont.systemFont(ofSize: size, weight: weight), .foregroundColor: color, .paragraphStyle: p,
  ]).draw(with: rect, options: [.usesLineFragmentOrigin])
}

try? FileManager.default.createDirectory(atPath: outDir, withIntermediateDirectories: true)

if let featurePath {
  let motif = NSImage(contentsOfFile: "assets/brand/icon_foreground.png")!
  render(1024, 500, to: featurePath) { _, _ in
    motif.draw(in: NSRect(x: 40, y: 40, width: 420, height: 420))
    text("U-Heft", size: 96, weight: .heavy, color: navy, in: NSRect(x: 450, y: 250, width: 540, height: 120), align: .left)
    text("Das gelbe Heft – übersichtlich und verschlüsselt auf deinem Handy.", size: 34, weight: .semibold, color: navy,
         in: NSRect(x: 455, y: 120, width: 520, height: 130), align: .left)
    text("Kostenlos · ohne Werbung · ohne Cloud", size: 22, weight: .medium, color: navy.withAlphaComponent(0.75),
         in: NSRect(x: 455, y: 60, width: 520, height: 40), align: .left)
  }
}

// Maße für 1080 px Breite, für andere Größen skaliert.
let s = CGFloat(width) / 1080
for (i, caption) in captions.enumerated() {
  guard let shot = NSImage(contentsOfFile: "\(shotsDir)/\(caption.shot).png") else {
    print("✗ fehlt: \(caption.shot).png")
    exit(1)
  }
  let name = pattern.replacingOccurrences(of: "{n}", with: "\(i + 1)")
  render(width, height, to: "\(outDir)/\(name)") { w, h in
    text(caption.title, size: 64 * s, weight: .heavy, color: navy,
         in: NSRect(x: 60 * s, y: h - 250 * s, width: w - 120 * s, height: 170 * s), align: .center)
    text(caption.subtitle, size: 36 * s, weight: .medium, color: navy.withAlphaComponent(0.8),
         in: NSRect(x: 60 * s, y: h - 330 * s, width: w - 120 * s, height: 60 * s), align: .center)
    let sh = h - 400 * s
    let sw = min(sh * shot.size.width / shot.size.height, w - 80 * s)
    let fh = sw * shot.size.height / shot.size.width
    let frame = NSRect(x: (w - sw) / 2, y: 40 * s, width: sw, height: fh)
    let radius = sw * 0.08
    let ctx = NSGraphicsContext.current!.cgContext
    ctx.saveGState()
    ctx.setShadow(offset: CGSize(width: 0, height: -12 * s), blur: 40 * s, color: NSColor.black.withAlphaComponent(0.25).cgColor)
    NSColor.white.setFill()
    NSBezierPath(roundedRect: frame, xRadius: radius, yRadius: radius).fill()
    ctx.restoreGState()
    NSBezierPath(roundedRect: frame, xRadius: radius, yRadius: radius).addClip()
    shot.draw(in: frame)
  }
}
