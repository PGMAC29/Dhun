//  PlayerView.swift
//  Author: Prakritish Ghosh
//
//  The full player: artwork, lyrics or the queue, with the controls below.

import SwiftUI

struct PlayerView: View {
    private enum Panel { case artwork, lyrics, queue }

    private let mostDownloads = 50
    @EnvironmentObject private var player: RadioPlayer
    @Environment(\.dismiss) private var dismiss
    @Namespace private var space
    @State private var panel = Panel.artwork
    @State private var pull: CGFloat = 0
    @State private var adding: AppleSong?
    @State private var downloading = false

    /// Nil while a newly tapped song is still being found.
    private var song: AppleSong? { player.starting == nil ? player.current : nil }
    private var artwork: URL? { player.starting?.artwork ?? player.current?.artwork }

    var body: some View {
        VStack(spacing: 18) {
            header.gesture(pullDown)
            middle.frame(maxWidth: .infinity, maxHeight: .infinity)
            if panel == .artwork {
                SongTitle(song: song, size: .title2).transition(.opacity)
            }
            ProgressBar()
            controls
            panelButtons
        }
        .padding(.horizontal, 26)
        .padding(.vertical, 12)
        .background { backdrop }
        .overlay(alignment: .top) { Banner() }
        .offset(y: pull)
        .presentationBackground(.clear)
        .tint(Theme.gold)
        .animation(.smooth, value: player.current)
        .animation(.smooth, value: player.starting)
        .sheet(item: $adding) { AddToPlaylistSheet(song: $0) }
        .sheet(isPresented: $downloading) {
            DownloadSheet(songs: Array(player.remaining.prefix(mostDownloads)),
                          name: player.current?.trackName ?? "Queue")
        }
    }

    private var pullDown: some Gesture {
        DragGesture()
            .onChanged { pull = max(0, $0.translation.height) }
            .onEnded { drag in
                if drag.translation.height > 130 || drag.predictedEndTranslation.height > 320 {
                    dismiss()
                } else {
                    withAnimation(.smooth) { pull = 0 }
                }
            }
    }

    private var header: some View {
        HStack {
            IconButton(name: "Close player", icon: "chevron.down", size: .title3) { dismiss() }
            Spacer()
            VStack(spacing: 2) {
                Text("Playing from").font(.caption).foregroundStyle(.secondary)
                HStack(spacing: 6) {
                    if let source = player.origin?.source { SourceIcon(source: source).frame(width: 16, height: 16) }
                    Text(player.starting?.title ?? player.origin?.title ?? "")
                        .font(.footnote.weight(.semibold)).lineLimit(1)
                }
            }
            Spacer()
            Menu {
                Button("Add to playlist…", systemImage: "text.badge.plus") { adding = song }
                    .disabled(song == nil)
                Button("Download queue…", systemImage: "arrow.down.circle") { downloading = true }
                    .disabled(player.remaining.isEmpty)
            } label: {
                Image(systemName: "ellipsis").font(.title3).frame(width: 44, height: 44)
            }
            .accessibilityLabel("More")
        }
        .buttonStyle(Pressable())
        .contentShape(Rectangle())
    }

    @ViewBuilder private var middle: some View {
        if panel == .artwork {
            cover(corner: 20)
                .shadow(color: .black.opacity(0.35), radius: 24, y: 12)
                .scaleEffect(player.isPlaying || player.starting != nil ? 1 : 0.92)
                .animation(.smooth(duration: 0.5), value: player.isPlaying)
                .gesture(pullDown)
        } else {
            VStack(spacing: 14) {
                HStack(spacing: 12) {
                    cover(corner: 10).frame(width: 58, height: 58)
                    SongTitle(song: song, size: .headline)
                }
                ZStack {
                    if panel == .queue {
                        QueueView(addToPlaylist: { adding = $0 }).transition(.opacity)
                    } else if let song {
                        LyricsView(song: song).transition(.opacity)
                    }
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)
            }
        }
    }

    /// Shares one identity in both places, so it glides between them.
    private func cover(corner: CGFloat) -> some View {
        Artwork(url: artwork, corner: corner).matchedGeometryEffect(id: "cover", in: space)
    }

    /// The song's own artwork, blurred, so each song colours the screen.
    private var backdrop: some View {
        Theme.background
            .overlay { RemoteImage(url: artwork).blur(radius: 70).opacity(0.55) }
            .overlay {
                LinearGradient(colors: [Theme.background.opacity(0.25), Theme.background.opacity(0.85)],
                               startPoint: .top, endPoint: .bottom)
            }
            .clipped()
            .ignoresSafeArea()
    }

    private var controls: some View {
        HStack(spacing: 34) {
            IconButton(name: "Previous", icon: "backward.end.fill", size: .title) { player.previous() }
            PlayPauseButton(isProminent: true)
            IconButton(name: "Next", icon: "forward.end.fill", size: .title) { player.next() }
        }
        .buttonStyle(Pressable())
    }

    private var panelButtons: some View {
        HStack {
            panelButton("Lyrics", "quote.bubble", .lyrics)
            Spacer()
            panelButton("Up next", "list.bullet", .queue)
        }
    }

    private func panelButton(_ name: String, _ icon: String, _ target: Panel) -> some View {
        Button {
            withAnimation(.smooth(duration: 0.45)) { panel = panel == target ? .artwork : target }
        } label: {
            Label(name, systemImage: icon).chip(isOn: panel == target)
        }
        .buttonStyle(Pressable())
    }
}
