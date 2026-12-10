// Draws the Lidless app icon and logo.
// Usage: swift scripts/make-icon.swift <output-dir>   ->  <out>/logo-1024.png
//
// Idea: a closed MacBook sits in front of a big, bright monitor that's still
// on, with a battery badge: it works even when you're not charging.

import AppKit

let out = CommandLine.arguments.count > 1 ? CommandLine.arguments[1] : "."
let S: CGFloat = 1024

func color(_ hex: UInt32, _ a: CGFloat = 1) -> NSColor {
    NSColor(srgbRed: CGFloat((hex >> 16) & 0xFF) / 255, green: CGFloat((hex >> 8) & 0xFF) / 255,
            blue: CGFloat(hex & 0xFF) / 255, alpha: a)
}
func rr(_ r: NSRect, _ radius: CGFloat) -> NSBezierPath { NSBezierPath(roundedRect: r, xRadius: radius, yRadius: radius) }

let img = NSImage(size: NSSize(width: S, height: S), flipped: true) { _ in
    let ctx = NSGraphicsContext.current!.cgContext

    // --- Background squircle (Apple icon grid: 824pt body, 100pt margin)
    let body = NSRect(x: 100, y: 100, width: 824, height: 824)
    let bg = rr(body, 185)
    ctx.saveGState()
    ctx.setShadow(offset: CGSize(width: 0, height: 12), blur: 28, color: NSColor.black.withAlphaComponent(0.35).cgColor)
    color(0x042F2E).setFill(); bg.fill()
    ctx.restoreGState()
    ctx.saveGState(); bg.addClip()
    NSGradient(colors: [color(0x115E59), color(0x0B3B3A), color(0x04201F)])!.draw(in: body, angle: 90)
    NSGradient(colors: [color(0x5EEAD4, 0.40), color(0x5EEAD4, 0)])!
        .draw(fromCenter: NSPoint(x: 512, y: 400), radius: 0, toCenter: NSPoint(x: 512, y: 400), radius: 430, options: [])
    ctx.restoreGState()

    // --- Big monitor, still on
    let mon = NSRect(x: 232, y: 220, width: 560, height: 360)
    color(0xE5E7EB).setFill(); rr(mon, 36).fill()
    let screen = mon.insetBy(dx: 22, dy: 22)
    ctx.saveGState(); rr(screen, 18).addClip()
    NSGradient(colors: [color(0x5EEAD4), color(0x0EA5E9)])!.draw(in: screen, angle: -60)
    // two windows = you're working
    for (i, r) in [NSRect(x: screen.minX + 50, y: screen.minY + 45, width: 250, height: 170),
                   NSRect(x: screen.minX + 250, y: screen.minY + 110, width: 230, height: 160)].enumerated() {
        color(0xFFFFFF, i == 0 ? 0.75 : 0.95).setFill(); rr(r, 14).fill()
        color(0xCCFBF1).setFill(); rr(NSRect(x: r.minX, y: r.minY, width: r.width, height: 32), 14).fill()
        NSRect(x: r.minX, y: r.minY + 18, width: r.width, height: 14).fill()
        for (j, c) in [0xF87171, 0xFBBF24, 0x34D399].enumerated() {
            color(UInt32(c)).setFill()
            NSBezierPath(ovalIn: NSRect(x: r.minX + 15 + CGFloat(j) * 21, y: r.minY + 10, width: 12, height: 12)).fill()
        }
        color(0x99F6E4).setFill()
        rr(NSRect(x: r.minX + 18, y: r.minY + 56, width: r.width * 0.6, height: 13), 6.5).fill()
        rr(NSRect(x: r.minX + 18, y: r.minY + 84, width: r.width * 0.42, height: 13), 6.5).fill()
    }
    ctx.restoreGState()
    // stand
    color(0xD1D5DB).setFill()
    NSRect(x: mon.midX - 32, y: mon.maxY, width: 64, height: 70).fill()
    rr(NSRect(x: mon.midX - 120, y: mon.maxY + 64, width: 240, height: 22), 11).fill()

    // --- Closed MacBook in front (seen from the front: a thin slab)
    let slab = NSRect(x: 190, y: 700, width: 420, height: 44)
    ctx.saveGState()
    ctx.setShadow(offset: CGSize(width: 0, height: 10), blur: 20, color: NSColor.black.withAlphaComponent(0.45).cgColor)
    NSGradient(colors: [color(0xF3F4F6), color(0x9CA3AF)])!.draw(in: rr(slab, 14), angle: -90)
    ctx.restoreGState()
    color(0x6B7280).setFill()                       // seam between lid and base
    NSRect(x: slab.minX + 10, y: slab.midY - 1.5, width: slab.width - 20, height: 3).fill()
    color(0x4B5563).setFill()                       // the little lid notch
    rr(NSRect(x: slab.midX - 40, y: slab.maxY - 9, width: 80, height: 7), 3.5).fill()

    // --- Battery badge (works without the charger)
    let bat = NSRect(x: 652, y: 676, width: 170, height: 92)
    ctx.saveGState()
    ctx.setShadow(offset: CGSize(width: 0, height: 8), blur: 16, color: NSColor.black.withAlphaComponent(0.4).cgColor)
    color(0xFFFFFF).setStroke()
    let outline = rr(bat, 22); outline.lineWidth = 12; outline.stroke()
    ctx.restoreGState()
    color(0xFFFFFF).setFill()
    rr(NSRect(x: bat.maxX + 8, y: bat.midY - 18, width: 16, height: 36), 6).fill()
    color(0x4ADE80).setFill()
    rr(NSRect(x: bat.minX + 16, y: bat.minY + 16, width: (bat.width - 32) * 0.7, height: bat.height - 32), 9).fill()
    return true
}

let rep = NSBitmapImageRep(bitmapDataPlanes: nil, pixelsWide: Int(S), pixelsHigh: Int(S), bitsPerSample: 8,
                           samplesPerPixel: 4, hasAlpha: true, isPlanar: false, colorSpaceName: .deviceRGB,
                           bytesPerRow: 0, bitsPerPixel: 0)!
NSGraphicsContext.saveGraphicsState()
NSGraphicsContext.current = NSGraphicsContext(bitmapImageRep: rep)
img.draw(in: NSRect(x: 0, y: 0, width: S, height: S))
NSGraphicsContext.restoreGraphicsState()
try! rep.representation(using: .png, properties: [:])!.write(to: URL(fileURLWithPath: "\(out)/logo-1024.png"))
print("wrote \(out)/logo-1024.png")
