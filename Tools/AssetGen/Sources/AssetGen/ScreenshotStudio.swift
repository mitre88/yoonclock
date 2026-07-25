//
//  ScreenshotStudio.swift
//  AssetGen — premium App Store screenshots, composed from the shared faces.
//
//  Renders 1320x2868 (iPhone 6.9") portrait frames headless. Marketing headline
//  + a device mock showing the real face art. No simulator, no alpha channel.
//

import SwiftUI
import Foundation

// MARK: - Scene model

private struct Scene {
    let id: String
    let headline: String
    let sub: String
    let bg: [Color]
    let ink: Color
    let kind: Kind

    enum Kind {
        case portrait(ClockFace, String, ClockTime)          // gallery mock
        case stand(ClockFace, String, ClockTime, night: Bool) // landscape stand
        case grid                                             // 3x3 variety
    }
}

enum ScreenshotStudio {
    static let W = 1320
    static let H = 2868

    @MainActor static func run(outDir: String) {
        let dir = URL(fileURLWithPath: outDir)
        ensureDir(dir)

        let scenes: [Scene] = [
            Scene(id: "01_hero", headline: "Your iPhone,\nreimagined as a clock",
                  sub: "A gallery of beautiful retro faces.",
                  bg: [Color(hex: "F5E14B"), Color(hex: "FBBF3A")], ink: Brand.ink,
                  kind: .portrait(.pixel, "butter", ClockTime(hour: 10, minute: 9, second: 0))),
            Scene(id: "02_gallery", headline: "Nine hand-crafted faces",
                  sub: "Pixel, LCD, flip, neon and more.",
                  bg: [Color(hex: "1B1030"), Color(hex: "3A1150")], ink: Brand.paper,
                  kind: .grid),
            Scene(id: "03_stand", headline: "Stand Mode",
                  sub: "Rotate for a desk clock that never sleeps.",
                  bg: [Color(hex: "D7E85B"), Color(hex: "A7CE3E")], ink: Color(hex: "173015"),
                  kind: .stand(.varsity, "lime", ClockTime(hour: 17, minute: 51, second: 0), night: false)),
            Scene(id: "04_themes", headline: "Make every face yours",
                  sub: "Tap a colour theme and watch it change.",
                  bg: [Color(hex: "0E1512"), Color(hex: "16302A")], ink: Brand.paper,
                  kind: .portrait(.lcd, "classic", ClockTime(hour: 8, minute: 24, second: 0))),
            Scene(id: "05_craft", headline: "Bespoke numerals,\ndrawn by hand",
                  sub: "Every pixel and curve is ours.",
                  bg: [Color(hex: "120426"), Color(hex: "26063E")], ink: Brand.paper,
                  kind: .portrait(.neon, "miami", ClockTime(hour: 22, minute: 47, second: 0))),
            Scene(id: "06_night", headline: "Glows all night",
                  sub: "Auto-dims after dark. Stays awake.",
                  bg: [Color(hex: "05070E"), Color(hex: "0B1030")], ink: Brand.paper,
                  kind: .stand(.neon, "lagoon", ClockTime(hour: 3, minute: 14, second: 0), night: true)),
        ]

        for scene in scenes {
            save(ScreenshotFrame(scene: scene), w: W, h: H,
                 to: dir.appendingPathComponent("\(scene.id).png"))
        }

        // Contact montage for quick QA.
        save(ContactMontage(scenes: scenes), w: 1980, h: 1440,
             to: URL(fileURLWithPath: "/tmp/yoon_shots_contact.png"))
        print("screenshots written to \(dir.path)")
    }
}

// MARK: - Frame

private struct ScreenshotFrame: View {
    let scene: Scene

    var body: some View {
        GeometryReader { geo in
            let s = geo.size
            ZStack {
                LinearGradient(colors: scene.bg, startPoint: .topLeading, endPoint: .bottomTrailing)
                Atmosphere(tint: scene.ink).opacity(0.5)

                VStack(spacing: 0) {
                    header(width: s.width)
                        .padding(.top, s.height * 0.055)
                        .padding(.horizontal, s.width * 0.085)
                    Spacer(minLength: 0)
                    body(size: s)
                    Spacer(minLength: 0)
                    Text("butterclock")
                        .font(.system(size: s.width * 0.026, weight: .heavy, design: .monospaced))
                        .tracking(5)
                        .foregroundStyle(scene.ink.opacity(0.35))
                        .padding(.bottom, s.height * 0.03)
                }
            }
            .frame(width: s.width, height: s.height)
        }
    }

    private func header(width: CGFloat) -> some View {
        VStack(alignment: .leading, spacing: width * 0.02) {
            Text(scene.headline)
                .font(.system(size: width * 0.082, weight: .heavy, design: .rounded))
                .foregroundStyle(scene.ink)
                .lineSpacing(width * 0.005)
                .fixedSize(horizontal: false, vertical: true)
            Text(scene.sub)
                .font(.system(size: width * 0.040, weight: .semibold, design: .rounded))
                .foregroundStyle(scene.ink.opacity(0.72))
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    @ViewBuilder private func body(size s: CGSize) -> some View {
        switch scene.kind {
        case .portrait(let face, let themeID, let time):
            PhoneMock(landscape: false) {
                GalleryMock(face: face, theme: face.theme(id: themeID), time: time)
            }
            .frame(width: s.width * 0.70)
            .shadow(color: .black.opacity(0.35), radius: 40, y: 26)
        case .stand(let face, let themeID, let time, let night):
            let theme = face.theme(id: themeID)
            VStack(spacing: s.height * 0.02) {
                ZStack {
                    RadialGradient(colors: [theme.digit.opacity(night ? 0.30 : 0.22), .clear],
                                   center: .center, startRadius: 0, endRadius: s.width * 0.6)
                        .frame(height: s.width * 0.62)
                        .blur(radius: 30)
                    PhoneMock(landscape: true) {
                        StandMock(face: face, theme: theme, time: time, night: night)
                    }
                    .frame(width: s.width * 0.93)
                    .shadow(color: .black.opacity(0.45), radius: 48, y: 28)
                }
                StandBase(tint: scene.ink).frame(width: s.width * 0.36, height: s.height * 0.055)
                FeatureStrip(ink: scene.ink, items: [
                    ("bolt.slash", "Stays awake"),
                    ("moon.stars", "Auto-dim"),
                    ("paintpalette", "Any face"),
                ])
                .padding(.top, s.height * 0.03)
                .padding(.horizontal, s.width * 0.06)
            }
        case .grid:
            VarietyGrid().frame(width: s.width * 0.84, height: s.height * 0.52)
        }
    }
}

// MARK: - Device mock

private struct PhoneMock<Content: View>: View {
    var landscape: Bool
    @ViewBuilder var content: Content

    var body: some View {
        GeometryReader { geo in
            let w = geo.size.width
            let screenAspect: CGFloat = 0.462 // 6.9" ratio
            let h = landscape ? w * screenAspect : w / screenAspect
            let bezel = w * (landscape ? 0.018 : 0.030)
            let radius = w * (landscape ? 0.055 : 0.115)

            ZStack {
                RoundedRectangle(cornerRadius: radius, style: .continuous)
                    .fill(Color.black)
                    .overlay(RoundedRectangle(cornerRadius: radius, style: .continuous)
                        .strokeBorder(Color(hex: "3A3A3E"), lineWidth: max(1, w * 0.004)))
                content
                    .clipShape(RoundedRectangle(cornerRadius: radius - bezel, style: .continuous))
                    .padding(bezel)
                DynamicIsland(landscape: landscape, hostWidth: w)
            }
            .frame(width: w, height: h)
            .frame(maxWidth: .infinity, maxHeight: .infinity)
        }
        .aspectRatio(landscape ? 1 / 0.462 : 0.462, contentMode: .fit)
    }
}

private struct DynamicIsland: View {
    var landscape: Bool
    var hostWidth: CGFloat
    var body: some View {
        let pill = RoundedRectangle(cornerRadius: 100, style: .continuous)
            .fill(Color.black)
            .frame(width: hostWidth * (landscape ? 0.12 : 0.26),
                   height: hostWidth * (landscape ? 0.055 : 0.075))
        Group {
            if landscape {
                HStack { pill; Spacer() }.padding(.leading, hostWidth * 0.03)
            } else {
                VStack { pill; Spacer() }.padding(.top, hostWidth * 0.035)
            }
        }
    }
}

// MARK: - Screen contents

private struct StatusBar: View {
    var ink: Color
    var body: some View {
        GeometryReader { geo in
            let w = geo.size.width
            HStack {
                Text("9:41").font(.system(size: w * 0.045, weight: .semibold))
                Spacer()
                HStack(spacing: w * 0.018) {
                    Image(systemName: "cellularbars")
                    Image(systemName: "wifi")
                    Image(systemName: "battery.75")
                }.font(.system(size: w * 0.040, weight: .semibold))
            }
            .foregroundStyle(ink)
            .padding(.horizontal, w * 0.06)
            .frame(height: w * 0.12)
        }
        .frame(height: 44)
    }
}

private struct GalleryMock: View {
    let face: ClockFace
    let theme: FaceTheme
    let time: ClockTime

    var body: some View {
        GeometryReader { geo in
            let w = geo.size.width, h = geo.size.height
            let ink: Color = theme.solidBackground.isLight ? Brand.ink : Brand.paper
            ZStack {
                theme.backgroundGradient
                Rectangle().fill(.ultraThinMaterial)
                Color(hex: "0B0B0C").opacity(0.02)
                VStack(spacing: h * 0.018) {
                    StatusBar(ink: ink).frame(height: w * 0.11)
                    HStack {
                        HStack(spacing: w * 0.02) {
                            IconMark().frame(width: w * 0.085, height: w * 0.085)
                            Text("Butterclock").font(.system(size: w * 0.062, weight: .heavy, design: .rounded))
                        }
                        Spacer()
                        Image(systemName: "slider.horizontal.3")
                            .font(.system(size: w * 0.05, weight: .semibold))
                            .frame(width: w * 0.12, height: w * 0.12)
                            .background(.ultraThinMaterial, in: Circle())
                    }
                    .foregroundStyle(ink)
                    .padding(.horizontal, w * 0.06)

                    ClockFaceView(face: face, theme: theme, time: time,
                                  config: ClockConfig(showLabel: true))
                        .clipShape(RoundedRectangle(cornerRadius: w * 0.07, style: .continuous))
                        .overlay(RoundedRectangle(cornerRadius: w * 0.07, style: .continuous)
                            .strokeBorder(.white.opacity(0.14), lineWidth: 1))
                        .padding(.horizontal, w * 0.06)
                        .frame(maxHeight: .infinity)

                    VStack(spacing: h * 0.004) {
                        Text(face.name).font(.system(size: w * 0.072, weight: .heavy, design: .rounded))
                        Text(face.blurb).font(.system(size: w * 0.040, weight: .medium))
                            .foregroundStyle(ink.opacity(0.6))
                    }
                    .foregroundStyle(ink)

                    HStack(spacing: w * 0.03) {
                        ForEach(Array(face.themes.prefix(5).enumerated()), id: \.offset) { idx, t in
                            ClockFaceView(face: face, theme: t, time: time,
                                          overrideGlyphs: [.digit(0), .digit(8)], showChrome: false)
                                .frame(width: w * 0.15, height: w * 0.10)
                                .clipShape(RoundedRectangle(cornerRadius: w * 0.025, style: .continuous))
                                .overlay(RoundedRectangle(cornerRadius: w * 0.025, style: .continuous)
                                    .strokeBorder(t.id == theme.id ? ink : .clear, lineWidth: w * 0.008))
                        }
                    }
                    .padding(.bottom, h * 0.02)
                }
                .padding(.vertical, h * 0.015)
            }
        }
    }
}

private struct StandMock: View {
    let face: ClockFace
    let theme: FaceTheme
    let time: ClockTime
    var night: Bool
    var body: some View {
        ZStack {
            ClockFaceView(face: face, theme: theme, time: time,
                          config: ClockConfig(showLabel: true))
            if night { Color.black.opacity(0.35) }
        }
    }
}

private struct VarietyGrid: View {
    private let faces = ClockFace.allCases
    var body: some View {
        GeometryReader { geo in
            let cols = 3
            let gap: CGFloat = geo.size.width * 0.03
            let tileW = (geo.size.width - gap * CGFloat(cols - 1)) / CGFloat(cols)
            let tileH = tileW * 0.72
            LazyVGrid(columns: Array(repeating: GridItem(.fixed(tileW), spacing: gap), count: cols),
                      spacing: gap) {
                ForEach(faces) { face in
                    ClockFaceView(face: face, theme: face.defaultTheme, time: .showcase,
                                  config: ClockConfig(showLabel: false))
                        .frame(width: tileW, height: tileH)
                        .clipShape(RoundedRectangle(cornerRadius: tileW * 0.10, style: .continuous))
                        .overlay(RoundedRectangle(cornerRadius: tileW * 0.10, style: .continuous)
                            .strokeBorder(.white.opacity(0.12), lineWidth: 1))
                        .shadow(color: .black.opacity(0.3), radius: 12, y: 6)
                }
            }
        }
    }
}

// MARK: - Bits

private struct IconMark: View {
    var body: some View {
        GeometryReader { geo in
            let s = min(geo.size.width, geo.size.height)
            RoundedRectangle(cornerRadius: s * 0.24, style: .continuous)
                .fill(Brand.butter)
                .overlay(Image(systemName: "clock.fill").font(.system(size: s * 0.5)).foregroundStyle(Brand.ink))
        }
    }
}

private struct StandBase: View {
    var tint: Color
    var body: some View {
        GeometryReader { geo in
            let w = geo.size.width, h = geo.size.height
            ZStack {
                Capsule().fill(tint.opacity(0.18)).frame(width: w, height: h * 0.4)
                    .offset(y: h * 0.2)
                RoundedRectangle(cornerRadius: h * 0.3)
                    .fill(tint.opacity(0.30))
                    .frame(width: w * 0.18, height: h * 0.7)
            }
        }
    }
}

private struct FeatureStrip: View {
    var ink: Color
    var items: [(String, String)]
    var body: some View {
        GeometryReader { geo in
            let w = geo.size.width
            HStack(spacing: 0) {
                ForEach(Array(items.enumerated()), id: \.offset) { _, item in
                    VStack(spacing: w * 0.02) {
                        Image(systemName: item.0)
                            .font(.system(size: w * 0.06, weight: .semibold))
                        Text(item.1)
                            .font(.system(size: w * 0.032, weight: .semibold, design: .rounded))
                    }
                    .foregroundStyle(ink.opacity(0.85))
                    .frame(maxWidth: .infinity)
                }
            }
        }
        .frame(height: 150)
    }
}

private struct Atmosphere: View {
    var tint: Color
    var body: some View {
        GeometryReader { geo in
            let s = geo.size
            ZStack {
                Circle().fill(tint.opacity(0.05))
                    .frame(width: s.width * 0.9).blur(radius: 60)
                    .offset(x: -s.width * 0.3, y: -s.height * 0.28)
                Circle().fill(tint.opacity(0.04))
                    .frame(width: s.width * 0.8).blur(radius: 70)
                    .offset(x: s.width * 0.35, y: s.height * 0.32)
            }
        }
    }
}

private struct ContactMontage: View {
    let scenes: [Scene]
    var body: some View {
        HStack(spacing: 10) {
            ForEach(Array(scenes.enumerated()), id: \.offset) { _, scene in
                ScreenshotFrame(scene: scene)
                    .frame(width: 300, height: 300 * 2868 / 1320)
            }
        }
        .padding(12)
        .background(Color(hex: "202024"))
    }
}
