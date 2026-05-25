import AppKit

let output = URL(fileURLWithPath: FileManager.default.currentDirectoryPath)
    .appendingPathComponent("lab1/Assets.xcassets/AppIcon.appiconset")
try FileManager.default.createDirectory(at: output, withIntermediateDirectories: true)

struct Variant {
    let filename: String
    let background: NSColor
    let accent: NSColor
}

let variants = [
    Variant(filename: "AppIcon-Light.png", background: NSColor(calibratedRed: 0.08, green: 0.45, blue: 0.86, alpha: 1), accent: NSColor(calibratedRed: 0.18, green: 0.80, blue: 0.44, alpha: 1)),
    Variant(filename: "AppIcon-Dark.png", background: NSColor(calibratedRed: 0.07, green: 0.10, blue: 0.16, alpha: 1), accent: NSColor(calibratedRed: 0.35, green: 0.65, blue: 1.00, alpha: 1)),
    Variant(filename: "AppIcon-Tinted.png", background: NSColor.systemBlue, accent: NSColor.white)
]

func roundedRect(_ rect: NSRect, radius: CGFloat, color: NSColor) {
    color.setFill()
    NSBezierPath(roundedRect: rect, xRadius: radius, yRadius: radius).fill()
}

for variant in variants {
    let size = NSSize(width: 1024, height: 1024)
    guard let bitmap = NSBitmapImageRep(
        bitmapDataPlanes: nil,
        pixelsWide: Int(size.width),
        pixelsHigh: Int(size.height),
        bitsPerSample: 8,
        samplesPerPixel: 4,
        hasAlpha: true,
        isPlanar: false,
        colorSpaceName: .deviceRGB,
        bytesPerRow: 0,
        bitsPerPixel: 0
    ) else {
        throw CocoaError(.fileWriteUnknown)
    }

    NSGraphicsContext.saveGraphicsState()
    NSGraphicsContext.current = NSGraphicsContext(bitmapImageRep: bitmap)

    variant.background.setFill()
    NSRect(origin: .zero, size: size).fill()

    let shadow = variant.background.blended(withFraction: 0.18, of: .black) ?? variant.background
    shadow.setFill()
    let panel = NSBezierPath()
    panel.move(to: NSPoint(x: 0, y: 0))
    panel.line(to: NSPoint(x: 1024, y: 0))
    panel.line(to: NSPoint(x: 1024, y: 520))
    panel.line(to: NSPoint(x: 0, y: 250))
    panel.close()
    panel.fill()

    roundedRect(NSRect(x: 258, y: 204, width: 478, height: 620), radius: 58, color: NSColor(calibratedWhite: 0.96, alpha: 1))
    roundedRect(NSRect(x: 320, y: 265, width: 356, height: 500), radius: 38, color: variant.accent)

    NSColor.white.setStroke()
    let spine = NSBezierPath()
    spine.lineWidth = 34
    spine.lineCapStyle = .round
    spine.move(to: NSPoint(x: 398, y: 342))
    spine.line(to: NSPoint(x: 398, y: 682))
    spine.line(to: NSPoint(x: 602, y: 682))
    spine.stroke()

    for y in [382, 462, 542] {
        roundedRect(NSRect(x: 430, y: y, width: y == 542 ? 130 : 180, height: 42), radius: 21, color: .white)
    }

    NSColor(calibratedRed: 1.0, green: 0.77, blue: 0.0, alpha: 1).setFill()
    NSBezierPath(ovalIn: NSRect(x: 670, y: 700, width: 170, height: 170)).fill()

    let attrs: [NSAttributedString.Key: Any] = [
        .font: NSFont.boldSystemFont(ofSize: 142),
        .foregroundColor: NSColor.white
    ]
    NSString(string: "+").draw(at: NSPoint(x: 710, y: 705), withAttributes: attrs)

    NSGraphicsContext.restoreGraphicsState()

    guard let png = bitmap.representation(using: .png, properties: [:]) else {
        throw CocoaError(.fileWriteUnknown)
    }

    try png.write(to: output.appendingPathComponent(variant.filename))
}
