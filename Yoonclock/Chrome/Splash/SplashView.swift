//
//  SplashView.swift
//  Yoonclock
//
//  Animated brand open: the butter chip mark snaps in, the wordmark reveals.
//

import SwiftUI

struct SplashView: View {
    var onFinished: () -> Void

    @State private var markIn = false
    @State private var wordIn = false
    @State private var glassUp = false

    var body: some View {
        ZStack {
            LinearGradient(colors: [Brand.butter, Brand.butterHi],
                           startPoint: .topLeading, endPoint: .bottomTrailing)
                .ignoresSafeArea()

            VStack(spacing: 22) {
                MarkView()
                    .frame(width: 128, height: 128)
                    .scaleEffect(markIn ? 1 : 0.4)
                    .rotationEffect(.degrees(markIn ? 0 : -12))
                    .opacity(markIn ? 1 : 0)

                Text("Butterclock")
                    .font(.system(size: 40, weight: .heavy, design: .rounded))
                    .foregroundStyle(Brand.ink)
                    .opacity(wordIn ? 1 : 0)
                    .offset(y: wordIn ? 0 : 14)

                Text("AESTHETIC CLOCK FACES")
                    .font(.system(size: 12, weight: .bold, design: .monospaced))
                    .tracking(4)
                    .foregroundStyle(Brand.ink.opacity(0.55))
                    .opacity(wordIn ? 1 : 0)
            }
        }
        .task {
            withAnimation(.spring(response: 0.55, dampingFraction: 0.62)) { markIn = true }
            withAnimation(.smooth(duration: 0.5).delay(0.22)) { wordIn = true }
            try? await Task.sleep(for: .milliseconds(1500))
            withAnimation(.easeIn(duration: 0.35)) { glassUp = true }
            try? await Task.sleep(for: .milliseconds(360))
            onFinished()
        }
        .opacity(glassUp ? 0 : 1)
    }
}

/// The app mark: butter chip with an ink pixel glyph — same DNA as the icon.
struct MarkView: View {
    var body: some View {
        GeometryReader { geo in
            let s = min(geo.size.width, geo.size.height)
            ZStack {
                RoundedRectangle(cornerRadius: s * 0.24, style: .continuous)
                    .fill(Brand.butter)
                    .overlay(
                        RoundedRectangle(cornerRadius: s * 0.24, style: .continuous)
                            .strokeBorder(Brand.ink.opacity(0.9), lineWidth: s * 0.05)
                    )
                PixelClockView(glyphs: [.digit(1), .digit(2)],
                               theme: FaceTheme(id: "m", name: "m", background: [Brand.butter],
                                                digit: Brand.ink, shade: Color(hex: "B7A733"),
                                                accent: Brand.ember, label: nil),
                               style: .extruded, pixelGap: 0.12)
                    .padding(s * 0.20)
            }
            .frame(width: s, height: s)
        }
    }
}
