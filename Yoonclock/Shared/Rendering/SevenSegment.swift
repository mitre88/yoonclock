//
//  SevenSegment.swift
//  Yoonclock
//
//  A bespoke seven-segment display drawn with beveled hex bars. Three renders:
//  liquid-crystal (with ghost segments), red-LED bloom, and glowing neon tubes.
//

import SwiftUI

enum Seg: CaseIterable { case a, b, c, d, e, f, g }

enum SegmentFont {
    /// Lit segments per digit.
    static func on(_ d: Int) -> Set<Seg> {
        switch d {
        case 0: return [.a, .b, .c, .d, .e, .f]
        case 1: return [.b, .c]
        case 2: return [.a, .b, .g, .e, .d]
        case 3: return [.a, .b, .g, .c, .d]
        case 4: return [.f, .g, .b, .c]
        case 5: return [.a, .f, .g, .c, .d]
        case 6: return [.a, .f, .g, .e, .c, .d]
        case 7: return [.a, .b, .c]
        case 8: return [.a, .b, .c, .d, .e, .f, .g]
        case 9: return [.a, .b, .c, .d, .f, .g]
        default: return []
        }
    }
}

struct SevenSegmentView: View {
    enum Style { case lcd, led, neon }

    let glyphs: [ClockGlyph]
    let theme: FaceTheme
    var style: Style = .lcd
    var slant: CGFloat = 0.07
    var showGhost: Bool = true

    var body: some View {
        Canvas { ctx, size in draw(&ctx, size) }
            .accessibilityHidden(true)
    }

    // Advance widths expressed as multiples of digit height H.
    private func advance(_ g: ClockGlyph) -> CGFloat {
        switch g {
        case .digit: return 0.74
        case .colon: return 0.36
        case .space: return 0.42
        }
    }

    private func draw(_ ctx: inout GraphicsContext, _ size: CGSize) {
        let sumK = glyphs.reduce(0) { $0 + advance($1) }
        guard sumK > 0 else { return }

        var H = size.height * 0.84
        if sumK * H > size.width * 0.96 { H = size.width * 0.96 / sumK }
        let totalW = sumK * H
        var x = (size.width - totalW) / 2
        let y = (size.height - H) / 2

        for g in glyphs {
            let adv = advance(g) * H
            switch g {
            case .digit(let d):
                let w = H * 0.60
                let rect = CGRect(x: x + (adv - w) / 2, y: y, width: w, height: H)
                drawDigit(&ctx, d, in: rect)
            case .colon:
                drawColon(&ctx, in: CGRect(x: x, y: y, width: adv, height: H))
            case .space:
                break
            }
            x += adv
        }
    }

    // Apply slant: top of the digit leans right.
    private func skew(_ p: CGPoint, _ rect: CGRect) -> CGPoint {
        CGPoint(x: p.x + (rect.maxY - p.y) * slant, y: p.y)
    }

    private func drawDigit(_ ctx: inout GraphicsContext, _ d: Int, in rect: CGRect) {
        let lit = SegmentFont.on(d)
        let t = rect.width * 0.19
        let ht = t / 2
        let m = t * 0.55
        let sgap = t * 0.34

        let W = rect.width, Hh = rect.height
        let ox = rect.minX, oy = rect.minY

        let ax1 = ox + m + ht + sgap
        let ax2 = ox + W - m - ht - sgap
        let ayA = oy + m + ht
        let ayG = oy + Hh / 2
        let ayD = oy + Hh - m - ht
        let vxL = ox + m + ht
        let vxR = ox + W - m - ht
        let vyT1 = oy + m + t + sgap
        let vyT2 = oy + Hh / 2 - ht - sgap
        let vyB1 = oy + Hh / 2 + ht + sgap
        let vyB2 = oy + Hh - m - t - sgap

        func horiz(_ cy: CGFloat) -> (Path, [CGPoint]) {
            var p = Path()
            let pts = [CGPoint(x: ax1, y: cy), CGPoint(x: ax1 + ht, y: cy - ht),
                      CGPoint(x: ax2 - ht, y: cy - ht), CGPoint(x: ax2, y: cy),
                      CGPoint(x: ax2 - ht, y: cy + ht), CGPoint(x: ax1 + ht, y: cy + ht)]
                .map { skew($0, rect) }
            p.addLines(pts); p.closeSubpath()
            return (p, [skew(CGPoint(x: ax1, y: cy), rect), skew(CGPoint(x: ax2, y: cy), rect)])
        }
        func vert(_ cx: CGFloat, _ y1: CGFloat, _ y2: CGFloat) -> (Path, [CGPoint]) {
            var p = Path()
            let pts = [CGPoint(x: cx, y: y1), CGPoint(x: cx + ht, y: y1 + ht),
                      CGPoint(x: cx + ht, y: y2 - ht), CGPoint(x: cx, y: y2),
                      CGPoint(x: cx - ht, y: y2 - ht), CGPoint(x: cx - ht, y: y1 + ht)]
                .map { skew($0, rect) }
            p.addLines(pts); p.closeSubpath()
            return (p, [skew(CGPoint(x: cx, y: y1), rect), skew(CGPoint(x: cx, y: y2), rect)])
        }

        let geo: [Seg: (Path, [CGPoint])] = [
            .a: horiz(ayA), .g: horiz(ayG), .d: horiz(ayD),
            .f: vert(vxL, vyT1, vyT2), .b: vert(vxR, vyT1, vyT2),
            .e: vert(vxL, vyB1, vyB2), .c: vert(vxR, vyB1, vyB2),
        ]

        for seg in Seg.allCases {
            guard let (path, line) = geo[seg] else { continue }
            let isOn = lit.contains(seg)
            switch style {
            case .lcd:
                if isOn { ctx.fill(path, with: .color(theme.digit)) }
                else if showGhost { ctx.fill(path, with: .color(theme.shade.opacity(0.55))) }
            case .led:
                if isOn {
                    var glow = ctx
                    glow.addFilter(.blur(radius: t * 0.5))
                    glow.fill(path, with: .color(theme.digit.opacity(0.8)))
                    ctx.fill(path, with: .color(theme.digit))
                } else if showGhost {
                    ctx.fill(path, with: .color(theme.shade.opacity(0.35)))
                }
            case .neon:
                drawTube(&ctx, line: line, on: isOn, thickness: t)
            }
        }
    }

    private func drawTube(_ ctx: inout GraphicsContext, line: [CGPoint], on: Bool, thickness t: CGFloat) {
        guard line.count == 2 else { return }
        var path = Path(); path.move(to: line[0]); path.addLine(to: line[1])
        if on {
            var glow = ctx
            glow.addFilter(.blur(radius: t * 0.9))
            glow.stroke(path, with: .color(theme.digit.opacity(0.9)), style: StrokeStyle(lineWidth: t * 1.1, lineCap: .round))
            ctx.stroke(path, with: .color(theme.digit), style: StrokeStyle(lineWidth: t * 0.72, lineCap: .round))
            ctx.stroke(path, with: .color(.white.opacity(0.85)), style: StrokeStyle(lineWidth: t * 0.24, lineCap: .round))
        } else {
            ctx.stroke(path, with: .color(theme.shade.opacity(0.25)), style: StrokeStyle(lineWidth: t * 0.5, lineCap: .round))
        }
    }

    private func drawColon(_ ctx: inout GraphicsContext, in rect: CGRect) {
        let r = rect.width * 0.30
        let cx = rect.midX
        let y1 = rect.minY + rect.height * 0.38
        let y2 = rect.minY + rect.height * 0.66
        for cy in [y1, y2] {
            let dot = Path(ellipseIn: CGRect(x: cx - r, y: cy - r, width: r * 2, height: r * 2))
            switch style {
            case .lcd:
                ctx.fill(dot, with: .color(theme.digit))
            case .led:
                var glow = ctx; glow.addFilter(.blur(radius: r * 0.7))
                glow.fill(dot, with: .color(theme.digit.opacity(0.8)))
                ctx.fill(dot, with: .color(theme.digit))
            case .neon:
                var glow = ctx; glow.addFilter(.blur(radius: r))
                glow.fill(dot, with: .color(theme.digit.opacity(0.9)))
                ctx.fill(dot, with: .color(theme.digit))
                ctx.fill(dot.insetPath(0.5), with: .color(.white.opacity(0.7)))
            }
        }
    }
}

private extension Path {
    func insetPath(_ factor: CGFloat) -> Path {
        let b = boundingRect
        let dx = b.width * (1 - factor) / 2
        let dy = b.height * (1 - factor) / 2
        return Path(ellipseIn: b.insetBy(dx: dx, dy: dy))
    }
}
