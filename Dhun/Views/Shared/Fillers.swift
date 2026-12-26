//  Fillers.swift
//  Author: Prakritish Ghosh
//
//  Shimmering shapes shown while content loads.

import SwiftUI

private struct Shimmer: ViewModifier {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var moved = false

    func body(content: Content) -> some View {
        content
            .overlay {
                GeometryReader { space in
                    LinearGradient(colors: [.clear, .white.opacity(0.22), .clear], startPoint: .leading, endPoint: .trailing)
                        .frame(width: space.size.width * 0.7)
                        .offset(x: moved ? space.size.width * 1.2 : -space.size.width * 0.9)
                }
                .opacity(reduceMotion ? 0 : 1)
            }
            .clipped()
            .onAppear {
                withAnimation(.linear(duration: 1.3).repeatForever(autoreverses: false)) { moved = true }
            }
    }
}

extension View {
    func shimmer() -> some View { modifier(Shimmer()) }
}

struct Filler: View {
    var width: CGFloat?
    let height: CGFloat
    var corner: CGFloat = 6

    var body: some View {
        Theme.filler
            .shimmer()
            .frame(width: width, height: height)
            .clipShape(RoundedRectangle(cornerRadius: corner, style: .continuous))
            .accessibilityHidden(true)
    }
}

struct FillerRow: View {
    var body: some View {
        HStack(spacing: 12) {
            Filler(width: 50, height: 50, corner: 8)
            VStack(alignment: .leading, spacing: 8) {
                Filler(width: 170, height: 14)
                Filler(width: 110, height: 11)
            }
            Spacer(minLength: 0)
        }
    }
}
