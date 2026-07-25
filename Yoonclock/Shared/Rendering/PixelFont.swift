//
//  PixelFont.swift
//  Yoonclock
//
//  A bespoke 5x7 bitmap numeral set drawn with Canvas. One glyph table drives
//  three looks: flat dot-matrix (Terminal), drop-extruded pixels (Butter) and
//  stacked isometric cubes (Arcade). No system fonts — every pixel is ours.
//

import SwiftUI

enum PixelFont {
    static let rows = 7

    /// '1' = lit pixel. Digits are 5 wide; colon/space are 2 wide.
    static let glyphs: [Character: [String]] = [
        "0": ["01110", "10001", "10011", "10101", "11001", "10001", "01110"],
        "1": ["00100", "01100", "00100", "00100", "00100", "00100", "01110"],
        "2": ["01110", "10001", "00001", "00010", "00100", "01000", "11111"],
        "3": ["11111", "00010", "00100", "00010", "00001", "10001", "01110"],
        "4": ["00010", "00110", "01010", "10010", "11111", "00010", "00010"],
        "5": ["11111", "10000", "11110", "00001", "00001", "10001", "01110"],
        "6": ["00110", "01000", "10000", "11110", "10001", "10001", "01110"],
        "7": ["11111", "00001", "00010", "00100", "01000", "01000", "01000"],
        "8": ["01110", "10001", "10001", "01110", "10001", "10001", "01110"],
        "9": ["01110", "10001", "10001", "01111", "00001", "00010", "01100"],
        ":": ["00", "11", "11", "00", "11", "11", "00"],
        " ": ["00", "00", "00", "00", "00", "00", "00"],
    ]

    static func bitmap(for glyph: ClockGlyph) -> [String] {
        switch glyph {
        case .digit(let d): return glyphs[Character("\(d)")] ?? glyphs["0"]!
        case .colon:        return glyphs[":"]!
        case .space:        return glyphs[" "]!
        }
    }

    static func columns(for glyph: ClockGlyph) -> Int {
        bitmap(for: glyph).first?.count ?? 5
    }
}

struct PixelClockView: View {
    enum Style { case flat, extruded, voxel }

    let glyphs: [ClockGlyph]
    let theme: FaceTheme
    var style: Style = .extruded
    var pixelGap: CGFloat = 0.14   // fraction of a cell left as a gap between pixels
    var glow: Bool = false

    var body: some View {
        Canvas { ctx, size in draw(&ctx, size) }
            .accessibilityHidden(true)
    }

    private func draw(_ ctx: inout GraphicsContext, _ size: CGSize) {
        let gapCols = 1
        let totalCols = glyphs.reduce(0) { $0 + PixelFont.columns(for: $1) }
            + gapCols * max(0, glyphs.count - 1)
        guard totalCols > 0 else { return }

        // Reserve room for the 3D depth so nothing clips.
        let depthReserve: CGFloat = style == .flat ? 0 : 1
        let cell = min(size.width / (CGFloat(totalCols) + depthReserve),
                       size.height / (CGFloat(PixelFont.rows) + depthReserve))
        let depth = style == .flat ? 0 : cell * 0.30

        let gridW = CGFloat(totalCols) * cell + depth
        let gridH = CGFloat(PixelFont.rows) * cell + depth
        let originX = (size.width - gridW) / 2
        let originY = (size.height - gridH) / 2

        var colCursor = 0
        // Build one union path of front faces for a clean extrusion silhouette.
        var frontRects: [CGRect] = []
        var cubes: [CGRect] = []

        for glyph in glyphs {
            let bmp = PixelFont.bitmap(for: glyph)
            let cols = bmp.first?.count ?? 5
            for (r, rowStr) in bmp.enumerated() {
                for (c, ch) in rowStr.enumerated() where ch == "1" {
                    let x = originX + CGFloat(colCursor + c) * cell
                    let y = originY + CGFloat(r) * cell
                    let inset = cell * pixelGap / 2
                    let rect = CGRect(x: x + inset, y: y + inset,
                                      width: cell - inset * 2, height: cell - inset * 2)
                    frontRects.append(rect)
                    cubes.append(CGRect(x: x, y: y, width: cell, height: cell))
                }
            }
            colCursor += cols + gapCols
        }

        switch style {
        case .flat:
            drawFlat(&ctx, rects: frontRects, cell: cell)
        case .extruded:
            drawExtruded(&ctx, rects: frontRects, depth: depth, cell: cell)
        case .voxel:
            drawVoxel(&ctx, cells: cubes, depth: max(depth, cell * 0.34))
        }
    }

    private func roundedPath(_ rects: [CGRect], radius: CGFloat) -> Path {
        var p = Path()
        for r in rects { p.addRoundedRect(in: r, cornerSize: CGSize(width: radius, height: radius)) }
        return p
    }

    private func drawFlat(_ ctx: inout GraphicsContext, rects: [CGRect], cell: CGFloat) {
        let path = roundedPath(rects, radius: cell * 0.22)
        if glow {
            var layer = ctx
            layer.addFilter(.blur(radius: cell * 0.55))
            layer.fill(path, with: .color(theme.digit.opacity(0.9)))
        }
        ctx.fill(path, with: .color(theme.digit))
        // subtle inner highlight
        ctx.fill(roundedPath(rects.map { $0.insetBy(dx: $0.width * 0.32, dy: $0.height * 0.32) },
                             radius: cell * 0.14),
                 with: .color(.white.opacity(0.10)))
    }

    private func drawExtruded(_ ctx: inout GraphicsContext, rects: [CGRect], depth: CGFloat, cell: CGFloat) {
        let radius = cell * 0.16
        let front = roundedPath(rects, radius: radius)
        // Side/extrusion silhouette: the same shape pushed down-right, drawn first.
        let side = front.offsetBy(dx: depth, dy: depth)
        // connective quads so the extrusion looks solid, not two stacked plates
        var bridge = Path()
        for r in rects {
            bridge.move(to: CGPoint(x: r.minX, y: r.minY))
            bridge.addLine(to: CGPoint(x: r.minX + depth, y: r.minY + depth))
            bridge.addLine(to: CGPoint(x: r.maxX + depth, y: r.maxY + depth))
            bridge.addLine(to: CGPoint(x: r.maxX, y: r.maxY))
            bridge.closeSubpath()
        }
        ctx.fill(side, with: .color(theme.shade))
        ctx.fill(bridge, with: .color(theme.shade))
        ctx.fill(front, with: .color(theme.digit))
        // top-left highlight strip on each pixel for a hint of gloss
        let hi = rects.map { CGRect(x: $0.minX, y: $0.minY, width: $0.width, height: $0.height * 0.24) }
        ctx.fill(roundedPath(hi, radius: radius * 0.6), with: .color(.white.opacity(0.14)))
    }

    private func drawVoxel(_ ctx: inout GraphicsContext, cells: [CGRect], depth: CGFloat) {
        // Painter's order: back-to-front (top-left first) so cubes overlap correctly.
        let ordered = cells.sorted { ($0.minY, $0.minX) < ($1.minY, $1.minX) }
        let top = theme.digit.opacity(1.0)
        let topFace = lighten(theme.digit)
        let sideFace = theme.shade
        for r in ordered {
            // top face (parallelogram going up-right)
            var t = Path()
            t.move(to: CGPoint(x: r.minX, y: r.minY))
            t.addLine(to: CGPoint(x: r.minX + depth, y: r.minY - depth))
            t.addLine(to: CGPoint(x: r.maxX + depth, y: r.minY - depth))
            t.addLine(to: CGPoint(x: r.maxX, y: r.minY))
            t.closeSubpath()
            // right face
            var s = Path()
            s.move(to: CGPoint(x: r.maxX, y: r.minY))
            s.addLine(to: CGPoint(x: r.maxX + depth, y: r.minY - depth))
            s.addLine(to: CGPoint(x: r.maxX + depth, y: r.maxY - depth))
            s.addLine(to: CGPoint(x: r.maxX, y: r.maxY))
            s.closeSubpath()
            ctx.fill(s, with: .color(sideFace))
            ctx.fill(t, with: .color(topFace))
            ctx.fill(Path(r), with: .color(top))
            ctx.stroke(Path(r), with: .color(.black.opacity(0.18)), lineWidth: max(0.5, depth * 0.05))
        }
    }

    private func lighten(_ c: Color) -> Color {
        // cheap tint toward white for the top face
        return c.opacity(1.0).blended(with: .white, amount: 0.32)
    }
}

/// Draws an arbitrary on/off pixel bitmap with the same extrude/voxel look as the
/// clock digits. Used for the app icon and brand mark.
struct PixelBitmapView: View {
    let rows: [String]          // '1' = lit
    let digit: Color
    let shade: Color
    var style: PixelClockView.Style = .extruded
    var pixelGap: CGFloat = 0.10

    var body: some View {
        Canvas { ctx, size in draw(&ctx, size) }.accessibilityHidden(true)
    }

    private func draw(_ ctx: inout GraphicsContext, _ size: CGSize) {
        let cols = rows.map(\.count).max() ?? 1
        let rCount = rows.count
        guard cols > 0, rCount > 0 else { return }
        let reserve: CGFloat = style == .flat ? 0 : 1
        let cell = min(size.width / (CGFloat(cols) + reserve),
                       size.height / (CGFloat(rCount) + reserve))
        let depth = style == .flat ? 0 : cell * 0.34
        let gridW = CGFloat(cols) * cell + depth
        let gridH = CGFloat(rCount) * cell + depth
        let ox = (size.width - gridW) / 2
        let oy = (size.height - gridH) / 2

        var rects: [CGRect] = []
        for (r, row) in rows.enumerated() {
            for (c, ch) in row.enumerated() where ch == "1" {
                let inset = cell * pixelGap / 2
                rects.append(CGRect(x: ox + CGFloat(c) * cell + inset,
                                    y: oy + CGFloat(r) * cell + inset,
                                    width: cell - inset * 2, height: cell - inset * 2))
            }
        }
        let radius = cell * 0.16
        var front = Path(); for r in rects { front.addRoundedRect(in: r, cornerSize: .init(width: radius, height: radius)) }

        if style != .flat {
            let side = front.applying(.init(translationX: depth, y: depth))
            var bridge = Path()
            for r in rects {
                bridge.move(to: CGPoint(x: r.minX, y: r.minY))
                bridge.addLine(to: CGPoint(x: r.minX + depth, y: r.minY + depth))
                bridge.addLine(to: CGPoint(x: r.maxX + depth, y: r.maxY + depth))
                bridge.addLine(to: CGPoint(x: r.maxX, y: r.maxY))
                bridge.closeSubpath()
            }
            ctx.fill(side, with: .color(shade))
            ctx.fill(bridge, with: .color(shade))
        }
        ctx.fill(front, with: .color(digit))
        let hi = rects.map { CGRect(x: $0.minX, y: $0.minY, width: $0.width, height: $0.height * 0.22) }
        var hiPath = Path(); for r in hi { hiPath.addRoundedRect(in: r, cornerSize: .init(width: radius * 0.6, height: radius * 0.6)) }
        ctx.fill(hiPath, with: .color(.white.opacity(0.12)))
    }
}

extension Color {
    /// Simple linear blend in sRGB — good enough for face highlights.
    func blended(with other: Color, amount: Double) -> Color {
        let a = resolvedComponents()
        let b = other.resolvedComponents()
        let t = max(0, min(1, amount))
        return Color(.sRGB,
                     red: a.0 + (b.0 - a.0) * t,
                     green: a.1 + (b.1 - a.1) * t,
                     blue: a.2 + (b.2 - a.2) * t,
                     opacity: a.3 + (b.3 - a.3) * t)
    }

    /// Best-effort component extraction that works on iOS and macOS.
    func resolvedComponents() -> (Double, Double, Double, Double) {
        #if canImport(UIKit)
        let ui = UIColor(self)
        var r: CGFloat = 0, g: CGFloat = 0, b: CGFloat = 0, a: CGFloat = 0
        ui.getRed(&r, green: &g, blue: &b, alpha: &a)
        return (Double(r), Double(g), Double(b), Double(a))
        #elseif canImport(AppKit)
        let ns = NSColor(self).usingColorSpace(.sRGB) ?? NSColor(self)
        return (Double(ns.redComponent), Double(ns.greenComponent),
                Double(ns.blueComponent), Double(ns.alphaComponent))
        #else
        return (0, 0, 0, 1)
        #endif
    }
}
