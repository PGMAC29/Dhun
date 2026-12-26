//  SongSearch.swift
//  Author: Prakritish Ghosh
//
//  Search results for the Search screen.

import Foundation

@MainActor
final class SongSearch: ObservableObject {
    enum Phase { case idle, searching, finished }

    @Published private(set) var results: [YTSong] = []
    @Published private(set) var phase = Phase.idle

    private let shortestQuery = 2
    private let source: SongSearching
    private let matcher: SongMatching
    private let messages: Messages
    private var warmUp: Task<Void, Never>?

    init(source: SongSearching, matcher: SongMatching, messages: Messages) {
        self.source = source
        self.matcher = matcher
        self.messages = messages
    }

    /// Call for every change to the text, cancelling the last call, so only the final text is searched.
    func run(_ query: String) async {
        warmUp?.cancel()
        guard query.count >= shortestQuery else {
            results = []
            phase = .idle
            return
        }
        do {
            try await Task.sleep(for: .milliseconds(350))
            phase = .searching
            let found = try await source.songs(matching: query)
            try Task.checkCancellation()
            results = found
            prepare(found.prefix(2))
        } catch {
            if error.isCancellation || Task.isCancelled { return }
            results = []
            messages.report(error)
        }
        phase = .finished
    }

    /// Once typing stops, look up the likeliest taps so they start sooner.
    private func prepare(_ likely: ArraySlice<YTSong>) {
        warmUp = Task {
            for song in likely {
                try? await Task.sleep(for: .seconds(1))
                if Task.isCancelled { return }
                _ = try? await matcher.match(song, urgent: true)
            }
        }
    }
}
