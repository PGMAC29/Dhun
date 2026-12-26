//  MusicBreak.swift
//  Author: Prakritish Ghosh
//
//  Three dots that breathe, and fill up until the singing starts again.

import SwiftUI

struct MusicBreak: View {
    @EnvironmentObject private var player: RadioPlayer
    let line: LyricLine
    let isActive: Bool
    let isPast: Bool
    @State private var anchor = (date: Date(), position: 0.0)

    private var running: Bool { isActive && player.isPlaying }

    var body: some View {
        TimelineView(.animation(paused: !running)) { timeline in
            let time = self.time(at: timeline.date)
            HStack(spacing: 10) {
                ForEach(0..<3, id: \.self) { dot in
                    Circle()
                        .fill(Theme.gold)
                        .opacity(0.25 + 0.75 * fill(of: dot, at: time))
                        .frame(width: 14, height: 14)
                }
            }
            .scaleEffect(breath(at: time), anchor: .leading)
        }
        .frame(height: 34)
        .accessibilityElement()
        .accessibilityLabel("Music")
        .onAppear { anchor = (Date(), player.position) }
        .onChange(of: running) { anchor = (Date(), player.position) }
        .task(id: running) {
            // The player reports its time unevenly, so count on from the last
            // reading every frame and ease towards each new one.
            while running, !Task.isCancelled {
                try? await Task.sleep(nanoseconds: 500_000_000)
                let now = Date()
                let expected = time(at: now)
                let gap = player.position - expected
                anchor = (now, abs(gap) > 0.5 ? player.position : expected + gap * 0.15)
            }
        }
    }

    private func time(at date: Date) -> Double {
        running ? anchor.position + max(0, date.timeIntervalSince(anchor.date)) : anchor.position
    }

    private func fill(of dot: Int, at time: Double) -> Double {
        guard isActive else { return isPast ? 1 : 0 }
        let start = line.time ?? 0
        let done = (time - start) / max(1, line.end - start)
        let part = min(1, max(0, done * 3 - Double(dot)))
        return part * part * (3 - 2 * part)     // eases in and out
    }

    /// Starts and ends at normal size, so nothing jumps when the break begins or finishes.
    private func breath(at time: Double) -> Double {
        guard isActive else { return 1 }
        let since = max(0, time - (line.time ?? 0)), left = max(0, line.end - time)
        return 1 + 0.09 * sin(since * 2.2) * min(1, since) * min(1, left)
    }
}
