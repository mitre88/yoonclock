//
//  LiveFaceView.swift
//  Yoonclock
//
//  Drives a ClockFaceView from the wall clock. Ticks per-second only when the
//  face shows seconds; otherwise per-minute to save energy.
//

import SwiftUI

struct LiveFaceView: View {
    let face: ClockFace
    let theme: FaceTheme
    var config: ClockConfig
    var showChrome: Bool = true
    var showBackground: Bool = true

    var body: some View {
        TimelineView(.periodic(from: .startOfMinute, by: config.showSeconds ? 1 : 60)) { context in
            let date = ScreenshotMode.fixedDate ?? context.date
            ClockFaceView(face: face, theme: theme, time: ClockTime(date: date),
                          config: config, showChrome: showChrome, showBackground: showBackground)
                .accessibilityElement()
                .accessibilityLabel(Text("\(face.name) clock face"))
                .accessibilityValue(Text(accessibleTime(date)))
        }
    }

    private func accessibleTime(_ date: Date) -> String {
        let f = DateFormatter()
        f.timeStyle = .short
        return f.string(from: date)
    }
}

extension Date {
    /// Timelines start here so they tick when the minute changes, not some
    /// seconds after the view appeared.
    static var startOfMinute: Date {
        let now = Date.now.timeIntervalSinceReferenceDate
        return Date(timeIntervalSinceReferenceDate: (now / 60).rounded(.down) * 60)
    }
}
