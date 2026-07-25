//
//  GlyphSequence.swift
//  Yoonclock
//
//  Turns a ClockTime into the ordered glyphs a face lays out. Shared by every
//  engine so 12/24h and hour-padding behave identically everywhere.
//

import Foundation

enum ClockGlyph: Equatable, Sendable {
    case digit(Int)
    case colon
    case space
}

extension ClockTime {
    /// "HH:MM" (optionally "HH:MM:SS") as an ordered glyph run.
    func glyphs(config: ClockConfig, includeSeconds: Bool = false) -> [ClockGlyph] {
        let (h1, h2) = hourDigits(twentyFour: config.twentyFourHour, padHour: config.padHour)
        var run: [ClockGlyph] = []
        if let h2 {
            run.append(.digit(h1)); run.append(.digit(h2))
        } else {
            run.append(.digit(h1))
        }
        run.append(.colon)
        let m = minuteDigits
        run.append(.digit(m.0)); run.append(.digit(m.1))
        if includeSeconds {
            run.append(.colon)
            let s = secondDigits
            run.append(.digit(s.0)); run.append(.digit(s.1))
        }
        return run
    }
}
