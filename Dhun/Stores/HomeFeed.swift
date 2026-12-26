//  HomeFeed.swift
//  Author: Prakritish Ghosh
//
//  What the Home screen shows.

import Foundation

@MainActor
final class HomeFeed: ObservableObject {
    @Published private(set) var sections: [HomeSection] = []
    @Published private(set) var moods: [Mood] = []
    @Published private(set) var mood: Mood?
    @Published private(set) var hero: YTSong?
    @Published private(set) var isLoading = false

    private let morePages = 3
    private let source: HomePageLoading
    private let messages: Messages
    private var work: Task<Void, Never>?

    init(source: HomePageLoading, messages: Messages) {
        self.source = source
        self.messages = messages
    }

    /// Shows the first part of the page at once, then adds the rest.
    func load(mood: Mood? = nil) {
        work?.cancel()
        if mood != self.mood { sections = [] }
        self.mood = mood
        isLoading = true
        work = Task {
            do {
                try await loadPages(mood: mood)
            } catch {
                messages.report(error)
            }
            if !Task.isCancelled { isLoading = false }
        }
    }

    private func loadPages(mood: Mood?) async throws {
        var page = try await source.page(mood: mood, next: nil)
        try Task.checkCancellation()
        sections = page.sections
        if mood == nil {
            moods = page.moods
            hero = page.sections.first?.songs.randomElement()
        }
        if page.signInRejected {
            messages.text = "YouTube doesn't recognise your sign-in any more. Sign out and sign in again."
        }
        for _ in 0..<morePages {
            guard let next = page.next else { return }
            page = try await source.page(mood: mood, next: next)
            try Task.checkCancellation()
            let shown = Set(sections.map(\.id))
            sections += page.sections.filter { !shown.contains($0.id) }
        }
    }
}
