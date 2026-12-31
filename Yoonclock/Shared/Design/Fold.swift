//
//  Fold.swift
//  Yoonclock
//
//  Where iPhone Duo folds, in the coordinates of the enclosing view. Every
//  other device reports no fold and keeps its regular layout.
//

import SwiftUI

struct Fold: Equatable {
    /// The fold runs top to bottom: the panes sit side by side.
    let isVertical: Bool
    /// Width (vertical fold) or height (horizontal fold) of the first pane.
    let first: CGFloat
    let gap: CGFloat
    /// The device is partially folded right now.
    let isActive: Bool

    /// Unfolded in landscape there is room for two panes. In portrait the
    /// regular layout fits, so it only splits while the device is folded.
    var splits: Bool { isVertical || isActive }
}

extension GeometryProxy {
    var fold: Fold? {
        guard #available(iOS 27.1, *),
              let region = reservedRegions(kind: .division, options: .includeInactive).first else { return nil }
        let frame = region.frame
        let isVertical = frame.height > frame.width
        let (start, end, length) = isVertical
            ? (frame.minX, frame.maxX, size.width)
            : (frame.minY, frame.maxY, size.height)
        guard start > 0, end < length else { return nil }
        return Fold(isVertical: isVertical, first: start, gap: end - start, isActive: region.isActive)
    }
}

/// Two panes, one on each side of the fold. Turning the device keeps their state.
struct FoldSplit<First: View, Second: View>: View {
    let fold: Fold
    @ViewBuilder let first: First
    @ViewBuilder let second: Second

    var body: some View {
        let layout = fold.isVertical
            ? AnyLayout(HStackLayout(spacing: fold.gap))
            : AnyLayout(VStackLayout(spacing: fold.gap))
        layout {
            first
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                .frame(width: fold.isVertical ? fold.first : nil,
                       height: fold.isVertical ? nil : fold.first)
            second
                .frame(maxWidth: .infinity, maxHeight: .infinity)
        }
    }
}
