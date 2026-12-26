//  AppleMusicLibrary.swift
//  Author: Prakritish Ghosh
//
//  Copies lists into the Music app as playlists, because only the Music app can
//  download songs.

import MediaPlayer

struct AppleMusicLibrary: PlaylistExporting {
    static func playlistName(_ list: String) -> String { "Dhun · \(list)" }

    func export(_ songs: [AppleSong], to list: SavedList, progress: (Double) -> Void) async throws -> Int {
        try await MusicAccess.require()
        let details = MPMediaPlaylistCreationMetadata(name: Self.playlistName(list.name))
        let playlist = try await MPMediaLibrary.default().getPlaylist(with: list.id, creationMetadata: details)
        var refused = 0
        for (index, song) in songs.enumerated() {
            try Task.checkCancellation()
            do {
                try await playlist.addItem(withProductID: song.storeID)
            } catch {
                refused += 1
            }
            progress(Double(index + 1) / Double(songs.count))
        }
        return refused
    }
}
