//  RecentSongs.swift
//  Author: Prakritish Ghosh
//
//  The songs you last started from.

import Foundation

@MainActor
final class RecentSongs: ObservableObject {
    @Published private(set) var songs: [YTSong] {
        didSet { saved.save(songs) }
    }
    private let limit = 12
    private let saved: SavedValue<[YTSong]>

    init(saved: SavedValue<[YTSong]> = SavedValue(key: "recents")) {
        self.saved = saved
        songs = saved.load() ?? []
    }

    func add(_ song: YTSong) { songs = Array(([song] + songs.filter { $0.id != song.id }).prefix(limit)) }
    func remove(_ song: YTSong) { songs.removeAll { $0.id == song.id } }
    func clear() { songs = [] }
}
