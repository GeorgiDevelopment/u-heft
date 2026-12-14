// Zeichnet das App-Icon von U-Heft als PNG-Dateien.
// Aufruf: swift tool/make_icon.swift assets/brand
import AppKit

let outDir = CommandLine.arguments.count > 1 ? CommandLine.arguments[1] : "."
let yellowTop = NSColor(srgbRed: 0.965, green: 0.800, blue: 0.250, alpha: 1)    // #F6CC40
let yellowBottom = NSColor(srgbRed: 0.929, green: 0.698, blue: 0.122, alpha: 1) // #EDB21F
let navy = NSColor(srgbRed: 0.122, green: 0.227, blue: 0.373, alpha: 1)         // #1F3A5F
let coral = NSColor(srgbRed: 0.910, green: 0.376, blue: 0.298, alpha: 1)        // #E8604C

enum Layer { case full, background, foreground }

/// `inset`: Anteil, um den das Motiv verkleinert wird (Android-Safe-Zone).
func render(size: CGFloat, layer: Layer, motifScale: CGFloat) -> NSBitmapImageRep {
  let rep = NSBitmapImageRep(bitmapDataPlanes: nil, pixelsWide: Int(size), pixelsHigh: Int(size), bitsPerSample: 8,
                             samplesPerPixel: 4, hasAlpha: true, isPlanar: false, colorSpaceName: .deviceRGB,
                             bytesPerRow: 0, bitsPerPixel: 0)!
  NSGraphicsContext.saveGraphicsState()
  NSGraphicsContext.current = NSGraphicsContext(bitmapImageRep: rep)
  let ctx = NSGraphicsContext.current!.cgContext
  ctx.setShouldAntialias(true)

  if layer != .foreground {
    let gradient = NSGradient(starting: yellowTop, ending: yellowBottom)!
    gradient.draw(in: NSRect(x: 0, y: 0, width: size, height: size), angle: -90)
  }

  if layer != .background {
    let s = size * motifScale
    let cx = size / 2, cy = size / 2
    // „U“ als dicker Strich mit runden Enden.
    let stroke = s * 0.15
    let w = s * 0.50, top = cy + s * 0.27, bowlY = cy - s * 0.06
    let r = w / 2
    let u = NSBezierPath()
    u.move(to: NSPoint(x: cx - r, y: top))
    u.line(to: NSPoint(x: cx - r, y: bowlY))
    u.appendArc(withCenter: NSPoint(x: cx, y: bowlY), radius: r, startAngle: 180, endAngle: 360, clockwise: false)
    u.line(to: NSPoint(x: cx + r, y: top))
    u.lineWidth = stroke
    u.lineCapStyle = .round
    u.lineJoinStyle = .round
    // leichter Schatten für Tiefe
    ctx.saveGState()
    ctx.setShadow(offset: CGSize(width: 0, height: -s * 0.012), blur: s * 0.03,
                  color: NSColor.black.withAlphaComponent(0.18).cgColor)
    navy.setStroke()
    u.stroke()
    ctx.restoreGState()

    // Herz im Bogen des U.
    let h = s * 0.17
    let hx = cx, hy = bowlY + s * 0.02
    let heart = NSBezierPath()
    heart.move(to: NSPoint(x: hx, y: hy - h * 0.55))
    heart.curve(to: NSPoint(x: hx - h * 0.62, y: hy + h * 0.18),
                controlPoint1: NSPoint(x: hx - h * 0.25, y: hy - h * 0.25),
                controlPoint2: NSPoint(x: hx - h * 0.62, y: hy - h * 0.12))
    heart.curve(to: NSPoint(x: hx, y: hy + h * 0.30),
                controlPoint1: NSPoint(x: hx - h * 0.62, y: hy + h * 0.55),
                controlPoint2: NSPoint(x: hx - h * 0.12, y: hy + h * 0.62))
    heart.curve(to: NSPoint(x: hx + h * 0.62, y: hy + h * 0.18),
                controlPoint1: NSPoint(x: hx + h * 0.12, y: hy + h * 0.62),
                controlPoint2: NSPoint(x: hx + h * 0.62, y: hy + h * 0.55))
    heart.curve(to: NSPoint(x: hx, y: hy - h * 0.55),
                controlPoint1: NSPoint(x: hx + h * 0.62, y: hy - h * 0.12),
                controlPoint2: NSPoint(x: hx + h * 0.25, y: hy - h * 0.25))
    heart.close()
    coral.setFill()
    heart.fill()
  }
  NSGraphicsContext.restoreGraphicsState()
  return rep
}

func save(_ rep: NSBitmapImageRep, _ name: String) {
  let url = URL(fileURLWithPath: outDir).appendingPathComponent(name)
  try! rep.representation(using: .png, properties: [:])!.write(to: url)
  print("✓ \(name)")
}

// iOS/Store: volles Icon ohne Transparenz.
save(render(size: 1024, layer: .full, motifScale: 0.84), "icon.png")
// Play Store: 512 × 512.
save(render(size: 512, layer: .full, motifScale: 0.84), "icon_play_512.png")
// Android Adaptive Icon: flutter_launcher_icons setzt selbst 16 % Rand (Safe Zone).
save(render(size: 1024, layer: .foreground, motifScale: 1.0), "icon_foreground.png")
// Startbildschirm (Android 12 schneidet das Bild kreisförmig zu).
save(render(size: 1152, layer: .foreground, motifScale: 0.62), "splash.png")
save(render(size: 1024, layer: .background, motifScale: 1.0), "icon_background.png")
