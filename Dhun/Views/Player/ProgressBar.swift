//  ProgressBar.swift
//  Author: Prakritish Ghosh
//
//  A plain progress bar with no knob. Drag anywhere on it to move through the song.

import SwiftUI

struct ProgressBar: View {
    @EnvironmentObject private var player: RadioPlayer
    @State private var dragged: Double?

    private var length: Double { max(1, player.current?.seconds ?? 0) }

    var body: some View {
        TimelineView(.periodic(from: .now, by: 0.5)) { _ in
            let shown = player.starting != nil ? 0 : min(dragged ?? player.position, length)
            VStack(spacing: 4) {
                bar(filled: shown / length)
                HStack {
                    Text(shown.clock)
                    Spacer()
                    Text(length.clock)
                }
                .font(.caption.monospacedDigit())
                .foregroundStyle(dragged == nil ? .secondary : .primary)
            }
            .accessibilityElement(children: .ignore)
            .accessibilityLabel("Position in song")
            .accessibilityValue("\(shown.clock) of \(length.clock)")
            .accessibilityAdjustableAction { direction in
                let step: Double = direction == .increment ? 10 : -10
                player.seek(to: (player.position + step).limited(to: 0...length))
            }
        }
    }

    private func bar(filled part: Double) -> some View {
        GeometryReader { space in
            Capsule()
                .fill(Color.primary.opacity(0.15))
                .overlay(alignment: .leading) {
                    Rectangle()
                        .fill(Theme.gold)
                        .frame(width: space.size.width * part)
                        .animation(dragged == nil ? .linear(duration: 0.5) : nil, value: part)
                }
                .clipShape(Capsule())
                .frame(height: dragged == nil ? 6 : 11)
                .frame(maxHeight: .infinity)
                .contentShape(Rectangle())
                .gesture(drag(across: space.size.width))
        }
        .frame(height: 28)
        .animation(.smooth(duration: 0.25), value: dragged == nil)
    }

    private func drag(across width: CGFloat) -> some Gesture {
        DragGesture(minimumDistance: 0)
            .onChanged { dragged = length * Double($0.location.x / width).limited(to: 0...1) }
            .onEnded { _ in
                if let dragged { player.seek(to: dragged) }
                dragged = nil
            }
    }
}
