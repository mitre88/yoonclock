//
//  OnboardingView.swift
//  Yoonclock
//
//  First-run welcome: three benefit pages, each illustrated with a real live
//  face so the value is shown, not told.
//

import SwiftUI

struct OnboardingView: View {
    @Environment(ClockStore.self) private var store
    var onDone: () -> Void

    @State private var page = 0

    private struct Page: Identifiable {
        let id = UUID()
        let face: ClockFace
        let themeID: String
        let title: String
        let body: String
        /// iPhone Duo opens Stand Mode with a button when unfolded, not by turning it.
        var foldBody: String? = nil
    }

    private let pages: [Page] = [
        .init(face: .pixel, themeID: "butter", title: "Pick a face you love",
              body: "A gallery of hand-crafted retro clocks — pixel, LCD, flip, neon and more."),
        .init(face: .neon, themeID: "miami", title: "Make it yours",
              body: "Every face comes in a set of colour themes. Tap a chip and watch it change."),
        .init(face: .minimal, themeID: "graphite", title: "Turn on Stand Mode",
              body: "Rotate to landscape and Butterclock fills the screen and stays awake — a desk clock in seconds.",
              foldBody: "Tap Stand Mode and Butterclock fills the screen and stays awake — a desk clock in seconds."),
    ]

    var body: some View {
        ZStack {
            store.theme(for: pages[page].face).backgroundGradient
                .ignoresSafeArea()
                .animation(.smooth(duration: 0.5), value: page)

            GeometryReader { geo in
                if let fold = geo.fold, fold.splits {
                    FoldSplit(fold: fold) {
                        // Leaves room for the shadow, which the pager would cut off.
                        pager { facePreview(for: $0).padding(.vertical, 40) }
                    } second: {
                        VStack(spacing: 0) {
                            Spacer()
                            copy(for: pages[page], hasFold: true)
                            Spacer()
                            controls
                        }
                    }
                } else {
                    VStack(spacing: 0) {
                        pager { p in
                            VStack(spacing: 34) {
                                Spacer(minLength: 20)
                                facePreview(for: p)
                                copy(for: p, hasFold: geo.fold != nil)
                                Spacer()
                            }
                        }
                        controls
                    }
                }
            }
        }
    }

    private func pager<Content: View>(@ViewBuilder _ content: @escaping (Page) -> Content) -> some View {
        TabView(selection: $page) {
            ForEach(Array(pages.enumerated()), id: \.offset) { idx, p in
                content(p).tag(idx)
            }
        }
        .tabViewStyle(.page(indexDisplayMode: .never))
    }

    private func facePreview(for p: Page) -> some View {
        ClockFaceView(face: p.face, theme: p.face.theme(id: p.themeID),
                      time: .showcase, config: ClockConfig(showLabel: true))
            .aspectRatio(1.55, contentMode: .fit)
            .clipShape(RoundedRectangle(cornerRadius: 26, style: .continuous))
            .overlay(RoundedRectangle(cornerRadius: 26, style: .continuous)
                .strokeBorder(.white.opacity(0.12), lineWidth: 1))
            .shadow(color: .black.opacity(0.25), radius: 24, y: 12)
            .padding(.horizontal, 28)
    }

    private func copy(for p: Page, hasFold: Bool) -> some View {
        VStack(spacing: 12) {
            Text(p.title)
                .font(.system(size: 27, weight: .heavy, design: .rounded))
                .multilineTextAlignment(.center)
            Text(hasFold ? p.foldBody ?? p.body : p.body)
                .font(.system(size: 16, weight: .medium))
                .multilineTextAlignment(.center)
                .foregroundStyle(.secondary)
                .padding(.horizontal, 34)
        }
        .foregroundStyle(contrastInk(for: p.face, id: p.themeID))
    }

    @ViewBuilder private var controls: some View {
        PageDots(count: pages.count, index: page)
            .padding(.bottom, 20)

        Button(action: advance) {
            Text(page == pages.count - 1 ? "Get Started" : "Continue")
                .font(.system(size: 17, weight: .bold))
                .frame(maxWidth: .infinity)
                .frame(height: 54)
        }
        .buttonStyle(.plain)
        .foregroundStyle(Brand.paper)
        .background(Brand.ink, in: Capsule())
        .padding(.horizontal, 28)
        .padding(.bottom, 16)

        Button("Skip", action: finish)
            .font(.system(size: 15, weight: .semibold))
            .foregroundStyle(.secondary)
            .padding(.bottom, 12)
    }

    private func contrastInk(for face: ClockFace, id: String) -> Color {
        let bg = face.theme(id: id).solidBackground
        return bg.isLight ? Brand.ink : Brand.paper
    }

    private func advance() {
        Haptics.tap()
        if page < pages.count - 1 {
            withAnimation(.spring(response: 0.45, dampingFraction: 0.8)) { page += 1 }
        } else {
            finish()
        }
    }

    private func finish() {
        Haptics.success()
        store.didOnboard = true
        onDone()
    }
}

struct PageDots: View {
    let count: Int
    let index: Int
    var body: some View {
        HStack(spacing: 8) {
            ForEach(0..<count, id: \.self) { i in
                Capsule()
                    .fill(i == index ? Brand.ink : Brand.ink.opacity(0.25))
                    .frame(width: i == index ? 22 : 8, height: 8)
                    .animation(.spring(response: 0.35, dampingFraction: 0.7), value: index)
            }
        }
    }
}

