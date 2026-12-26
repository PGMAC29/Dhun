//  RadioPlayerTests.swift
//  Author: Prakritish Ghosh
//
//  Runs the player with fake services, so nothing here needs the network or
//  an Apple Music subscription.

import XCTest
@testable import Dhun

@MainActor
final class RadioPlayerTests: XCTestCase {
    private let music = FakeMusic()

    func testPlaysTheSongThenItsRecommendations() async throws {
        let player = makePlayer(mix: ["b", "c"])
        player.startRadio(from: .named("a"))
        try await wait { !player.isLoading && self.music.queue.count == 3 }
        XCTAssertEqual(player.queue.map(\.trackName), ["a", "b", "c"])
        XCTAssertEqual(music.queue, player.queue.map(\.storeID))
    }

    func testSongsMissingFromAppleMusicAreListed() async throws {
        let player = makePlayer(mix: ["missing", "b"])
        player.startRadio(from: .named("a"))
        try await wait { !player.isLoading }
        XCTAssertEqual(player.queue.map(\.trackName), ["a", "b"])
        XCTAssertEqual(player.skipped.map(\.title), ["missing"])
    }

    func testSwitchingSourceKeepsTheCurrentSong() async throws {
        let player = makePlayer(mix: ["b"], music: ["x", "y"])
        player.startRadio(from: .named("a"))
        try await wait { !player.isLoading && self.music.queue.count == 2 }
        player.use(.music)
        try await wait { !player.isLoading && self.music.queue.count == 3 }
        XCTAssertEqual(player.current?.trackName, "a")
        XCTAssertEqual(player.queue.map(\.trackName), ["a", "x", "y"])
    }

    private func makePlayer(mix: [String], music other: [String] = []) -> RadioPlayer {
        let defaults = UserDefaults(suiteName: UUID().uuidString)!
        return RadioPlayer(
            music: music,
            matcher: FakeMatcher(),
            recommenders: [.mix: FakeRadio(titles: mix), .music: FakeRadio(titles: other)],
            recents: RecentSongs(saved: SavedValue(key: "recents", defaults: defaults)),
            messages: Messages(),
            savedSource: SavedValue(key: "source", defaults: defaults)
        )
    }

    private func wait(until isDone: () -> Bool) async throws {
        for _ in 0..<100 {
            if isDone() { return }
            try await Task.sleep(for: .milliseconds(50))
        }
        XCTFail("Took too long")
    }
}

// MARK: - Fakes

private struct FakeMatcher: SongMatching {
    func match(_ song: YTSong, urgent: Bool) async throws -> AppleSong? {
        song.title == "missing" ? nil : .make(song.title, by: "Artist", 200, id: abs(song.title.hashValue))
    }
}

private struct FakeRadio: Recommending {
    let titles: [String]

    func firstPage(from video: YTSong, playing song: AppleSong) async throws -> RadioPage {
        RadioPage(songs: titles.map { .named($0) }, next: nil)
    }
}

@MainActor
private final class FakeMusic: MusicPlaying {
    private(set) var queue: [String] = []
    private(set) var isPlaying = false
    private(set) var currentID: String?
    let position = 0.5
    var onChange: (() -> Void)?

    func requestAccess() async throws {}

    func start(_ storeIDs: [String], at first: String, preferDownloads: Bool) {
        queue = storeIDs
        currentID = first
        isPlaying = true
        onChange?()
    }

    func append(_ storeIDs: [String]) { queue += storeIDs }

    func removeAll(after storeID: String) async {
        if let index = queue.firstIndex(of: storeID) { queue = Array(queue[...index]) }
    }

    func togglePlay() { isPlaying.toggle() }
    func next() {}
    func previous() {}
    func seek(to time: Double) {}
}
