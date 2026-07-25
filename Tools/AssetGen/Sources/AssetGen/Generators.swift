//
//  Generators.swift
//  AssetGen — app icon generator.
//

import SwiftUI
import Foundation

// MARK: - Icon art

/// A pixel clock: clean octagonal ring, bold hands to 12 and 3.
private let clockBitmap: [String] = [
    "000011110000",
    "001100001100",
    "010000000010",
    "010000000010",
    "100000100001",
    "100000100001",
    "100000111001",
    "100000000001",
    "010000000010",
    "010000000010",
    "001100001100",
    "000011110000",
]

struct IconArt: View {
    enum Kind { case clock, digits }
    var kind: Kind = .clock
    var bg: [Color] = [Brand.butter, Brand.butterHi]
    var ink: Color = Brand.ink
    var shade: Color = Color(hex: "B7A733")

    var body: some View {
        GeometryReader { geo in
            let s = min(geo.size.width, geo.size.height)
            ZStack {
                LinearGradient(colors: bg, startPoint: .topLeading, endPoint: .bottomTrailing)
                // soft inner vignette for depth
                RadialGradient(colors: [.white.opacity(0.25), .clear],
                               center: .topLeading, startRadius: 0, endRadius: s * 0.9)
                Group {
                    switch kind {
                    case .clock:
                        PixelBitmapView(rows: clockBitmap, digit: ink, shade: shade,
                                        style: .extruded, pixelGap: 0.08)
                            .padding(s * 0.17)
                    case .digits:
                        PixelClockView(glyphs: [.digit(1), .digit(0)],
                                       theme: FaceTheme(id: "i", name: "i", background: bg,
                                                        digit: ink, shade: shade, accent: .red, label: nil),
                                       style: .extruded, pixelGap: 0.10)
                            .padding(s * 0.16)
                    }
                }
            }
            .frame(width: s, height: s)
        }
    }
}

// MARK: - Icon generation

@MainActor func runScreenshots(outDir: String) {
    ScreenshotStudio.run(outDir: outDir)
}

@MainActor func runIcon(outDir: String) {
    let dir = URL(fileURLWithPath: outDir)
    ensureDir(dir)

    // Candidates for the visual loop.
    let candDir = URL(fileURLWithPath: "/tmp/yoon_icon_candidates")
    ensureDir(candDir)
    let candidates: [(String, IconArt)] = [
        ("A_clock_butter", IconArt(kind: .clock)),
        ("B_digits_butter", IconArt(kind: .digits)),
        ("C_clock_ink", IconArt(kind: .clock, bg: [Color(hex: "1A1A1D"), Color(hex: "2A2A2E")],
                                 ink: Brand.butter, shade: Color(hex: "7A6E20"))),
    ]
    for (name, art) in candidates {
        for px in [1024, 120, 40] {
            save(art, w: px, h: px, to: candDir.appendingPathComponent("\(name)_\(px).png"))
        }
    }

    // Final icon: candidate A (butter clock). Single-size 1024 for the asset catalog.
    let final = IconArt(kind: .clock)
    save(final, w: 1024, h: 1024, to: dir.appendingPathComponent("AppIcon-1024.png"))

    // Also emit a dark variant (iOS 18 tinted/dark icon support).
    let dark = IconArt(kind: .clock, bg: [Color(hex: "17170A"), Color(hex: "26260E")],
                       ink: Brand.butter, shade: Color(hex: "6E6420"))
    save(dark, w: 1024, h: 1024, to: dir.appendingPathComponent("AppIcon-1024-dark.png"))

    writeContentsJSON(dir)
    print("icon written to \(dir.path); candidates in \(candDir.path)")
}

private func writeContentsJSON(_ dir: URL) {
    let json = """
    {
      "images" : [
        {
          "filename" : "AppIcon-1024.png",
          "idiom" : "universal",
          "platform" : "ios",
          "size" : "1024x1024"
        },
        {
          "appearances" : [
            { "appearance" : "luminosity", "value" : "dark" }
          ],
          "filename" : "AppIcon-1024-dark.png",
          "idiom" : "universal",
          "platform" : "ios",
          "size" : "1024x1024"
        }
      ],
      "info" : { "author" : "xcode", "version" : 1 }
    }
    """
    try? json.write(to: dir.appendingPathComponent("Contents.json"), atomically: true, encoding: .utf8)
}
