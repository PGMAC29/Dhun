//  RadioPlayer.swift
//  Author: Prakritish Ghosh
//
//  Decides what plays: starts a radio, matches its songs and keeps the queue full.

import Foundation

@MainActor
final class RadioPlayer: ObservableObject {
    @Published private(set) var queue: [AppleSong] = []
    @Published private(set) var current: AppleSong?
    @Published private(set) var origin: QueueOrigin?
    /// The song just tapped, shown while its Apple Music version is found.
    @Published private(set) var starting: YTSong?
    /// Songs YouTube suggested that aren't on Apple Music.
    @Published private(set) var skipped: [YTSong] = []
    @Published private(set) var isPlaying = false
    @Published private(set) var isLoading = false
    @Published private(set) var source: RadioSource {
        didSet { savedSource.save(source.rawValue) }
    }

    private let music: MusicPlaying
    private let matcher: SongMatching
    private let recommenders: [RadioSource: Recommending]
    private let recents: RecentSongs
    private let messages: Messages
    private let savedSource: SavedValue<String>

    private var loading: Task<Void, Never>?
    private var startWatch: Task<Void, Never>?
    private var nextPage: RadioPage?
    private var seen: Set<String> = []
    /// Matched songs not yet given to the music player.
    private var waiting: [AppleSong] = []
    private var hasStarted = false

    init(music: MusicPlaying, matcher: SongMatching, recommenders: [RadioSource: Recommending],
         recents: RecentSongs, messages: Messages,
         savedSource: SavedValue<String> = SavedValue(key: "radio-source")) {
        self.music = music
        self.matcher = matcher
        self.recommenders = recommenders
        self.recents = recents
        self.messages = messages
        self.savedSource = savedSource
        source = savedSource.load().flatMap(RadioSource.init(rawValue:)) ?? .mix
        music.onChange = { [weak self] in self?.refresh() }
    }

    // MARK: - What's playing

    var position: Double { music.position }

    var upNext: [AppleSong] {
        guard let current, let index = queue.firstIndex(of: current) else { return queue }
        return Array(queue[(index + 1)...])
    }

    /// The current song and everything after it.
    var remaining: [AppleSong] { current.map { [$0] + upNext } ?? [] }

    func togglePlay() { music.togglePlay() }
    func next() { music.next() }
    func previous() { music.previous() }
    func seek(to time: Double) { music.seek(to: time) }

    // MARK: - Choosing what to play

    /// Plays a song, then what YouTube would play after it.
    func startRadio(from video: YTSong) {
        starting = video
        load { [self] in
            try await music.requestAccess()
            guard let song = try await matcher.match(video, urgent: true) else {
                throw AppError("Couldn't find “\(video.title)” on Apple Music. Try another version of it.")
            }
            try Task.checkCancellation()
            let chosen = source
            replaceQueue(with: [song], playing: song,
                         from: QueueOrigin(title: song.trackName, source: chosen, seed: (video, song)))
            recents.add(video)
            music.start([song.storeID], at: song.storeID, preferDownloads: false)
            holdSongsUntilStarted()
            seen = [video.id]
            try await fill(from: firstPage(of: chosen, video, song), upTo: Config.queueTarget)
        }
    }

    /// Plays favourites, a playlist or a saved queue.
    func play(_ list: SavedList, from song: AppleSong) {
        load { [self] in
            try await music.requestAccess()
            replaceQueue(with: list.songs, playing: song, from: QueueOrigin(title: list.name))
            music.start(list.songs.map(\.storeID), at: song.storeID, preferDownloads: list.kind == .download)
        }
    }

    /// Jumps to a song that's already in the queue.
    func play(_ song: AppleSong) {
        guard queue.contains(song) else { return }
        current = song
        waiting = []    // handed over with the rest of the queue
        hasStarted = true
        music.start(queue.map(\.storeID), at: song.storeID, preferDownloads: false)
    }

    /// Switches where recommendations come from. The song that's playing carries
    /// on, and only the songs after it are replaced.
    func use(_ newSource: RadioSource) {
        guard newSource != source else { return }
        source = newSource
        guard let seed = origin?.seed, starting == nil else { return }
        load { [self] in
            let page = try await firstPage(of: newSource, seed.video, seed.song)
            try Task.checkCancellation()
            guard let playing = current, let index = queue.firstIndex(of: playing) else { return }
            await music.removeAll(after: playing.storeID)
            try Task.checkCancellation()
            queue = Array(queue[...index])
            skipped = []
            waiting = []
            seen = [seed.video.id]
            origin?.source = newSource
            try await fill(from: page, upTo: queue.count + Config.queueTarget)
        }
    }

    // MARK: - Filling the queue

    /// Runs one job at a time: a new one replaces the last.
    private func load(_ work: @escaping @MainActor () async throws -> Void) {
        loading?.cancel()
        isLoading = true
        messages.text = nil
        loading = Task {
            do {
                try await work()
            } catch {
                if !Task.isCancelled { messages.report(error) }
            }
            guard !Task.isCancelled else { return }
            handOver()
            starting = nil
            isLoading = false
        }
    }

    private func replaceQueue(with songs: [AppleSong], playing song: AppleSong, from origin: QueueOrigin) {
        startWatch?.cancel()
        queue = songs
        current = song
        self.origin = origin
        starting = nil
        skipped = []
        waiting = []
        nextPage = nil
        hasStarted = true
    }

    private func firstPage(of source: RadioSource, _ video: YTSong, _ song: AppleSong) async throws -> RadioPage {
        guard let recommender = recommenders[source] else { throw AppError("\(source.rawValue) isn't available.") }
        return try await recommender.firstPage(from: video, playing: song)
    }

    /// Matches songs page by page until there are enough.
    private func fill(from firstPage: RadioPage, upTo target: Int) async throws {
        var page = firstPage
        while true {
            let new = page.songs.filter { seen.insert($0.id).inserted }
            for video in new { try await addMatch(for: video) }
            // A page with nothing new means YouTube is repeating itself.
            nextPage = new.isEmpty ? nil : page
            guard queue.count < target, let more = nextPage?.next else { return }
            page = try await more()
        }
    }

    private func addMatch(for video: YTSong) async throws {
        let match = try await matcher.match(video, urgent: false)
        try Task.checkCancellation()
        guard let match else {
            skipped.append(video)
            return
        }
        guard !queue.contains(where: { $0.id == match.id }) else { return }
        queue.append(match)
        waiting.append(match)
        // Early songs go straight in, so there's always a next one; later ones go in batches.
        if queue.count < 6 || waiting.count >= 5 { handOver() }
    }

    /// Gives waiting songs to the music player, but not before the first song is
    /// heard: changing the queue earlier can hold up the start.
    private func handOver() {
        guard hasStarted, !waiting.isEmpty else { return }
        music.append(waiting.map(\.storeID))
        waiting = []
    }

    private func holdSongsUntilStarted() {
        hasStarted = false
        let began = Date()
        startWatch = Task {
            for _ in 0..<100 where !Task.isCancelled {
                // A time longer than we've waited belongs to the song before this one.
                let waited = Date().timeIntervalSince(began) + 1
                if music.isPlaying, music.position > 0, music.position < waited { break }
                try? await Task.sleep(for: .milliseconds(200))
            }
            guard !Task.isCancelled else { return }
            hasStarted = true
            handOver()
            if music.currentID == nil, messages.text == nil {
                messages.text = "Apple Music didn't start the song. Check that it plays in the Music app."
            }
        }
    }

    private func refresh() {
        isPlaying = music.isPlaying
        if let id = music.currentID, let song = queue.first(where: { $0.storeID == id }) { current = song }
        topUp()
    }

    /// Adds more of the same radio when the queue is running low.
    private func topUp() {
        guard !isLoading, upNext.count < 10, let more = nextPage?.next else { return }
        load { [self] in try await fill(from: more(), upTo: queue.count + 25) }
    }
}
