//  Radio.swift
//  Author: Prakritish Ghosh
//
//  Where recommendations come from, and one page of them.

enum RadioSource: String, CaseIterable, Identifiable, Sendable {
    case mix = "YouTube Mix"
    case music = "YouTube Music"
    var id: String { rawValue }
}

struct RadioPage: Sendable {
    let songs: [YTSong]
    /// Fetches the next page; nil when there isn't one.
    let next: (@Sendable () async throws -> RadioPage)?
}

/// What the current queue was started from.
struct QueueOrigin {
    let title: String
    /// Nil for favourites, playlists and saved queues.
    var source: RadioSource?
    var seed: (video: YTSong, song: AppleSong)?
}
