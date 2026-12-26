//  SongTitle.swift
//  Author: Prakritish Ghosh
//
//  The title, artist and heart button for the song that's playing.

import SwiftUI

struct SongTitle: View {
    @EnvironmentObject private var library: Library
    /// Nil shows a loading filler.
    let song: AppleSong?
    let size: Font.TextStyle

    var body: some View {
        HStack(spacing: 12) {
            VStack(alignment: .leading, spacing: 4) {
                if let song {
                    Text(song.trackName).font(Theme.title(size)).lineLimit(1)
                    Text(song.artistName).font(.subheadline).foregroundStyle(.secondary).lineLimit(1)
                } else {
                    Filler(width: 190, height: 22)
                    Filler(width: 120, height: 14)
                }
            }
            Spacer(minLength: 0)
            if let song { heart(for: song) }
        }
    }

    private func heart(for song: AppleSong) -> some View {
        let isFavourite = library.isFavourite(song)
        return IconButton(name: isFavourite ? "Remove from favourites" : "Add to favourites",
                          icon: isFavourite ? "heart.fill" : "heart", size: .title2) {
            library.toggleFavourite(song)
        }
        .foregroundStyle(isFavourite ? Theme.gold : Color.primary)
        .buttonStyle(Pressable())
        .sensoryFeedback(.impact(weight: .light), trigger: isFavourite)
    }
}
