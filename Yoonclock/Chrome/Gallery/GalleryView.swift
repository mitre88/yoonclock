//
//  GalleryView.swift
//  Yoonclock
//
//  Portrait home: browse the face gallery, switch themes, jump to Stand Mode.
//

import SwiftUI

struct GalleryView: View {
    @Environment(ClockStore.self) private var store
    @State private var showSettings = false

    private var faces: [ClockFace] { ClockFace.allCases }

    var body: some View {
        @Bindable var store = store
        ZStack {
            backdrop
            VStack(spacing: 0) {
                header
                carousel
                caption
                themeTray
                footerHint
            }
        }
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

    // MARK: Pieces

    private var backdrop: some View {
        ZStack {
            store.currentTheme.backgroundGradient
            Rectangle().fill(.ultraThinMaterial)
            LinearGradient(colors: [.clear, Color(.systemBackground).opacity(0.6)],
                           startPoint: .top, endPoint: .bottom)
        }
        .ignoresSafeArea()
        .animation(.smooth(duration: 0.6), value: store.selectedFaceID)
    }

    private var header: some View {
        HStack {
            HStack(spacing: 8) {
                MarkView().frame(width: 30, height: 30)
                Text("Butterclock")
                    .font(.system(size: 22, weight: .heavy, design: .rounded))
            }
            Spacer()
            Button {
                Haptics.tap(); showSettings = true
            } label: {
                Image(systemName: "slider.horizontal.3")
                    .font(.system(size: 17, weight: .semibold))
                    .frame(width: 44, height: 44)
                    .glassChrome(in: Circle())
            }
            .buttonStyle(.plain)
            .accessibilityLabel("Settings")
        }
        .padding(.horizontal, 20)
        .padding(.top, 8)
        .padding(.bottom, 6)
    }

    private var carousel: some View {
        @Bindable var store = store
        return TabView(selection: Binding(
            get: { store.selectedFaceID },
            set: { newValue in
                if newValue != store.selectedFaceID { Haptics.selection() }
                store.selectedFaceID = newValue
            })
        ) {
            ForEach(faces) { face in
                LiveFaceView(face: face, theme: store.theme(for: face), config: store.config)
                    .clipShape(RoundedRectangle(cornerRadius: 30, style: .continuous))
                    .overlay(RoundedRectangle(cornerRadius: 30, style: .continuous)
                        .strokeBorder(.white.opacity(0.14), lineWidth: 1))
                    .shadow(color: .black.opacity(0.28), radius: 26, y: 14)
                    .padding(.horizontal, 26)
                    .padding(.vertical, 10)
                    .tag(face.rawValue)
            }
        }
        .tabViewStyle(.page(indexDisplayMode: .never))
        .frame(maxHeight: .infinity)
    }

    private var caption: some View {
        VStack(spacing: 4) {
            Text(store.selectedFace.name)
                .font(.system(size: 26, weight: .heavy, design: .rounded))
                .contentTransition(.numericText())
            Text(store.selectedFace.blurb)
                .font(.system(size: 14, weight: .medium))
                .foregroundStyle(.secondary)
        }
        .animation(.smooth(duration: 0.35), value: store.selectedFaceID)
        .padding(.top, 2)
    }

    private var themeTray: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 12) {
                ForEach(store.selectedFace.themes) { theme in
                    ThemeChip(face: store.selectedFace, theme: theme,
                              isSelected: store.currentTheme.id == theme.id) {
                        Haptics.tap()
                        withAnimation(.spring(response: 0.4, dampingFraction: 0.75)) {
                            store.selectTheme(theme, for: store.selectedFace)
                        }
                    }
                }
            }
            .padding(.horizontal, 20)
            .padding(.vertical, 12)
        }
        .glassGroup()
    }

    private var footerHint: some View {
        Label("Rotate for Stand Mode", systemImage: "rotate.right")
            .font(.system(size: 13, weight: .semibold, design: .rounded))
            .foregroundStyle(.secondary)
            .padding(.bottom, 14)
    }
}
