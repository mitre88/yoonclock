//
//  ClockStore.swift
//  Yoonclock
//
//  Single source of app state: the chosen face, the theme picked per face, the
//  display options and the stand preferences. Persisted to UserDefaults.
//

import SwiftUI
import Observation

@MainActor
@Observable
final class ClockStore {
    var selectedFaceID: String = ClockFace.pixel.rawValue { didSet { persist() } }
    var themeByFace: [String: String] = [:] { didSet { persist() } }
    var config = ClockConfig() { didSet { persist() } }
    var didOnboard = false { didSet { persist() } }
    var nightAutoDim = true { didSet { persist() } }
    var standDim: Double = 0.0 { didSet { persist() } }
    var hapticsEnabled = true { didSet { persist() } }

    @ObservationIgnored private var hydrating = false
    @ObservationIgnored private let key = "yoonclock.state.v1"

    init() {
        hydrate()
        applyScreenshotConfigurationIfNeeded()
    }

    // MARK: Derived

    var selectedFace: ClockFace { ClockFace(rawValue: selectedFaceID) ?? .pixel }
    var currentTheme: FaceTheme { theme(for: selectedFace) }

    func theme(for face: ClockFace) -> FaceTheme {
        face.theme(id: themeByFace[face.id] ?? face.defaultTheme.id)
    }

    func selectFace(_ face: ClockFace) {
        selectedFaceID = face.rawValue
    }

    func selectTheme(_ theme: FaceTheme, for face: ClockFace) {
        themeByFace[face.id] = theme.id
    }

    // MARK: Persistence

    private struct Snapshot: Codable {
        var selectedFaceID: String
        var themeByFace: [String: String]
        var twentyFourHour: Bool
        var showSeconds: Bool
        var showDate: Bool
        var showLabel: Bool
        var padHour: Bool
        var didOnboard: Bool
        var nightAutoDim: Bool
        var standDim: Double
        var hapticsEnabled: Bool
    }

    private func persist() {
        guard !hydrating else { return }
        let snap = Snapshot(
            selectedFaceID: selectedFaceID, themeByFace: themeByFace,
            twentyFourHour: config.twentyFourHour, showSeconds: config.showSeconds,
            showDate: config.showDate, showLabel: config.showLabel, padHour: config.padHour,
            didOnboard: didOnboard, nightAutoDim: nightAutoDim,
            standDim: standDim, hapticsEnabled: hapticsEnabled)
        if let data = try? JSONEncoder().encode(snap) {
            UserDefaults.standard.set(data, forKey: key)
        }
    }

    private func hydrate() {
        hydrating = true
        defer { hydrating = false }
        guard let data = UserDefaults.standard.data(forKey: key),
              let snap = try? JSONDecoder().decode(Snapshot.self, from: data) else { return }
        selectedFaceID = snap.selectedFaceID
        themeByFace = snap.themeByFace
        config = ClockConfig(twentyFourHour: snap.twentyFourHour, showSeconds: snap.showSeconds,
                             showDate: snap.showDate, showLabel: snap.showLabel, padHour: snap.padHour)
        didOnboard = snap.didOnboard
        nightAutoDim = snap.nightAutoDim
        standDim = snap.standDim
        hapticsEnabled = snap.hapticsEnabled
    }

    private func applyScreenshotConfigurationIfNeeded() {
#if DEBUG
        guard let screenshot = ScreenshotMode.configuration else { return }
        hydrating = true
        selectedFaceID = screenshot.face.rawValue
        themeByFace[screenshot.face.id] = screenshot.themeID
        config = screenshot.clockConfig
        didOnboard = true
        nightAutoDim = false
        standDim = 0
        hapticsEnabled = false
        hydrating = false
#endif
    }
}
