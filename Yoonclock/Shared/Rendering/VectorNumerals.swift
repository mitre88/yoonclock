//
//  VectorNumerals.swift
//  Yoonclock
//
//  Hand-drawn geometric numeral centrelines (bezier). One skeleton set, three
//  treatments: a hairline (Minimal), an outlined 3D slab (Varsity) and bold
//  fills on mechanical split-flap cards (Flip). Numerals are drawn on a 64x100
//  template and mapped into any rect.
//

import SwiftUI

enum VectorNumerals {
    static let tW: CGFloat = 64
    static let tH: CGFloat = 100

    /// Centreline path for a digit mapped into `rect`. Curves for round glyphs,
    /// lines for angular ones. Not closed except 0 and 8.
    static func path(for d: Int, in rect: CGRect) -> Path {
        func p(_ x: CGFloat, _ y: CGFloat) -> CGPoint {
            CGPoint(x: rect.minX + (x / tW) * rect.width,
                    y: rect.minY + (y / tH) * rect.height)
        }
        var path = Path()
        switch d {
        case 0:
            path.addEllipse(in: CGRect(x: p(10, 8).x, y: p(10, 8).y,
                                       width: p(54, 8).x - p(10, 8).x,
                                       height: p(10, 92).y - p(10, 8).y))
        case 1:
            path.move(to: p(20, 24)); path.addLine(to: p(34, 10)) // flag
            path.addLine(to: p(34, 92))                           // stem
            path.move(to: p(16, 92)); path.addLine(to: p(52, 92)) // base
        case 2:
            path.move(to: p(12, 30))
            path.addCurve(to: p(52, 32), control1: p(12, 6), control2: p(54, 6))  // top arch
            path.addLine(to: p(12, 92))                                           // diagonal
            path.addLine(to: p(54, 92))                                           // base
        case 3:
            path.move(to: p(12, 20))
            path.addCurve(to: p(32, 50), control1: p(50, 4), control2: p(54, 34))  // top bowl
            path.addCurve(to: p(12, 80), control1: p(56, 50), control2: p(50, 96)) // bottom bowl
        case 4:
            path.move(to: p(44, 92)); path.addLine(to: p(44, 8)) // right stem
            path.move(to: p(44, 10)); path.addLine(to: p(10, 66)) // diagonal
            path.addLine(to: p(56, 66))                           // crossbar
        case 5:
            path.move(to: p(52, 10)); path.addLine(to: p(18, 10)) // top bar
            path.addLine(to: p(18, 44))                           // left stem
            path.addCurve(to: p(30, 86), control1: p(52, 40), control2: p(54, 74))  // belly
            path.addCurve(to: p(12, 72), control1: p(18, 90), control2: p(12, 82))  // tail
        case 6:
            path.move(to: p(48, 18))
            path.addCurve(to: p(12, 58), control1: p(30, 4), control2: p(12, 28))    // spine
            path.addCurve(to: p(54, 62), control1: p(12, 94), control2: p(54, 92))   // bottom loop R
            path.addCurve(to: p(12, 58), control1: p(54, 38), control2: p(22, 40))   // close loop
        case 7:
            path.move(to: p(10, 10)); path.addLine(to: p(54, 10)) // top bar
            path.addLine(to: p(26, 92))                           // diagonal
        case 8:
            path.addEllipse(in: CGRect(x: p(13, 10).x, y: p(13, 10).y,
                                       width: p(51, 10).x - p(13, 10).x,
                                       height: p(13, 48).y - p(13, 10).y)) // top loop
            path.addEllipse(in: CGRect(x: p(9, 46).x, y: p(9, 46).y,
                                       width: p(55, 46).x - p(9, 46).x,
                                       height: p(9, 92).y - p(9, 46).y))   // bottom loop
        case 9:
            path.move(to: p(16, 82))
            path.addCurve(to: p(52, 42), control1: p(34, 96), control2: p(52, 72))   // spine
            path.addCurve(to: p(10, 38), control1: p(52, 6), control2: p(10, 8))     // top loop L
            path.addCurve(to: p(52, 42), control1: p(10, 62), control2: p(42, 60))   // close loop
        default: break
        }
        return path
    }
}

struct VectorClockView: View {
    enum Style { case minimal, varsity, flip }

    let glyphs: [ClockGlyph]
    let theme: FaceTheme
    var style: Style

    var body: some View {
        Canvas { ctx, size in draw(&ctx, size) }
            .accessibilityHidden(true)
    }

    private func advance(_ g: ClockGlyph) -> CGFloat {
        switch g {
        case .digit: return style == .flip ? 0.80 : 0.70
        case .colon: return style == .flip ? 0.40 : 0.34
        case .space: return 0.40
        }
    }

    private func draw(_ ctx: inout GraphicsContext, _ size: CGSize) {
        let sumK = glyphs.reduce(0) { $0 + advance($1) }
        guard sumK > 0 else { return }
        var H = size.height * (style == .flip ? 0.80 : 0.86)
        if sumK * H > size.width * 0.95 { H = size.width * 0.95 / sumK }
        let totalW = sumK * H
        var x = (size.width - totalW) / 2
        let y = (size.height - H) / 2

        for g in glyphs {
            let adv = advance(g) * H
            switch g {
            case .digit(let d):
                let w = H * (style == .flip ? 0.66 : 0.64)
                let rect = CGRect(x: x + (adv - w) / 2, y: y, width: w, height: H)
                if style == .flip {
                    drawFlipCard(&ctx, digit: d, in: CGRect(x: x + adv * 0.06, y: y, width: adv * 0.88, height: H))
                } else {
                    drawStroked(&ctx, digit: d, in: rect, H: H)
                }
            case .colon:
                drawColon(&ctx, in: CGRect(x: x, y: y, width: adv, height: H), H: H)
            case .space: break
            }
            x += adv
        }
    }

    private func drawStroked(_ ctx: inout GraphicsContext, digit d: Int, in rect: CGRect, H: CGFloat) {
        let path = VectorNumerals.path(for: d, in: rect)
        switch style {
        case .minimal:
            let lw = H * 0.036
            ctx.stroke(path, with: .color(theme.digit),
                       style: StrokeStyle(lineWidth: lw, lineCap: .round, lineJoin: .round))
        case .varsity:
            let main = H * 0.15
            let outline = main + H * 0.055
            let shadow = path.offsetBy(dx: H * 0.05, dy: H * 0.06)
            ctx.stroke(shadow, with: .color(theme.shade),
                       style: StrokeStyle(lineWidth: main, lineCap: .round, lineJoin: .round))
            ctx.stroke(path, with: .color(theme.shade),
                       style: StrokeStyle(lineWidth: outline, lineCap: .round, lineJoin: .round))
            ctx.stroke(path, with: .color(theme.digit),
                       style: StrokeStyle(lineWidth: main, lineCap: .round, lineJoin: .round))
        case .flip:
            break
        }
    }

    private func drawFlipCard(_ ctx: inout GraphicsContext, digit d: Int, in rect: CGRect) {
        let card = rect.insetBy(dx: rect.width * 0.04, dy: rect.height * 0.02)
        let radius = card.width * 0.14
        // card body with a top→bottom sheen
        let body = Path(roundedRect: card, cornerRadius: radius)
        ctx.fill(body, with: .linearGradient(
            Gradient(colors: [theme.solidBackground.blended(with: .white, amount: 0.10),
                              theme.solidBackground,
                              theme.shade]),
            startPoint: CGPoint(x: card.midX, y: card.minY),
            endPoint: CGPoint(x: card.midX, y: card.maxY)))
        // digit
        let inner = card.insetBy(dx: card.width * 0.16, dy: card.height * 0.12)
        let dpath = VectorNumerals.path(for: d, in: inner)
        ctx.stroke(dpath, with: .color(theme.digit),
                   style: StrokeStyle(lineWidth: inner.height * 0.13, lineCap: .round, lineJoin: .round))
        // horizontal hinge split
        let midY = card.midY
        ctx.fill(Path(CGRect(x: card.minX, y: midY - card.height * 0.006,
                             width: card.width, height: card.height * 0.012)),
                 with: .color(.black.opacity(0.45)))
        ctx.fill(Path(CGRect(x: card.minX, y: midY, width: card.width, height: card.height * 0.5))
                    .intersection(body),
                 with: .color(.black.opacity(0.06)))
        // side hinge nubs
        let nub = card.height * 0.05
        for cx in [card.minX, card.maxX] {
            ctx.fill(Path(ellipseIn: CGRect(x: cx - nub / 2, y: midY - nub / 2, width: nub, height: nub)),
                     with: .color(.black.opacity(0.5)))
        }
        // outer edge
        ctx.stroke(body, with: .color(.black.opacity(0.35)), lineWidth: max(1, card.width * 0.01))
    }

    private func drawColon(_ ctx: inout GraphicsContext, in rect: CGRect, H: CGFloat) {
        let r = style == .minimal ? H * 0.028 : H * 0.055
        let cx = rect.midX
        let y1 = rect.minY + H * 0.40
        let y2 = rect.minY + H * 0.66
        let color = style == .varsity ? theme.digit : theme.digit
        for cy in [y1, y2] {
            let dot = Path(ellipseIn: CGRect(x: cx - r, y: cy - r, width: r * 2, height: r * 2))
            if style == .varsity {
                ctx.fill(dot.offsetBy(dx: H * 0.05, dy: H * 0.06), with: .color(theme.shade))
            }
            ctx.fill(dot, with: .color(color))
        }
    }
}

private extension Path {
    func offsetBy(dx: CGFloat, dy: CGFloat) -> Path {
        applying(CGAffineTransform(translationX: dx, y: dy))
    }
}
