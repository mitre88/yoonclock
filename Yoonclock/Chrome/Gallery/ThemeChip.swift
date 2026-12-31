//
//  ThemeChip.swift
//  Yoonclock
//
//  The little live-preview chips used to switch a face's colour theme, plus the
//  face-picker dots. Each chip is the real face rendered tiny.
//

import SwiftUI

struct ThemeChip: View {
    let face: ClockFace
    let theme: FaceTheme
    /// The theme's name unless the chip stands for a whole face.
    var title: String? = nil
    let isSelected: Bool
    var action: () -> Void

    var body: some View {
        Button(action: action) {
            ClockFaceView(face: face, theme: theme, time: .showcase,
                          overrideGlyphs: [.digit(0), .digit(8)], showChrome: false)
                .frame(width: 66, height: 46)
                .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
                .overlay(
                    RoundedRectangle(cornerRadius: 12, style: .continuous)
                        .strokeBorder(isSelected ? Brand.ink : .black.opacity(0.12),
                                      lineWidth: isSelected ? 3 : 1)
                )
                .overlay(alignment: .bottom) {
                    Text((title ?? theme.name).uppercased())
                        .font(.system(size: 8, weight: .bold, design: .rounded))
                        .tracking(0.5)
                        .foregroundStyle(theme.digit)
                        .padding(.bottom, 3)
                        .opacity(0.9)
                }
                .scaleEffect(isSelected ? 1.06 : 1)
                .shadow(color: .black.opacity(isSelected ? 0.22 : 0.10),
                        radius: isSelected ? 8 : 3, y: 3)
        }
        .buttonStyle(.plain)
        .animation(.spring(response: 0.3, dampingFraction: 0.7), value: isSelected)
        .accessibilityLabel(Text(title.map { "\($0) face" } ?? "\(theme.name) theme"))
        .accessibilityAddTraits(isSelected ? .isSelected : [])
    }
}
