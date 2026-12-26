//  SongShelf.swift
//  Author: Prakritish Ghosh
//
//  A titled row of songs that scrolls sideways, and its loading filler.

import SwiftUI

private let cardSize: CGFloat = 140

struct SongShelf: View {
    let title: String
    let songs: [YTSong]
    let play: (YTSong) -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text(title).font(Theme.title(.title3)).padding(.horizontal)
            ScrollView(.horizontal, showsIndicators: false) {
                LazyHStack(alignment: .top, spacing: 14) {
                    ForEach(songs) { song in
                        Button { play(song) } label: { card(song) }.buttonStyle(Pressable())
                    }
                }
                .padding(.horizontal)
            }
        }
    }

    private func card(_ song: YTSong) -> some View {
        VStack(alignment: .leading, spacing: 4) {
            Artwork(url: song.artwork, corner: 12).frame(width: cardSize, height: cardSize)
            Text(song.title).font(.subheadline.weight(.medium)).lineLimit(1).padding(.top, 4)
            Text(song.displaySubtitle).font(.caption).foregroundStyle(.secondary).lineLimit(1)
        }
        .frame(width: cardSize, alignment: .leading)
    }
}

struct FillerShelf: View {
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Filler(width: 150, height: 20)
            HStack(spacing: 14) {
                ForEach(0..<3, id: \.self) { _ in
                    VStack(alignment: .leading, spacing: 8) {
                        Filler(width: cardSize, height: cardSize, corner: 12)
                        Filler(width: 110, height: 13)
                        Filler(width: 70, height: 11)
                    }
                }
            }
        }
        .padding(.leading)
        .frame(maxWidth: .infinity, alignment: .leading)
        .clipped()
        .accessibilityHidden(true)
    }
}
