//
//  ClockFace.swift
//  Yoonclock
//
//  The catalogue of clock faces and their colour themes. This is the single
//  source of truth the gallery, the stand, the chip row and the asset renderer
//  all read from.
//

import SwiftUI

// MARK: - Display options

struct ClockConfig: Equatable, Sendable {
    var twentyFourHour: Bool = true
    var showSeconds: Bool = false
    var showDate: Bool = false
    var showLabel: Bool = true
    /// Pad the hour with a leading zero (07 vs 7). Off feels friendlier in 12h.
    var padHour: Bool = true
}

// MARK: - Theme

/// How a face's selector chip is drawn in the gallery.
struct FaceTheme: Identifiable, Equatable, Sendable {
    var id: String
    var name: String
    /// One colour = solid fill, two = top→bottom gradient.
    var background: [Color]
    var digit: Color
    /// Extrusion side / outline / ghost-segment colour depending on the face.
    var shade: Color
    /// Colon, glow, highlight.
    var accent: Color
    var label: String?

    var backgroundGradient: LinearGradient {
        LinearGradient(colors: background.count == 1 ? [background[0], background[0]] : background,
                       startPoint: .top, endPoint: .bottom)
    }
    var solidBackground: Color { background.first ?? .black }
}

// MARK: - Faces

enum ClockFace: String, CaseIterable, Identifiable, Sendable {
    case pixel, arcade, terminal      // pixel-font engine
    case lcd, alarm, neon             // seven-segment engine
    case minimal, flip, varsity       // vector-numeral engine

    var id: String { rawValue }

    var name: String {
        switch self {
        case .pixel:    return "Butter"
        case .arcade:   return "Arcade"
        case .terminal: return "Terminal"
        case .lcd:      return "LCD"
        case .alarm:    return "Bedside"
        case .neon:     return "Neon"
        case .minimal:  return "Minimal"
        case .flip:     return "Flip"
        case .varsity:  return "Varsity"
        }
    }

    /// One-line description shown under the face name in the gallery.
    var blurb: String {
        switch self {
        case .pixel:    return "Chunky extruded pixels"
        case .arcade:   return "Stacked voxel cubes"
        case .terminal: return "Phosphor dot-matrix CRT"
        case .lcd:      return "Classic liquid-crystal"
        case .alarm:    return "Red LED nightstand"
        case .neon:     return "Glowing tube glass"
        case .minimal:  return "Hairline geometry"
        case .flip:     return "Mechanical split-flap"
        case .varsity:  return "Stadium jersey slab"
        }
    }

    var themes: [FaceTheme] { FaceCatalog.themes(for: self) }
    var defaultTheme: FaceTheme { themes[0] }
    func theme(id: String) -> FaceTheme { themes.first { $0.id == id } ?? defaultTheme }
}

// MARK: - Catalogue

enum FaceCatalog {
    static func themes(for face: ClockFace) -> [FaceTheme] {
        switch face {
        case .pixel:    return pixel
        case .arcade:   return arcade
        case .terminal: return terminal
        case .lcd:      return lcd
        case .alarm:    return alarm
        case .neon:     return neon
        case .minimal:  return minimal
        case .flip:     return flip
        case .varsity:  return varsity
        }
    }

    // Signature butter pixel — matches the "I LIKE BUTTER" hero.
    static let pixel: [FaceTheme] = [
        FaceTheme(id: "butter", name: "Butter", background: [Brand.butter], digit: Brand.ink,
                  shade: Color(hex: "B7A733"), accent: Brand.ember, label: "I LIKE BUTTER"),
        FaceTheme(id: "bubblegum", name: "Bubblegum", background: [Color(hex: "FF7DB4")], digit: Color(hex: "2B0F1E"),
                  shade: Color(hex: "C24E85"), accent: Color(hex: "FFE24B"), label: "SWEET"),
        FaceTheme(id: "mint", name: "Mint", background: [Color(hex: "9BE7C4")], digit: Color(hex: "0E2A1F"),
                  shade: Color(hex: "5FB392"), accent: Color(hex: "FF6F59"), label: "FRESH"),
        FaceTheme(id: "tangerine", name: "Tangerine", background: [Color(hex: "FF9E3D")], digit: Color(hex: "31160A"),
                  shade: Color(hex: "C46E1C"), accent: Color(hex: "1C1C1E"), label: "SQUEEZE"),
        FaceTheme(id: "ink", name: "Midnight", background: [Color(hex: "16161A")], digit: Brand.butter,
                  shade: Color(hex: "7A6E20"), accent: Brand.ember, label: "AFTER DARK"),
    ]

    static let arcade: [FaceTheme] = [
        FaceTheme(id: "coin", name: "Coin-Op", background: [Color(hex: "141225"), Color(hex: "241B3E")],
                  digit: Color(hex: "FFD23F"), shade: Color(hex: "9A6B12"), accent: Color(hex: "FF3CAC"), label: "PLAYER ONE"),
        FaceTheme(id: "grape", name: "Grape", background: [Color(hex: "1B1030"), Color(hex: "301A55")],
                  digit: Color(hex: "8A6BFF"), shade: Color(hex: "4A2F9E"), accent: Color(hex: "37F249"), label: "1UP"),
        FaceTheme(id: "toxic", name: "Toxic", background: [Color(hex: "0C1A0C"), Color(hex: "14300F")],
                  digit: Color(hex: "9BFF3D"), shade: Color(hex: "4E8C15"), accent: Color(hex: "FF6F59"), label: "HI-SCORE"),
        FaceTheme(id: "sunset", name: "Sunset", background: [Color(hex: "2A0F2E"), Color(hex: "5A163F")],
                  digit: Color(hex: "FF8A3D"), shade: Color(hex: "A34413"), accent: Color(hex: "37F0E0"), label: "STAGE 1"),
    ]

    static let terminal: [FaceTheme] = [
        FaceTheme(id: "phosphor", name: "Phosphor", background: [Color(hex: "030A05")], digit: Brand.phosphor,
                  shade: Color(hex: "0B4E1B"), accent: Brand.phosphor, label: "READY."),
        FaceTheme(id: "amber", name: "Amber", background: [Color(hex: "0B0602")], digit: Color(hex: "FFB000"),
                  shade: Color(hex: "5A3E00"), accent: Color(hex: "FFB000"), label: "SYSTEM OK"),
        FaceTheme(id: "ice", name: "Ice", background: [Color(hex: "04080C")], digit: Color(hex: "5FE0FF"),
                  shade: Color(hex: "134A5C"), accent: Color(hex: "5FE0FF"), label: "ONLINE"),
        FaceTheme(id: "paper", name: "Paper", background: [Color(hex: "0A0A0A")], digit: Color(hex: "E8E6DE"),
                  shade: Color(hex: "3A3A38"), accent: Color(hex: "E8E6DE"), label: "> _"),
    ]

    static let lcd: [FaceTheme] = [
        FaceTheme(id: "classic", name: "Classic", background: [Color(hex: "0E1512")], digit: Brand.phosphor,
                  shade: Color(hex: "173A28"), accent: Brand.ember, label: "PM"),
        FaceTheme(id: "casio", name: "Casio", background: [Color(hex: "AEB6A6")], digit: Color(hex: "20261F"),
                  shade: Color(hex: "8C9384"), accent: Color(hex: "20261F"), label: "ALARM"),
        FaceTheme(id: "diver", name: "Diver", background: [Color(hex: "05141C")], digit: Color(hex: "39D6FF"),
                  shade: Color(hex: "103944"), accent: Color(hex: "FF9F1C"), label: "24H"),
        FaceTheme(id: "gold", name: "Gold", background: [Color(hex: "141008")], digit: Color(hex: "FFCE45"),
                  shade: Color(hex: "4A3A12"), accent: Color(hex: "FF6F59"), label: "24K"),
    ]

    static let alarm: [FaceTheme] = [
        FaceTheme(id: "ruby", name: "Ruby", background: [Color(hex: "120404")], digit: Color(hex: "FF3B30"),
                  shade: Color(hex: "3A0C0A"), accent: Color(hex: "FF3B30"), label: "AM"),
        FaceTheme(id: "cyan", name: "Cyan", background: [Color(hex: "021012")], digit: Color(hex: "1CE8E0"),
                  shade: Color(hex: "0A3A38"), accent: Color(hex: "1CE8E0"), label: "SET"),
        FaceTheme(id: "lime", name: "Lime", background: [Color(hex: "07120A")], digit: Color(hex: "6FE84B"),
                  shade: Color(hex: "1B3A16"), accent: Color(hex: "6FE84B"), label: "PM"),
        FaceTheme(id: "violet", name: "Violet", background: [Color(hex: "0B0518")], digit: Color(hex: "B47BFF"),
                  shade: Color(hex: "2C1A4A"), accent: Color(hex: "B47BFF"), label: "SNZ"),
    ]

    static let neon: [FaceTheme] = [
        FaceTheme(id: "miami", name: "Miami", background: [Color(hex: "0B0620"), Color(hex: "1A0B2E")],
                  digit: Color(hex: "17E8F5"), shade: Color(hex: "0E5A66"), accent: Color(hex: "FF3CAC"), label: "OPEN"),
        FaceTheme(id: "rose", name: "Rose", background: [Color(hex: "180614"), Color(hex: "2A0A22")],
                  digit: Color(hex: "FF4D8D"), shade: Color(hex: "5C1A38"), accent: Color(hex: "FFD23F"), label: "BAR"),
        FaceTheme(id: "lagoon", name: "Lagoon", background: [Color(hex: "021216"), Color(hex: "05242A")],
                  digit: Color(hex: "39FFB0"), shade: Color(hex: "115A44"), accent: Color(hex: "39D6FF"), label: "DIVE"),
        FaceTheme(id: "gold", name: "Gold", background: [Color(hex: "140E02"), Color(hex: "241A05")],
                  digit: Color(hex: "FFC24B"), shade: Color(hex: "5C4415"), accent: Color(hex: "FF7A3D"), label: "24H"),
    ]

    static let minimal: [FaceTheme] = [
        FaceTheme(id: "graphite", name: "Graphite", background: [Color(hex: "0D0D0F")], digit: Color(hex: "F2F1EC"),
                  shade: Color(hex: "39393E"), accent: Color(hex: "F2B33D"), label: nil),
        FaceTheme(id: "paper", name: "Paper", background: [Brand.paper], digit: Color(hex: "1A1A1A"),
                  shade: Color(hex: "C9C6BC"), accent: Color(hex: "FF6F59"), label: nil),
        FaceTheme(id: "sky", name: "Sky", background: [Color(hex: "9EC7E8"), Color(hex: "C9E2F2")],
                  digit: Color(hex: "0E2233"), shade: Color(hex: "6E9EBE"), accent: Color(hex: "FF6F59"), label: nil),
        FaceTheme(id: "clay", name: "Clay", background: [Color(hex: "D8C3B0")], digit: Color(hex: "2A2018"),
                  shade: Color(hex: "AD9A85"), accent: Color(hex: "C8433A"), label: nil),
    ]

    static let flip: [FaceTheme] = [
        FaceTheme(id: "graphite", name: "Graphite", background: [Color(hex: "171719")], digit: Color(hex: "F4F3EE"),
                  shade: Color(hex: "0A0A0B"), accent: Color(hex: "F2B33D"), label: nil),
        FaceTheme(id: "cream", name: "Cream", background: [Color(hex: "E7E1D3")], digit: Color(hex: "26221B"),
                  shade: Color(hex: "111827"), accent: Color(hex: "C8433A"), label: nil),
        FaceTheme(id: "signal", name: "Signal", background: [Color(hex: "12233A")], digit: Color(hex: "FFB000"),
                  shade: Color(hex: "081321"), accent: Color(hex: "FFB000"), label: nil),
        FaceTheme(id: "forest", name: "Forest", background: [Color(hex: "16241B")], digit: Color(hex: "EAF3DE"),
                  shade: Color(hex: "0A130D"), accent: Color(hex: "7FD34E"), label: nil),
    ]

    static let varsity: [FaceTheme] = [
        FaceTheme(id: "lime", name: "Lime", background: [Brand.lime], digit: Color(hex: "1E6B3A"),
                  shade: Color(hex: "0E2A1B"), accent: Color(hex: "1E6B3A"), label: "EST. '84"),
        FaceTheme(id: "maroon", name: "Maroon", background: [Color(hex: "E8DCC0")], digit: Color(hex: "8C2A2A"),
                  shade: Color(hex: "2A0E0E"), accent: Color(hex: "8C2A2A"), label: "HOME"),
        FaceTheme(id: "navy", name: "Navy", background: [Color(hex: "F0C64B")], digit: Color(hex: "173059"),
                  shade: Color(hex: "0A1526"), accent: Color(hex: "173059"), label: "TEAM"),
        FaceTheme(id: "night", name: "Night", background: [Color(hex: "141414")], digit: Color(hex: "F2D14B"),
                  shade: Color(hex: "5C4A12"), accent: Color(hex: "FF6F59"), label: "AWAY"),
    ]
}
