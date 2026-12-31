//
//  StandModeView.swift
//  Yoonclock
//
//  Landscape desk/nightstand clock: the selected face fills the screen, the
//  display stays awake, and a tap reveals dim + face controls that auto-hide.
//

import SwiftUI

struct StandModeView: View {
    @Environment(ClockStore.self) private var store
    @Environment(\.scenePhase) private var scenePhase

    /// Set on an unfolded iPhone Duo, where rotating doesn't leave Stand Mode.
    var fold: Fold? = nil
    var onExit: (() -> Void)? = nil

    @State private var controlsShown = false
    @State private var hideTask: Task<Void, Never>?

    private var faces: [ClockFace] { ClockFace.allCases }

    var body: some View {
        @Bindable var store = store
        ZStack {
            store.currentTheme.backgroundGradient.ignoresSafeArea()

            if let fold, fold.isActive {
                // Half folded, the clock stands on one side and never bends.
                // Only the background crosses the fold, in one piece.
                FoldSplit(fold: fold) { clock(showBackground: false) } second: { Color.clear }
            } else {
                clock().ignoresSafeArea()
            }

            // Night / manual dim veil
            TimelineView(.periodic(from: .startOfMinute, by: 60)) { context in
                let dim = effectiveDim(at: context.date)
                Color.black.opacity(dim).ignoresSafeArea()
                    .animation(.smooth(duration: 0.6), value: dim)
            }
            .allowsHitTesting(false)

            if controlsShown { controlOverlay }
        }
        .contentShape(Rectangle())
        .onTapGesture { toggleControls() }
        .highPriorityGesture(
            DragGesture(minimumDistance: 40)
                .onEnded { value in
                    if abs(value.translation.width) > abs(value.translation.height) {
                        changeFace(forward: value.translation.width < 0)
                    }
                }
        )
        .onAppear {
            setAwake(true)
            // Shows the way out once, because rotating won't do it here.
            if onExit != nil { showControls() }
        }
        .onDisappear { setAwake(false) }
        .onChange(of: scenePhase) { _, phase in setAwake(phase == .active) }
        .statusBarHidden(true)
        .persistentSystemOverlays(.hidden)
    }

    private func clock(showBackground: Bool = true) -> some View {
        LiveFaceView(face: store.selectedFace, theme: store.currentTheme,
                     config: store.config, showBackground: showBackground)
            .id(store.selectedFaceID)
            .transition(.opacity.combined(with: .scale(scale: 0.97)))
    }

    // MARK: Controls

    private var controlOverlay: some View {
        @Bindable var store = store
        return VStack {
            HStack {
                // Off the date, which shares the corner on the taller Duo screen.
                if onExit != nil { Spacer() }
                Text(store.selectedFace.name)
                    .font(.system(size: 15, weight: .bold, design: .rounded))
                    .padding(.horizontal, 14).padding(.vertical, 8)
                    .glassChrome()
                Spacer()
                if let onExit {
                    Button {
                        Haptics.tap(); onExit()
                    } label: {
                        Label("Exit", systemImage: "xmark")
                            .font(.system(size: 15, weight: .semibold, design: .rounded))
                            .padding(.horizontal, 16)
                            .frame(minHeight: 44)
                            .glassChrome()
                    }
                    .buttonStyle(.plain)
                    .accessibilityLabel("Exit Stand Mode")
                } else {
                    Label("Rotate to exit", systemImage: "rotate.left")
                        .font(.system(size: 13, weight: .semibold, design: .rounded))
                        .padding(.horizontal, 14).padding(.vertical, 8)
                        .glassChrome()
                }
            }
            Spacer()
            HStack(spacing: 16) {
                circleButton("chevron.left") { changeFace(forward: false) }
                HStack(spacing: 10) {
                    Image(systemName: "sun.min")
                    Slider(value: Binding(get: { 1 - store.standDim },
                                          set: { store.standDim = 1 - $0 }), in: 0.15...1)
                    Image(systemName: "sun.max.fill")
                }
                .font(.system(size: 14, weight: .semibold))
                .padding(.horizontal, 16).padding(.vertical, 10)
                .glassChrome(in: Capsule())
                .frame(maxWidth: 340)
                circleButton("chevron.right") { changeFace(forward: true) }
            }
            .foregroundStyle(.primary)
        }
        .padding(22)
        .padding(.leading, controlsInset)
        .transition(.opacity)
        .foregroundStyle(.primary)
    }

    /// Half folded like a book, the controls go beside the clock, clear of the fold.
    private var controlsInset: CGFloat {
        guard let fold, fold.isActive, fold.isVertical else { return 0 }
        return fold.first + fold.gap
    }

    private func circleButton(_ system: String, _ action: @escaping () -> Void) -> some View {
        Button {
            Haptics.tap(); action(); scheduleHide()
        } label: {
            Image(systemName: system)
                .font(.system(size: 18, weight: .bold))
                .frame(width: 52, height: 52)
                .glassChrome(in: Circle())
        }
        .buttonStyle(.plain)
    }

    // MARK: Behaviour

    private func effectiveDim(at date: Date) -> Double {
        var dim = store.standDim
        if store.nightAutoDim {
            let hour = Calendar.current.component(.hour, from: date)
            if hour >= 22 || hour < 6 { dim = max(dim, 0.55) }
        }
        return min(dim, 0.9)
    }

    private func toggleControls() {
        Haptics.tap()
        if controlsShown {
            withAnimation(.spring(response: 0.35, dampingFraction: 0.8)) { controlsShown = false }
        } else {
            showControls()
        }
    }

    private func showControls() {
        withAnimation(.spring(response: 0.35, dampingFraction: 0.8)) { controlsShown = true }
        scheduleHide()
    }

    private func scheduleHide() {
        hideTask?.cancel()
        hideTask = Task {
            try? await Task.sleep(for: .seconds(4))
            if !Task.isCancelled {
                await MainActor.run {
                    withAnimation(.easeOut(duration: 0.3)) { controlsShown = false }
                }
            }
        }
    }

    private func changeFace(forward: Bool) {
        guard let idx = faces.firstIndex(of: store.selectedFace) else { return }
        let next = (idx + (forward ? 1 : faces.count - 1)) % faces.count
        Haptics.selection()
        withAnimation(.smooth(duration: 0.4)) { store.selectFace(faces[next]) }
    }

    private func setAwake(_ on: Bool) {
        UIApplication.shared.isIdleTimerDisabled = on
    }
}
