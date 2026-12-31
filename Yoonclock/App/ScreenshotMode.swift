//
//  ScreenshotMode.swift
//  Yoonclock
//
//  Deterministic launch states used only by real Simulator screenshot capture.
//

import Foundation

enum ScreenshotMode {
    struct Configuration {
        let face: ClockFace
        let themeID: String
        let clockConfig: ClockConfig
        let presentsSettings: Bool
    }

#if DEBUG
    private static let arguments = ProcessInfo.processInfo.arguments

    static let state: String? = value(after: "--screenshot-state")
    static let isEnabled = state != nil

    static let fixedDate: Date? = {
        guard let rawValue = value(after: "--screenshot-timestamp"),
              let timestamp = TimeInterval(rawValue) else {
            return nil
        }
        return Date(timeIntervalSince1970: timestamp)
    }()

    static var configuration: Configuration? {
        switch state {
        case "butter-gallery":
            return Configuration(
                face: .pixel,
                themeID: "butter",
                clockConfig: ClockConfig(showLabel: true),
                presentsSettings: false
            )
        case "arcade-gallery":
            return Configuration(
                face: .arcade,
                themeID: "coin",
                clockConfig: ClockConfig(showLabel: true),
                presentsSettings: false
            )
        case "neon-gallery":
            return Configuration(
                face: .neon,
                themeID: "miami",
                clockConfig: ClockConfig(showLabel: true),
                presentsSettings: false
            )
        case "stand":
            return Configuration(
                face: .flip,
                themeID: "cream",
                clockConfig: ClockConfig(showDate: true, showLabel: false),
                presentsSettings: false
            )
        case "flip-gallery":
            return Configuration(
                face: .flip,
                themeID: "cream",
                clockConfig: ClockConfig(showDate: true, showLabel: false),
                presentsSettings: false
            )
        case "bedside-gallery":
            return Configuration(
                face: .alarm,
                themeID: "ruby",
                clockConfig: ClockConfig(
                    twentyFourHour: false,
                    showSeconds: true,
                    showDate: true,
                    showLabel: true,
                    padHour: false
                ),
                presentsSettings: false
            )
        case "settings":
            return Configuration(
                face: .neon,
                themeID: "miami",
                clockConfig: ClockConfig(showSeconds: true, showDate: true, showLabel: true),
                presentsSettings: true
            )
        default:
            return nil
        }
    }

    private static func value(after flag: String) -> String? {
        guard let index = arguments.firstIndex(of: flag),
              arguments.indices.contains(index + 1) else {
            return nil
        }
        return arguments[index + 1]
    }
#else
    static let state: String? = nil
    static let isEnabled = false
    static let fixedDate: Date? = nil
    static let configuration: Configuration? = nil
#endif
}
