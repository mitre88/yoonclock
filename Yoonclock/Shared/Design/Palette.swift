//
//  Palette.swift
//  Yoonclock
//
//  Brand palette + a cross-platform Color(hex:) so the exact same tokens drive
//  the iOS app and the headless asset renderer. Nothing here touches UIKit/AppKit.
//

import SwiftUI

extension Color {
    /// Hex initialiser that works on every Apple platform. Accepts RRGGBB or RRGGBBAA.
    init(hex: String) {
        let raw = hex.trimmingCharacters(in: CharacterSet(charactersIn: "#")).uppercased()
        var value: UInt64 = 0
        Scanner(string: raw).scanHexInt64(&value)

        let r, g, b, a: Double
        switch raw.count {
        case 8:
            r = Double((value & 0xFF00_0000) >> 24) / 255
            g = Double((value & 0x00FF_0000) >> 16) / 255
            b = Double((value & 0x0000_FF00) >> 8) / 255
            a = Double(value & 0x0000_00FF) / 255
        default: // 6 (or malformed → treated as opaque)
            r = Double((value & 0xFF0000) >> 16) / 255
            g = Double((value & 0x00FF00) >> 8) / 255
            b = Double(value & 0x0000FF) / 255
            a = 1
        }
        self.init(.sRGB, red: r, green: g, blue: b, opacity: a)
    }
}

extension Color {
    /// Rough perceptual lightness — used to pick contrasting ink on any theme.
    var isLight: Bool {
        let c = resolvedComponents()
        let l = 0.299 * c.0 + 0.587 * c.1 + 0.114 * c.2
        return l > 0.6
    }
}

/// The house palette. The mark is a butter-yellow chip with an ink-black glyph —
/// the same DNA the pixel face is built on.
enum Brand {
    static let butter   = Color(hex: "F5E14B") // signature yellow
    static let butterHi = Color(hex: "FBF08A")
    static let lime     = Color(hex: "D7E85B")
    static let ink      = Color(hex: "121212") // near-black, warm
    static let ink2     = Color(hex: "1C1C1E")
    static let paper    = Color(hex: "F7F5EF") // warm off-white
    static let phosphor = Color(hex: "37F249") // CRT green
    static let ember    = Color(hex: "FF3B30") // alarm red
    static let neon     = Color(hex: "13E0F0") // cyan neon
    static let grape    = Color(hex: "7A5CFF")

    /// Chrome accent used for controls/links.
    static let accent   = Color(hex: "1C1C1E")
}
