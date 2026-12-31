//
//  ClockFaceView.swift
//  Yoonclock
//
//  The single view that renders any face + theme + time at any size. Used by the
//  gallery, the stand, the selector chips and the headless asset renderer.
//

import SwiftUI

struct ClockFaceView: View {
    let face: ClockFace
    let theme: FaceTheme
    let time: ClockTime
    var config: ClockConfig = ClockConfig()
    /// When set (e.g. a tiny chip) draw exactly these glyphs and hide chrome.
    var overrideGlyphs: [ClockGlyph]? = nil
    var showChrome: Bool = true
    /// Off when the enclosing view already paints the background edge to edge.
    /// Also drops the textures, whose edges would show against it.
    var showBackground: Bool = true

    private var glyphs: [ClockGlyph] {
        if let overrideGlyphs { return overrideGlyphs }
        return time.glyphs(config: config, includeSeconds: config.showSeconds)
    }

    var body: some View {
        GeometryReader { geo in
            let s = geo.size
            ZStack {
                if showBackground {
                    theme.backgroundGradient.ignoresSafeArea()
                    backgroundTexture(size: s)
                }

                numerals
                    .padding(.horizontal, s.width * 0.06)
                    .padding(.top, s.height * (showChrome && config.showDate ? 0.12 : 0.07))
                    .padding(.bottom, s.height * (showChrome && hasLabel ? 0.15 : 0.07))

                if showBackground { foregroundTexture(size: s) }

                if showChrome { chrome(size: s) }
            }
            .frame(width: s.width, height: s.height)
        }
        .clipped()
    }

    // MARK: Numerals

    @ViewBuilder private var numerals: some View {
        switch face {
        case .pixel:
            PixelClockView(glyphs: glyphs, theme: theme, style: .extruded, pixelGap: 0.12)
        case .arcade:
            PixelClockView(glyphs: glyphs, theme: theme, style: .voxel, pixelGap: 0.10)
        case .terminal:
            PixelClockView(glyphs: glyphs, theme: theme, style: .flat, pixelGap: 0.22, glow: true)
        case .lcd:
            SevenSegmentView(glyphs: glyphs, theme: theme, style: .lcd, slant: 0.07, showGhost: true)
        case .alarm:
            SevenSegmentView(glyphs: glyphs, theme: theme, style: .led, slant: 0.05, showGhost: true)
        case .neon:
            SevenSegmentView(glyphs: glyphs, theme: theme, style: .neon, slant: 0.02, showGhost: false)
        case .minimal:
            VectorClockView(glyphs: glyphs, theme: theme, style: .minimal)
        case .flip:
            VectorClockView(glyphs: glyphs, theme: theme, style: .flip)
        case .varsity:
            VectorClockView(glyphs: glyphs, theme: theme, style: .varsity)
        }
    }

    // MARK: Texture

    @ViewBuilder private func backgroundTexture(size: CGSize) -> some View {
        switch face {
        case .neon, .arcade:
            RadialGradient(colors: [.white.opacity(0.06), .clear],
                           center: .center, startRadius: 0, endRadius: size.width * 0.7)
        case .lcd:
            LinearGradient(colors: [.white.opacity(0.04), .clear, .black.opacity(0.10)],
                           startPoint: .top, endPoint: .bottom)
        default:
            Color.clear
        }
    }

    @ViewBuilder private func foregroundTexture(size: CGSize) -> some View {
        switch face {
        case .terminal:
            Scanlines(spacing: max(2, size.height / 160))
                .fill(Color.black.opacity(0.22))
                .blendMode(.multiply)
                .allowsHitTesting(false)
            RadialGradient(colors: [.clear, .black.opacity(0.35)],
                           center: .center, startRadius: size.width * 0.3, endRadius: size.width * 0.85)
                .allowsHitTesting(false)
        case .neon:
            RadialGradient(colors: [.clear, .black.opacity(0.45)],
                           center: .center, startRadius: size.width * 0.25, endRadius: size.width * 0.8)
                .allowsHitTesting(false)
        default:
            Color.clear
        }
    }

    // MARK: Chrome (label / date / meridiem)

    private var hasLabel: Bool { config.showLabel && (theme.label != nil) }

    @ViewBuilder private func chrome(size: CGSize) -> some View {
        VStack(spacing: 0) {
            HStack(alignment: .top) {
                if config.showDate {
                    Text(dateString)
                        .font(labelFont(size: size, scale: 0.030))
                        .tracking(1.5)
                        .foregroundStyle(theme.digit.opacity(0.85))
                }
                Spacer()
                if !config.twentyFourHour {
                    Text(time.isPM ? "PM" : "AM")
                        .font(labelFont(size: size, scale: 0.028))
                        .tracking(2)
                        .foregroundStyle(theme.accent.opacity(0.9))
                }
            }
            Spacer()
            if hasLabel, let label = theme.label {
                Text(label)
                    .font(labelFont(size: size, scale: 0.036))
                    .tracking(labelTracking)
                    .foregroundStyle(theme.digit.opacity(0.9))
                    .lineLimit(1)
                    .minimumScaleFactor(0.5)
            }
        }
        .padding(.horizontal, size.width * 0.07)
        .padding(.vertical, size.height * 0.05)
        .allowsHitTesting(false)
    }

    private var dateString: String {
        let f = DateFormatter()
        f.dateFormat = "EEE d MMM"
        var comps = DateComponents()
        comps.hour = time.hour; comps.minute = time.minute
        let referenceDate = ScreenshotMode.fixedDate ?? Date()
        let now = Calendar.current.date(bySettingHour: time.hour, minute: time.minute, second: 0,
                                        of: referenceDate) ?? referenceDate
        return f.string(from: now).uppercased()
    }

    private var labelTracking: CGFloat {
        switch face {
        case .pixel, .arcade, .terminal: return 3
        case .varsity: return 2
        default: return 2.5
        }
    }

    private func labelFont(size: CGSize, scale: CGFloat) -> Font {
        let s = size.height * scale
        switch face {
        case .pixel, .arcade, .terminal, .lcd, .alarm, .neon:
            return .system(size: s, weight: .heavy, design: .monospaced)
        case .varsity:
            return .system(size: s, weight: .black, design: .serif)
        case .minimal, .flip:
            return .system(size: s, weight: .semibold, design: .rounded)
        }
    }
}

/// Horizontal CRT scanlines.
struct Scanlines: Shape {
    var spacing: CGFloat
    func path(in rect: CGRect) -> Path {
        var p = Path()
        var y = rect.minY
        while y < rect.maxY {
            p.addRect(CGRect(x: rect.minX, y: y, width: rect.width, height: max(1, spacing * 0.45)))
            y += spacing
        }
        return p
    }
}
