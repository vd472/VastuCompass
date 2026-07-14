//
//  ZoomableContainer.swift
//  VastuCompass
//

import SwiftUI

struct ZoomableContainer<Content: View>: View {
    @Binding var scale: CGFloat
    @Binding var offset: CGSize
    let minScale: CGFloat
    let maxScale: CGFloat
    let content: (CGFloat, CGSize) -> Content

    @State private var pinchBase: CGFloat?
    @State private var dragBase: CGSize?

    init(scale: Binding<CGFloat>,
         offset: Binding<CGSize>,
         minScale: CGFloat = 1,
         maxScale: CGFloat = 5,
         @ViewBuilder content: @escaping (CGFloat, CGSize) -> Content) {
        self._scale = scale
        self._offset = offset
        self.minScale = minScale
        self.maxScale = maxScale
        self.content = content
    }

    private func clamp(_ v: CGFloat, _ lo: CGFloat, _ hi: CGFloat) -> CGFloat {
        min(max(v, lo), hi)
    }

    private func clampedOffset(_ proposed: CGSize, side: CGFloat) -> CGSize {
        let limit = max(0, (side * scale - side) / 2)
        return CGSize(width: clamp(proposed.width, -limit, limit),
                      height: clamp(proposed.height, -limit, limit))
    }

    var body: some View {
        GeometryReader { geo in
            let side = min(geo.size.width, geo.size.height)

            content(scale, offset)
                .frame(width: geo.size.width, height: geo.size.height)
                .contentShape(Rectangle())
                .gesture(
                    SimultaneousGesture(
                        MagnificationGesture()
                            .onChanged { value in
                                let base = pinchBase ?? scale
                                if pinchBase == nil { pinchBase = scale }
                                scale = clamp(base * value, minScale, maxScale)
                                offset = clampedOffset(offset, side: side)
                            }
                            .onEnded { _ in
                                pinchBase = nil
                                offset = clampedOffset(offset, side: side)
                            },
                        DragGesture()
                            .onChanged { value in
                                let base = dragBase ?? offset
                                if dragBase == nil { dragBase = offset }
                                let proposed = CGSize(
                                    width: base.width + value.translation.width,
                                    height: base.height + value.translation.height
                                )
                                offset = clampedOffset(proposed, side: side)
                            }
                            .onEnded { _ in dragBase = nil }
                    )
                )
                .onTapGesture(count: 2) {
                    withAnimation(.spring(response: 0.35, dampingFraction: 0.85)) {
                        if scale > minScale + 0.05 {
                            scale = minScale
                            offset = .zero
                        } else {
                            scale = min(maxScale, 2.6)
                        }
                    }
                }
        }
    }
}
