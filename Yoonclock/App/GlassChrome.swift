//
//  GlassChrome.swift
//  Yoonclock
//
//  Liquid Glass on iOS 26, a material fallback below it. Used only for chrome
//  (buttons, chip tray, sheets) — never on the clock faces themselves.
//

import SwiftUI

extension View {
    /// Glass pill/shape backing for a control.
    @ViewBuilder
    func glassChrome(in shape: some Shape = Capsule(), tint: Color? = nil) -> some View {
        if #available(iOS 26.0, *) {
            self.glassEffect(tint == nil ? .regular : .regular.tint(tint!), in: shape)
        } else {
            self.background(.ultraThinMaterial, in: shape)
                .overlay(shape.stroke(Color.white.opacity(0.14), lineWidth: 0.5))
        }
    }

    /// Wrap a cluster of glass controls so iOS 26 can merge them fluidly.
    @ViewBuilder
    func glassGroup() -> some View {
        if #available(iOS 26.0, *) {
            GlassEffectContainer { self }
        } else {
            self
        }
    }
}
