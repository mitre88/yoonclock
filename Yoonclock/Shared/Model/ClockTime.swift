//
//  ClockTime.swift
//  Yoonclock
//
//  A tiny value type that decomposes a Date into the pieces a face needs to draw.
//  Faces are pure functions of a ClockTime, so the app can drive them from a
//  TimelineView while the asset renderer feeds a fixed time — same code path.
//

import Foundation

struct ClockTime: Equatable, Sendable {
    var hour: Int   // 0...23
    var minute: Int // 0...59
    var second: Int // 0...59

    init(hour: Int, minute: Int, second: Int = 0) {
        self.hour = hour
        self.minute = minute
        self.second = second
    }

    init(date: Date, calendar: Calendar = .current) {
        let c = calendar.dateComponents([.hour, .minute, .second], from: date)
        self.hour = c.hour ?? 0
        self.minute = c.minute ?? 0
        self.second = c.second ?? 0
    }

    var isPM: Bool { hour >= 12 }

    /// Hour respecting the 12/24h choice.
    func displayHour(twentyFour: Bool) -> Int {
        if twentyFour { return hour }
        let h = hour % 12
        return h == 0 ? 12 : h
    }

    /// Two-glyph hour. Leading zero is optional and mostly used in 24h mode.
    func hourDigits(twentyFour: Bool, padHour: Bool) -> (Int, Int?) {
        let h = displayHour(twentyFour: twentyFour)
        if h < 10 && !padHour {
            return (h, nil) // single leading digit suppressed
        }
        return (h / 10, h % 10)
    }

    var minuteDigits: (Int, Int) { (minute / 10, minute % 10) }
    var secondDigits: (Int, Int) { (second / 10, second % 10) }
}

/// A representative, good-looking time used for previews and store screenshots.
extension ClockTime {
    static let showcase = ClockTime(hour: 17, minute: 51, second: 24)
    static let previewMorning = ClockTime(hour: 8, minute: 24, second: 8)
}
