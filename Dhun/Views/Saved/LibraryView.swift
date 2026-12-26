//  LibraryView.swift
//  Author: Prakritish Ghosh
//
//  The Saved tab: favourites, playlists and saved queues.

import SwiftUI

struct LibraryView: View {
    @EnvironmentObject private var library: Library
    let play: (SavedList, AppleSong) -> Void

    var body: some View {
        NavigationStack {
            List {
                ForEach(library.lists) { list in
                    NavigationLink {
                        SavedListView(id: list.id, play: play)
                    } label: {
                        row(list)
                    }
                    .listRowBackground(Theme.background)
                    .deleteDisabled(list.kind == .favourites)
                }
                .onDelete { library.removeLists(at: $0) }
            }
            .plainList()
            .navigationTitle("Saved")
        }
    }

    private func row(_ list: SavedList) -> some View {
        HStack(spacing: 14) {
            Image(systemName: icon(for: list.kind))
                .font(.title3)
                .foregroundStyle(Theme.onGold)
                .frame(width: 50, height: 50)
                .background(Theme.gold, in: RoundedRectangle(cornerRadius: 12, style: .continuous))
            VStack(alignment: .leading, spacing: 3) {
                Text(list.name).font(.body.weight(.medium)).lineLimit(1)
                Text("\(list.songs.count) songs").font(.subheadline).foregroundStyle(.secondary)
            }
        }
    }

    private func icon(for kind: SavedList.Kind) -> String {
        switch kind {
        case .favourites: "heart.fill"
        case .playlist: "music.note.list"
        case .download: "arrow.down.circle.fill"
        }
    }
}

private struct SavedListView: View {
    @EnvironmentObject private var library: Library
    let id: UUID
    let play: (SavedList, AppleSong) -> Void

    var body: some View {
        if let list = library.lists.first(where: { $0.id == id }) {
            List {
                ForEach(list.songs) { song in
                    Button { play(list, song) } label: { SongRow(song: song) }
                        .buttonStyle(Pressable())
                        .listRowBackground(Theme.background)
                }
                .onDelete { library.removeSongs(at: $0, from: list) }
            }
            .plainList()
            .overlay {
                if list.songs.isEmpty { Text("Songs you add will appear here.").foregroundStyle(.secondary) }
            }
            .navigationTitle(list.name)
            .toolbar {
                if let first = list.songs.first {
                    Button { play(list, first) } label: { Image(systemName: "play.fill") }
                        .accessibilityLabel("Play all")
                }
            }
        }
    }
}

private extension View {
    func plainList() -> some View {
        listStyle(.plain).scrollContentBackground(.hidden).background(Theme.background)
    }
}
