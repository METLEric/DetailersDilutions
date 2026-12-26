// Draws the app icon, two overlapping D's. Run from the project folder: swift tools/make-icon.swift
import AppKit

let space = CGColorSpace(name: CGColorSpace.sRGB)!
func rgb(_ hex: Int) -> CGColor {
    CGColor(colorSpace: space, components: [
        Double(hex >> 16 & 255) / 255, Double(hex >> 8 & 255) / 255, Double(hex & 255) / 255, 1,
    ])!
}

struct Style { let name: String; let background, first, second: [CGColor] }
let styles = [
    Style(name: "light", background: [rgb(0x1E7BF0), rgb(0x0A2E8C)], first: [rgb(0xFFFFFF), rgb(0xDCEBFF)],
          second: [rgb(0x6FF5E3), rgb(0x14C4C9)]),
    Style(name: "dark", background: [rgb(0x1B2A41), rgb(0x0A101C)], first: [rgb(0xFFFFFF), rgb(0xC9DDF5)],
          second: [rgb(0x5CE8D8), rgb(0x10AEB8)]),
    // iOS colors this one itself, so it is grayscale.
    Style(name: "tinted", background: [rgb(0x1C1C1C), rgb(0x000000)], first: [rgb(0xFFFFFF), rgb(0xEDEDED)],
          second: [rgb(0xA8A8A8), rgb(0x8A8A8A)]),
]

let weight = 104.0, gap = 24.0, radius = 236.0, straight = 50.0

/// The center line of a D whose bottom left corner is at (x, y).
func letterD(x: Double, y: Double) -> CGPath {
    let path = CGMutablePath()
    path.move(to: CGPoint(x: x, y: y))
    path.addLine(to: CGPoint(x: x + straight, y: y))
    path.addArc(center: CGPoint(x: x + straight, y: y + radius), radius: radius,
                startAngle: -.pi / 2, endAngle: .pi / 2, clockwise: false)
    path.addLine(to: CGPoint(x: x, y: y + 2 * radius))
    path.closeSubpath()
    return path
}
let first = letterD(x: 221, y: 276), second = letterD(x: 517, y: 276)

for style in styles {
    let c = CGContext(data: nil, width: 1024, height: 1024, bitsPerComponent: 8, bytesPerRow: 0, space: space,
                      bitmapInfo: CGImageAlphaInfo.noneSkipLast.rawValue)!
    c.setLineJoin(.round)

    func gradient(_ colors: [CGColor], from top: Double, to bottom: Double) {
        c.drawLinearGradient(CGGradient(colorsSpace: space, colors: colors as CFArray, locations: nil)!,
                             start: CGPoint(x: 512, y: top), end: CGPoint(x: 512, y: bottom),
                             options: [.drawsBeforeStartLocation, .drawsAfterEndLocation])
    }
    /// Draws a D over whatever is there, leaving a gap around it.
    func draw(_ letter: CGPath, _ colors: [CGColor]) {
        c.saveGState()
        c.setBlendMode(.clear)
        c.setLineWidth(weight + 2 * gap)
        c.addPath(letter); c.strokePath()
        c.restoreGState()
        c.saveGState()
        c.setLineWidth(weight)
        c.addPath(letter); c.replacePathWithStrokedPath(); c.clip()
        gradient(colors, from: 800, to: 224)
        c.restoreGState()
    }

    gradient(style.background, from: 1024, to: 0)
    // Lean forward a little, around the middle.
    c.concatenate(CGAffineTransform(a: 1, b: 0, c: 0.14, d: 1, tx: -0.14 * 512, ty: 0))
    c.beginTransparencyLayer(auxiliaryInfo: nil)
    draw(second, style.second)
    draw(first, style.first)
    c.endTransparencyLayer()

    let png = NSBitmapImageRep(cgImage: c.makeImage()!).representation(using: .png, properties: [:])!
    try png.write(to: URL(fileURLWithPath: "\(CommandLine.arguments.dropFirst().first ?? "DetailersDilutions")/Assets.xcassets/AppIcon.appiconset/icon-\(style.name).png"))
}
