//
//  GalleryView.swift
//  Yoonclock
//
//  Portrait home: browse the face gallery, switch themes, jump to Stand Mode.
//  On an unfolded iPhone Duo the clock and its choices sit side by side.
//

import SwiftUI

struct GalleryView: View {
    @Environment(ClockStore.self) private var store
    @State private var showSettings = false

    var fold: Fold? = nil
    var onStand: (() -> Void)? = nil

    private var faces: [ClockFace] { ClockFace.allCases }

    var body: some View {
        @Bindable var store = store
        ZStack {
            backdrop
            if let fold, fold.splits {
                FoldSplit(fold: fold) {
                    carousel
                } second: {
                    VStack(spacing: 0) {
                        header
                        Spacer(minLength: 0)
                        caption
                        choices(for: fold)
                        Spacer(minLength: 0)
                        standControl
                    }
                }
            } else {
                VStack(spacing: 0) {
                    header
                    carousel
                    caption
                    themeTray
                    standControl
                }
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
                    // The pager clips to its page, so the shadow has to fade out inside this padding.
                    .shadow(color: .black.opacity(0.26), radius: 11, y: 6)
                    .padding(.horizontal, 26)
                    .padding(.top, 10)
                    .padding(.bottom, 28)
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

    private var themeChips: some View {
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

    private var themeTray: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 12) { themeChips }
            .padding(.horizontal, 20)
            .padding(.vertical, 12)
        }
        .glassGroup()
    }

    /// Side by side in the wide, short pane under a horizontal fold; stacked beside a vertical one.
    private func choices(for fold: Fold) -> some View {
        let layout = fold.isVertical
            ? AnyLayout(VStackLayout(spacing: 0))
            : AnyLayout(HStackLayout(alignment: .top, spacing: 28))
        return layout {
            VStack(spacing: 0) {
                paneLabel("Faces")
                faceGrid
            }
            VStack(spacing: 0) {
                paneLabel("Colours")
                LazyVGrid(columns: [GridItem(.adaptive(minimum: 66), spacing: 10)], spacing: 10) { themeChips }
                    .frame(maxWidth: 300)
            }
        }
        .padding(.horizontal, 20)
    }

    /// Every face at a glance, only where a second pane has room for it.
    private var faceGrid: some View {
        LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 10), count: 3), spacing: 10) {
            ForEach(faces) { face in
                ThemeChip(face: face, theme: store.theme(for: face), title: face.name,
                          isSelected: store.selectedFace == face) {
                    Haptics.selection()
                    withAnimation(.smooth(duration: 0.35)) { store.selectFace(face) }
                }
            }
        }
        .frame(maxWidth: 300)
    }

    private func paneLabel(_ title: String) -> some View {
        Text(title)
            .font(.system(size: 13, weight: .semibold, design: .rounded))
            .foregroundStyle(.secondary)
            .frame(maxWidth: 300, alignment: .leading)
            .padding(.top, 18)
            .padding(.bottom, 8)
            .accessibilityAddTraits(.isHeader)
    }

    @ViewBuilder private var standControl: some View {
        if let onStand {
            Button {
                Haptics.tap(); onStand()
            } label: {
                Label("Stand Mode", systemImage: "arrow.up.left.and.arrow.down.right")
                    .font(.system(size: 16, weight: .semibold, design: .rounded))
                    .padding(.horizontal, 22)
                    .frame(minHeight: 48)
                    .glassChrome()
            }
            .buttonStyle(.plain)
            .padding(.bottom, 14)
        } else {
            Label("Rotate for Stand Mode", systemImage: "rotate.right")
                .font(.system(size: 13, weight: .semibold, design: .rounded))
                .foregroundStyle(.secondary)
                .padding(.bottom, 14)
        }
    }
}
