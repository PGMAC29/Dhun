//  Samples.swift
//  Author: Prakritish Ghosh

@testable import Dhun

extension AppleSong {
    static func make(_ title: String, by artist: String, _ seconds: Double, album: String? = nil, id: Int = 1) -> AppleSong {
        AppleSong(trackId: id, trackName: title, artistName: artist, trackTimeMillis: seconds * 1000,
                  artworkUrl100: nil, collectionName: album)
    }
}

extension YTSong {
    static func named(_ title: String) -> YTSong {
        YTSong(id: title, title: title, artists: ["Artist"], seconds: 200)
    }
}
