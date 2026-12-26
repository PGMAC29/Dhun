//  LyricsView.swift
//  Author: Prakritish Ghosh
//
//  Lyrics that follow the song. Tap a line to jump to it.

import SwiftUI

struct LyricsView: View {
    @EnvironmentObject private var lyrics: LyricsStore
    let song: AppleSong

    var body: some View {
        ZStack {
            switch lyrics.state {
            case .loading: filler.transition(.opacity)
            case .found(let lines): LyricsList(lines: lines).transition(.opacity)
            case .missing(let reason): notice(reason).transition(.opacity)
            }
        }
        .animation(.smooth, value: lyrics.state)
        .task(id: song.id) { await lyrics.load(for: song) }
    }

    private func notice(_ reason: String) -> some View {
        VStack(spacing: 10) {
            Image(systemName: "quote.bubble").font(.largeTitle)
            Text(reason).multilineTextAlignment(.center)
        }
        .foregroundStyle(.secondary)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }

    private var filler: some View {
        VStack(alignment: .leading, spacing: 22) {
            ForEach([240, 190, 270, 160, 230, 200], id: \.self) { width in
                Filler(width: CGFloat(width), height: 24, corner: 8)
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .leading)
        .accessibilityLabel("Finding lyrics")
    }
}

private struct LyricsList: View {
    @EnvironmentObject private var player: RadioPlayer
    let lines: [LyricLine]
    @State private var active: Int?
    @State private var browsingUntil = Date.distantPast

    private var isSynced: Bool { lines.first?.time != nil }

    var body: some View {
        ScrollViewReader { scroller in
            ScrollView(showsIndicators: false) {
                LazyVStack(alignment: .leading, spacing: 22) {
                    ForEach(lines) { line in
                        row(line)
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .contentShape(Rectangle())
                            .onTapGesture { jump(to: line) }
                            .id(line.id)
                    }
                }
                .padding(.vertical, 120)
            }
            // Let the reader scroll around without being pulled back at once.
            .simultaneousGesture(DragGesture().onChanged { _ in browsingUntil = Date().addingTimeInterval(4) })
            .mask { fadedEdges }
            .task { await follow(with: scroller) }
        }
    }

    private var fadedEdges: some View {
        LinearGradient(stops: [.init(color: .clear, location: 0), .init(color: .black, location: 0.14),
                               .init(color: .black, location: 0.82), .init(color: .clear, location: 1)],
                       startPoint: .top, endPoint: .bottom)
    }

    private func jump(to line: LyricLine) {
        guard let time = line.time else { return }
        browsingUntil = .distantPast
        player.seek(to: time)
    }

    /// Keeps the line being sung highlighted and in view.
    private func follow(with scroller: ScrollViewProxy) async {
        while isSynced, !Task.isCancelled {
            let position = player.position + 0.2
            let now = lines.last { ($0.time ?? .infinity) <= position }?.id
            if now != active {
                withAnimation(.smooth(duration: 0.45)) { active = now }
                if let now, Date() > browsingUntil {
                    withAnimation(.smooth(duration: 0.6)) { scroller.scrollTo(now, anchor: UnitPoint(x: 0.5, y: 0.4)) }
                }
            }
            try? await Task.sleep(for: .milliseconds(120))
        }
    }

    @ViewBuilder private func row(_ line: LyricLine) -> some View {
        let isLit = !isSynced || line.id == active
        if line.isMusic {
            MusicBreak(line: line, isActive: isLit, isPast: line.id < (active ?? 0))
                .scaleEffect(isLit ? 1 : 0.6, anchor: .leading)
                .opacity(isLit ? 1 : 0.35)
        } else {
            Text(line.text)
                .font(.system(.title, design: .serif).weight(.bold))
                .foregroundStyle(.primary.opacity(isLit ? 1 : 0.32))
                .scaleEffect(isLit ? 1 : 0.94, anchor: .leading)
                .blur(radius: isLit ? 0 : 0.8)
        }
    }
}
