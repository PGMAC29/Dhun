//  YouTubeSearch.swift
//  Author: Prakritish Ghosh
//
//  Finds songs on YouTube Music and videos on YouTube.

struct YouTubeSearch: SongSearching {
    /// YouTube's codes for its "Songs" and "Videos" search filters.
    private enum Filter {
        static let songs = "EgWKAQIIAWoMEA4QChADEAQQCRAF"
        static let videos = "EgIQAQ=="
    }

    let client: YouTubeClient

    /// A pasted YouTube link gives exactly that video.
    func songs(matching text: String) async throws -> [YTSong] {
        if let id = YouTubeParser.videoID(inLink: text) {
            return try await client.mix(of: id).compactMap(YouTubeParser.video).filter { $0.id == id }
        }
        return try await client.post("search", ["query": text, "params": Filter.songs])
            .all("musicResponsiveListItemRenderer").compactMap { YouTubeParser.song(row: $0) }
    }

    func videos(matching text: String) async throws -> [YTSong] {
        try await client.post("search", ["query": text, "params": Filter.videos], on: .main)
            .all("videoRenderer").compactMap(YouTubeParser.video)
    }
}
