//  Songs.swift
//  Author: Prakritish Ghosh
//
//  A song as YouTube knows it, and the same song as Apple Music knows it.

import Foundation

/// What a row or card needs to show any song.
protocol DisplayableSong {
    var displayTitle: String { get }
    var displaySubtitle: String { get }
    var artwork: URL? { get }
}

struct YTSong: Identifiable, Hashable, Codable, Sendable {
    let id: String          // YouTube video id
    let title: String
    let artists: [String]
    let seconds: Double     // 0 when unknown
    /// From the main YouTube site: messy title, and `artists` holds the channel.
    var isVideo = false
    var thumbnail: String?
}

extension YTSong: DisplayableSong {
    var displayTitle: String { title }
    var displaySubtitle: String { artists.joined(separator: ", ") }

    var artwork: URL? {
        guard let thumbnail, thumbnail.contains("=w") else {
            return URL(string: "https://i.ytimg.com/vi/\(id)/hqdefault.jpg")
        }
        return URL(string: thumbnail.replacing(pattern: "=w\\d+-h\\d+", with: "=w544-h544"))
    }
}

/// Named after the fields in Apple's search results.
struct AppleSong: Identifiable, Hashable, Codable, Sendable {
    let trackId: Int
    let trackName: String
    let artistName: String
    let trackTimeMillis: Double?
    let artworkUrl100: String?
    var collectionName: String?

    var id: Int { trackId }
    var storeID: String { String(trackId) }
    var seconds: Double? { trackTimeMillis.map { $0 / 1000 } }
}

extension AppleSong: DisplayableSong {
    var displayTitle: String { trackName }
    var displaySubtitle: String { artistName }
    var artwork: URL? {
        artworkUrl100.flatMap { URL(string: $0.replacingOccurrences(of: "100x100", with: "600x600")) }
    }
}
