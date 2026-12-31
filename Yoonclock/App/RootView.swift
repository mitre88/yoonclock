//
//  RootView.swift
//  Yoonclock
//
//  Gates the launch flow (splash → first-run onboarding → main) and swaps
//  between the portrait gallery and landscape Stand Mode by geometry.
//

import SwiftUI

struct RootView: View {
    @Environment(ClockStore.self) private var store

    private enum Phase { case splash, onboarding, main }
    @State private var phase: Phase = .splash

    init() {
#if DEBUG
        if ScreenshotMode.isEnabled {
            _phase = State(initialValue: .main)
        }
#endif
    }

    var body: some View {
        ZStack {
            switch phase {
            case .splash:
                SplashView {
                    phase = store.didOnboard ? .main : .onboarding
                }
                .transition(.opacity)
            case .onboarding:
                OnboardingView { withAnimation(.smooth) { phase = .main } }
                    .transition(.opacity)
            case .main:
                MainSurface()
                    .transition(.opacity.combined(with: .scale(scale: 1.02)))
            }
        }
        .animation(.smooth(duration: 0.4), value: phase)
        .onAppear { Haptics.enabled = store.hapticsEnabled }
    }
}

/// Portrait ↔ landscape switch. Landscape (wider than tall) is Stand Mode.
/// Unfolded, iPhone Duo is usually wider than tall, so there Stand Mode is a
/// choice: rotating would leave the gallery and its settings out of reach.
struct MainSurface: View {
    @State private var isStanding = ScreenshotMode.state == "stand"
    /// Kept here so folding or turning the device leaves Settings open.
    @State private var showSettings = false

    var body: some View {
        GeometryReader { geo in
            if let fold = geo.fold {
                if isStanding {
                    StandModeView(fold: fold) { isStanding = false }
                        .transition(.opacity)
                } else {
                    GalleryView(showSettings: $showSettings, fold: fold) { isStanding = true }
                        .transition(.opacity)
                }
            } else if geo.size.width > geo.size.height {
                StandModeView()
                    .transition(.opacity)
            } else {
                GalleryView(showSettings: $showSettings)
                    .transition(.opacity)
            }
        }
        .animation(.smooth(duration: 0.35), value: isStanding)
        .sheet(isPresented: $showSettings) {
            SettingsView().presentationDragIndicator(.visible)
        }
        .onAppear {
#if DEBUG
            if ScreenshotMode.configuration?.presentsSettings == true {
                showSettings = true
            }
#endif
        }
    }
}
