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

    var body: some View {
        TimelineView(.periodic(from: .now, by: config.showSeconds ? 1 : 30)) { context in
            ClockFaceView(face: face, theme: theme,
                          time: ClockTime(date: ScreenshotMode.fixedDate ?? context.date),
                          config: config, showChrome: showChrome)
        }
        .accessibilityElement()
        .accessibilityLabel(Text("\(face.name) clock face"))
        .accessibilityValue(Text(accessibleTime))
    }

    private var accessibleTime: String {
        let f = DateFormatter()
        f.timeStyle = .short
        return f.string(from: ScreenshotMode.fixedDate ?? Date())
    }
}
