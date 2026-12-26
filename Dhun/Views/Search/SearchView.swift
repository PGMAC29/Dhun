//  SearchView.swift
//  Author: Prakritish Ghosh
//
//  Search that runs by itself shortly after you stop typing.

import SwiftUI

struct SearchView: View {
    @EnvironmentObject private var search: SongSearch
    @EnvironmentObject private var recents: RecentSongs
    let play: (YTSong) -> Void
    @State private var text = ""
    @FocusState private var isTyping: Bool

    private var query: String { text.trimmingCharacters(in: .whitespacesAndNewlines) }

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("Search").font(Theme.title(.largeTitle))
            field
            ScrollView {
                LazyVStack(alignment: .leading, spacing: 14) {
                    if query.isEmpty { recentSongs } else { results }
                }
                .padding(.bottom)
                .animation(.smooth, value: search.results)
                .animation(.smooth, value: search.phase)
                .animation(.smooth, value: recents.songs)
            }
            .scrollDismissesKeyboard(.immediately)
        }
        .padding([.horizontal, .top])
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
        .background(Theme.background)
        .task(id: query) { await search.run(query) }
    }

    private var field: some View {
        HStack(spacing: 10) {
            Image(systemName: "magnifyingglass").foregroundStyle(.secondary)
            TextField("Song, artist or YouTube link", text: $text)
                .focused($isTyping)
                .autocorrectionDisabled()
                .submitLabel(.done)
                .frame(minHeight: 44)
            if !text.isEmpty {
                IconButton(name: "Clear search", icon: "xmark.circle.fill", size: .title3) {
                    text = ""
                    isTyping = true
                }
                .buttonStyle(Pressable())
                .foregroundStyle(.secondary)
            }
        }
        .padding(.horizontal, 14)
        .padding(.vertical, 4)
        .background(Theme.card, in: RoundedRectangle(cornerRadius: 16))
    }

    @ViewBuilder private var results: some View {
        ForEach(search.results) { row($0) }
        if search.results.isEmpty {
            if search.phase == .searching {
                ForEach(0..<8, id: \.self) { _ in FillerRow() }
            } else if search.phase == .finished {
                Text("Nothing found for “\(query)”.").foregroundStyle(.secondary)
            }
        }
    }

    @ViewBuilder private var recentSongs: some View {
        if !recents.songs.isEmpty {
            HStack {
                Text("Recent").font(Theme.title(.title3))
                Spacer()
                Button("Clear all") { recents.clear() }
                    .font(.subheadline.weight(.medium))
                    .foregroundStyle(Theme.gold)
            }
        }
        ForEach(recents.songs) { song in
            HStack(spacing: 4) {
                row(song)
                IconButton(name: "Remove \(song.title) from recent", icon: "xmark", size: .footnote) {
                    recents.remove(song)
                }
                .buttonStyle(Pressable())
                .foregroundStyle(.secondary)
            }
            .transition(.opacity)
        }
    }

    private func row(_ song: YTSong) -> some View {
        Button {
            isTyping = false
            play(song)
        } label: {
            SongRow(song: song)
        }
        .buttonStyle(Pressable())
        .transition(.opacity)
    }
}
