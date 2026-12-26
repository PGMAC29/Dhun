//  QueueView.swift
//  Author: Prakritish Ghosh
//
//  Up next, plus the songs Apple Music doesn't have.

import SwiftUI

struct QueueView: View {
    @EnvironmentObject private var player: RadioPlayer
    @EnvironmentObject private var library: Library
    let addToPlaylist: (AppleSong) -> Void

    var body: some View {
        ScrollView(showsIndicators: false) {
            LazyVStack(alignment: .leading, spacing: 14) {
                HStack {
                    Text("Up next").font(Theme.title(.title3))
                    Spacer()
                    Text("\(player.upNext.count) songs")
                        .font(.subheadline).foregroundStyle(.secondary)
                        .contentTransition(.numericText())
                }
                ForEach(player.upNext) { row($0) }
                if player.isLoading { loadingRows }
                if !player.skipped.isEmpty { skippedSongs }
            }
            .padding(.bottom)
            .animation(.smooth, value: player.upNext.count)
        }
    }

    private func row(_ song: AppleSong) -> some View {
        Button { player.play(song) } label: { SongRow(song: song) }
            .buttonStyle(Pressable())
            .transition(.opacity)
            .contextMenu {
                Button(library.isFavourite(song) ? "Remove from favourites" : "Add to favourites", systemImage: "heart") {
                    library.toggleFavourite(song)
                }
                Button("Add to playlist…", systemImage: "text.badge.plus") { addToPlaylist(song) }
            }
    }

    @ViewBuilder private var loadingRows: some View {
        ForEach(0..<3, id: \.self) { _ in FillerRow() }
        Text("Still adding songs. Keep Dhun open until this finishes.")
            .font(.footnote).foregroundStyle(.secondary)
    }

    private var skippedSongs: some View {
        DisclosureGroup("Not found on Apple Music (\(player.skipped.count))") {
            ForEach(player.skipped) { song in
                Text("\(song.title) – \(song.displaySubtitle)")
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(.top, 6)
            }
        }
        .font(.footnote)
        .foregroundStyle(.secondary)
    }
}
