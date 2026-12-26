//  AppleMatcher.swift
//  Author: Prakritish Ghosh
//
//  Finds the Apple Music version of a YouTube song, and remembers it.

actor AppleMatcher: SongMatching {
    /// Longer videos are jukeboxes and concerts, not songs.
    private let longestVideo = 720.0
    private let catalog: AppleCatalog
    private let saved = SavedValue<[String: AppleSong]>(key: "matches-v1")
    private var known: [String: AppleSong]

    init(catalog: AppleCatalog) {
        self.catalog = catalog
        known = saved.load() ?? [:]
    }

    func match(_ song: YTSong, urgent: Bool) async throws -> AppleSong? {
        if let match = known[song.id] { return match }
        if song.isVideo, song.seconds > longestVideo { return nil }
        for term in SongMatch.searchTerms(for: song) {
            let found = try await catalog.search(term, urgent: urgent)
            if let match = SongMatch.best(for: song, in: found) {
                known[song.id] = match
                saved.save(known)
                return match
            }
        }
        return nil
    }
}
