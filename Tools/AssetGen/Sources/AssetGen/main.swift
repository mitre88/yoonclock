//
//  main.swift
//  AssetGen — headless renderer for Yoonclock.
//
//  Renders the shared SwiftUI faces to PNG with no simulator required:
//    swift run assetgen proof         → verification sheets in /tmp/yoon_proof
//    swift run assetgen icon <dir>    → full AppIcon set
//    swift run assetgen screenshots <dir> → App Store screenshots (1320x2868 / landscape)
//

import SwiftUI
import AppKit
import Foundation

// MARK: - PNG output (opaque, no alpha channel — App Store requires it)

@MainActor
func renderCGImage<V: View>(_ view: V, pixelWidth: Int, pixelHeight: Int) -> CGImage? {
    let renderer = ImageRenderer(content:
        view.frame(width: CGFloat(pixelWidth), height: CGFloat(pixelHeight))
    )
    renderer.scale = 1
    renderer.isOpaque = true
    return renderer.cgImage
}

func writeOpaquePNG(_ cg: CGImage, to url: URL) throws {
    let w = cg.width, h = cg.height
    let cs = CGColorSpace(name: CGColorSpace.sRGB) ?? CGColorSpaceCreateDeviceRGB()
    guard let ctx = CGContext(data: nil, width: w, height: h, bitsPerComponent: 8,
                              bytesPerRow: 0, space: cs,
                              bitmapInfo: CGImageAlphaInfo.noneSkipLast.rawValue) else {
        throw NSError(domain: "assetgen", code: 1)
    }
    ctx.setFillColor(CGColor(red: 0, green: 0, blue: 0, alpha: 1))
    ctx.fill(CGRect(x: 0, y: 0, width: w, height: h))
    ctx.interpolationQuality = .high
    ctx.draw(cg, in: CGRect(x: 0, y: 0, width: w, height: h))
    guard let flat = ctx.makeImage() else { throw NSError(domain: "assetgen", code: 2) }
    let rep = NSBitmapImageRep(cgImage: flat)
    guard let data = rep.representation(using: .png, properties: [:]) else {
        throw NSError(domain: "assetgen", code: 3)
    }
    try data.write(to: url)
}

@MainActor
func save<V: View>(_ view: V, w: Int, h: Int, to url: URL) {
    guard let cg = renderCGImage(view, pixelWidth: w, pixelHeight: h) else {
        FileHandle.standardError.write("FAILED render \(url.lastPathComponent)\n".data(using: .utf8)!); return
    }
    do { try writeOpaquePNG(cg, to: url); print("  ✓ \(url.lastPathComponent) \(w)x\(h)") }
    catch { FileHandle.standardError.write("FAILED write \(url.lastPathComponent): \(error)\n".data(using: .utf8)!) }
}

func ensureDir(_ url: URL) {
    try? FileManager.default.createDirectory(at: url, withIntermediateDirectories: true)
}

// MARK: - Proof sheets (verify bespoke numerals before wiring the app)

@MainActor
func runProof() {
    let dir = URL(fileURLWithPath: "/tmp/yoon_proof")
    ensureDir(dir)
    let tenDigits: [ClockGlyph] = (0...9).map { .digit($0) }

    // Vector engine — the risky freehand set.
    let vectorProof = VStack(spacing: 0) {
        digitsRow(.minimal, theme: ClockFace.minimal.theme(id: "graphite"))
        digitsRow(.flip, theme: ClockFace.flip.theme(id: "graphite"))
        digitsRow(.varsity, theme: ClockFace.varsity.theme(id: "lime"))
    }
    save(vectorProof, w: 1200, h: 900, to: dir.appendingPathComponent("proof_vector.png"))

    // Pixel + segment engines.
    let otherProof = VStack(spacing: 0) {
        pixelRow(.pixel, theme: ClockFace.pixel.theme(id: "butter"))
        pixelRow(.terminal, theme: ClockFace.terminal.theme(id: "phosphor"))
        segRow(.lcd, theme: ClockFace.lcd.theme(id: "classic"))
    }
    save(otherProof, w: 1200, h: 900, to: dir.appendingPathComponent("proof_other.png"))

    // All 9 faces at showcase time, landscape tiles.
    save(facesContactSheet(), w: 1500, h: 960, to: dir.appendingPathComponent("proof_faces.png"))

    print("proof written to \(dir.path)")

    @MainActor func digitsRow(_ face: ClockFace, theme: FaceTheme) -> some View {
        ZStack {
            theme.backgroundGradient
            VectorClockView(glyphs: tenDigits, theme: theme,
                            style: face == .minimal ? .minimal : (face == .flip ? .flip : .varsity))
                .padding(24)
        }.frame(height: 300)
    }
    @MainActor func pixelRow(_ face: ClockFace, theme: FaceTheme) -> some View {
        ZStack {
            theme.backgroundGradient
            PixelClockView(glyphs: tenDigits, theme: theme,
                           style: face == .pixel ? .extruded : .flat,
                           pixelGap: 0.14, glow: face == .terminal).padding(24)
        }.frame(height: 300)
    }
    @MainActor func segRow(_ face: ClockFace, theme: FaceTheme) -> some View {
        ZStack {
            theme.backgroundGradient
            SevenSegmentView(glyphs: tenDigits, theme: theme, style: .lcd).padding(24)
        }.frame(height: 300)
    }
}

@MainActor
func facesContactSheet() -> some View {
    let cfg = ClockConfig(twentyFourHour: true, showSeconds: false, showDate: false, showLabel: true, padHour: true)
    let faces = ClockFace.allCases
    return VStack(spacing: 6) {
        ForEach(0..<3) { row in
            HStack(spacing: 6) {
                ForEach(0..<3) { col in
                    let face = faces[row * 3 + col]
                    ClockFaceView(face: face, theme: face.defaultTheme, time: .showcase, config: cfg)
                        .frame(width: 480, height: 300)
                }
            }
        }
    }.padding(6).background(Color.black)
}

// MARK: - Entry

let args = CommandLine.arguments
let command = args.count > 1 ? args[1] : "proof"

switch command {
case "proof":
    MainActor.assumeIsolated { runProof() }
case "icon":
    let out = args.count > 2 ? args[2] : "/tmp/yoon_icon"
    MainActor.assumeIsolated { runIcon(outDir: out) }
case "screenshots":
    let out = args.count > 2 ? args[2] : "/tmp/yoon_shots"
    MainActor.assumeIsolated { runScreenshots(outDir: out) }
default:
    print("usage: assetgen [proof|icon <dir>|screenshots <dir>]")
}
