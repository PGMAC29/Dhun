//  SavedList.swift
//  Author: Prakritish Ghosh
//
//  Favourites, a playlist, or a queue saved for downloading.

import Foundation

struct SavedList: Identifiable, Codable, Sendable {
    enum Kind: String, Codable, Sendable { case favourites, playlist, download }

    let id: UUID
    let name: String
    let kind: Kind
    var songs: [AppleSong]

    init(name: String, kind: Kind, songs: [AppleSong] = []) {
        id = UUID()
        self.name = name
        self.kind = kind
        self.songs = songs
    }

    func contains(_ song: AppleSong) -> Bool { songs.contains { $0.id == song.id } }
}
