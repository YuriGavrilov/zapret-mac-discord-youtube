import AppKit
import Foundation
import Darwin

guard CommandLine.arguments.count == 2 else {
    fputs("Usage: generate-app-icon <output.png>\n", stderr)
    exit(EXIT_FAILURE)
}

let side = 1024
let bitmap = NSBitmapImageRep(
    bitmapDataPlanes: nil,
    pixelsWide: side,
    pixelsHigh: side,
    bitsPerSample: 8,
    samplesPerPixel: 4,
    hasAlpha: true,
    isPlanar: false,
    colorSpaceName: .deviceRGB,
    bytesPerRow: 0,
    bitsPerPixel: 0
)!
let context = NSGraphicsContext(bitmapImageRep: bitmap)!
NSGraphicsContext.saveGraphicsState()
NSGraphicsContext.current = context
context.imageInterpolation = .high

let canvas = NSRect(x: 0, y: 0, width: side, height: side)
NSColor(calibratedRed: 0.035, green: 0.09, blue: 0.17, alpha: 1).setFill()
canvas.fill()

let background = NSBezierPath(roundedRect: NSRect(x: 20, y: 20, width: 984, height: 984), xRadius: 220, yRadius: 220)
let backgroundGradient = NSGradient(colors: [
    NSColor(calibratedRed: 0.04, green: 0.25, blue: 0.39, alpha: 1),
    NSColor(calibratedRed: 0.035, green: 0.10, blue: 0.21, alpha: 1),
    NSColor(calibratedRed: 0.08, green: 0.08, blue: 0.22, alpha: 1)
])!
backgroundGradient.draw(in: background, angle: -35)
NSColor(calibratedRed: 0.45, green: 0.83, blue: 0.94, alpha: 0.28).setStroke()
background.lineWidth = 3
background.stroke()

let shield = NSBezierPath()
shield.move(to: NSPoint(x: 512, y: 810))
shield.curve(to: NSPoint(x: 744, y: 694), controlPoint1: NSPoint(x: 606, y: 770), controlPoint2: NSPoint(x: 684, y: 742))
shield.line(to: NSPoint(x: 708, y: 454))
shield.curve(to: NSPoint(x: 512, y: 268), controlPoint1: NSPoint(x: 706, y: 365), controlPoint2: NSPoint(x: 625, y: 300))
shield.curve(to: NSPoint(x: 316, y: 454), controlPoint1: NSPoint(x: 399, y: 300), controlPoint2: NSPoint(x: 318, y: 365))
shield.line(to: NSPoint(x: 280, y: 694))
shield.curve(to: NSPoint(x: 512, y: 810), controlPoint1: NSPoint(x: 340, y: 742), controlPoint2: NSPoint(x: 418, y: 770))
shield.close()

let shadow = NSShadow()
shadow.shadowColor = NSColor(calibratedRed: 0, green: 0, blue: 0, alpha: 0.38)
shadow.shadowBlurRadius = 28
shadow.shadowOffset = NSSize(width: 0, height: -12)
NSGraphicsContext.saveGraphicsState()
shadow.set()
NSGradient(colors: [
    NSColor(calibratedRed: 0.98, green: 1.0, blue: 1.0, alpha: 1),
    NSColor(calibratedRed: 0.66, green: 0.84, blue: 0.91, alpha: 1)
])!.draw(in: shield, angle: 90)
NSGraphicsContext.restoreGraphicsState()

let mark = NSBezierPath()
mark.move(to: NSPoint(x: 382, y: 630))
mark.line(to: NSPoint(x: 642, y: 630))
mark.line(to: NSPoint(x: 382, y: 402))
mark.line(to: NSPoint(x: 642, y: 402))
mark.lineWidth = 58
mark.lineCapStyle = .round
mark.lineJoinStyle = .round
NSColor(calibratedRed: 0.02, green: 0.40, blue: 0.62, alpha: 1).setStroke()
mark.stroke()

let node = NSBezierPath(ovalIn: NSRect(x: 615, y: 603, width: 54, height: 54))
NSColor(calibratedRed: 0.04, green: 0.70, blue: 0.82, alpha: 1).setFill()
node.fill()

NSGraphicsContext.restoreGraphicsState()
guard let png = bitmap.representation(using: .png, properties: [:]) else {
    fputs("Could not encode app icon PNG\n", stderr)
    exit(EXIT_FAILURE)
}
do {
    try png.write(to: URL(fileURLWithPath: CommandLine.arguments[1]), options: .atomic)
} catch {
    fputs("Could not write app icon: \(error)\n", stderr)
    exit(EXIT_FAILURE)
}
