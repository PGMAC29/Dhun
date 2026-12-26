//  LyricsStore.swift
//  Author: Prakritish Ghosh
//
//  Lyrics for the song that's playing.

import Foundation

@MainActor
final class LyricsStore: ObservableObject {
    enum State: Equatable {
        case loading
        case found([LyricLine])
        case missing(String)
    }

    @Published private(set) var state = State.loading
    private let source: LyricsFinding

    init(source: LyricsFinding) { self.source = source }

    func load(for song: AppleSong) async {
        state = .loading
        do {
            let lines = try await source.lyrics(for: song)
            try Task.checkCancellation()
            state = lines.isEmpty ? .missing("No lyrics found for this song.") : .found(lines)
        } catch {
            if !error.isCancellation { state = .missing("Couldn't load lyrics. \(error.localizedDescription)") }
        }
    }
}
