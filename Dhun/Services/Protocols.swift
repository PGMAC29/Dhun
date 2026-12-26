//  Protocols.swift
//  Author: Prakritish Ghosh
//
//  What the app needs from the outside world. Stores depend on these small
//  protocols and never on YouTube, Apple or LRCLIB directly, so a service can
//  be added, swapped or faked in a test without touching them.

import Foundation

protocol SongSearching: Sendable {
    func songs(matching text: String) async throws -> [YTSong]
}

protocol HomePageLoading: Sendable {
    /// Pass `next` from an earlier page to continue it.
    func page(mood: Mood?, next: String?) async throws -> HomePage
}

/// Add a new recommendation source by conforming to this and listing it in `AppModel`.
protocol Recommending: Sendable {
    func firstPage(from video: YTSong, playing song: AppleSong) async throws -> RadioPage
}

protocol SongMatching: Sendable {
    /// The Apple Music version of a song, or nil if there isn't a good one.
    /// `urgent` is for a song someone is waiting to hear.
    func match(_ song: YTSong, urgent: Bool) async throws -> AppleSong?
}

protocol LyricsFinding: Sendable {
    func lyrics(for song: AppleSong) async throws -> [LyricLine]
}

protocol CredentialStoring: Sendable {
    var cookie: String? { get }
    /// Returns false if the text isn't a signed-in YouTube cookie.
    func save(_ text: String) -> Bool
    func clear()
}

@MainActor
protocol MusicPlaying: AnyObject {
    var isPlaying: Bool { get }
    var position: Double { get }
    var currentID: String? { get }
    /// Called when the song or play state may have changed.
    var onChange: (() -> Void)? { get set }

    func requestAccess() async throws
    /// Replaces the queue and plays. `preferDownloads` uses copies on the phone if it has them all.
    func start(_ storeIDs: [String], at first: String, preferDownloads: Bool)
    func append(_ storeIDs: [String])
    func removeAll(after storeID: String) async
    func togglePlay()
    func next()
    func previous()
    func seek(to time: Double)
}

@MainActor
protocol PlaylistExporting {
    /// Returns how many songs were refused.
    func export(_ songs: [AppleSong], to list: SavedList, progress: (Double) -> Void) async throws -> Int
}
