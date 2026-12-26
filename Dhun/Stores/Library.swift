//  Library.swift
//  Author: Prakritish Ghosh
//
//  Favourites, playlists and saved queues.

import Foundation

@MainActor
final class Library: ObservableObject {
    @Published private(set) var lists: [SavedList] {
        didSet { save() }
    }
    /// From 0 to 1 while a queue is being saved.
    @Published private(set) var progress: Double?

    private let file: URL
    private let exporter: PlaylistExporting
    private let messages: Messages

    init(exporter: PlaylistExporting, messages: Messages,
         file: URL = .applicationSupportDirectory.appending(path: "library.json")) {
        self.exporter = exporter
        self.messages = messages
        self.file = file
        let saved = (try? Data(contentsOf: file)).flatMap { try? JSONDecoder().decode([SavedList].self, from: $0) }
        lists = saved ?? [SavedList(name: "Favourites", kind: .favourites)]
    }

    var playlists: [SavedList] { lists.filter { $0.kind == .playlist } }

    func isFavourite(_ song: AppleSong) -> Bool {
        lists.contains { $0.kind == .favourites && $0.contains(song) }
    }

    func toggleFavourite(_ song: AppleSong) {
        guard let index = lists.firstIndex(where: { $0.kind == .favourites }) else { return }
        if isFavourite(song) {
            lists[index].songs.removeAll { $0.id == song.id }
        } else {
            lists[index].songs.insert(song, at: 0)
        }
    }

    func createPlaylist(_ name: String, with song: AppleSong) {
        let list = SavedList(name: name, kind: .playlist)
        lists.append(list)
        add(song, to: list)
    }

    func add(_ song: AppleSong, to list: SavedList) {
        guard let index = place(of: list), !lists[index].contains(song) else { return }
        lists[index].songs.append(song)
        Task {
            do {
                let refused = try await exporter.export([song], to: list, progress: { _ in })
                if refused > 0 { messages.text = "Added in Dhun, but Apple Music didn't accept this song." }
            } catch {
                messages.report(error)
            }
        }
    }

    func removeSongs(at offsets: IndexSet, from list: SavedList) {
        guard let index = place(of: list) else { return }
        lists[index].songs.remove(atOffsets: offsets)
    }

    func removeLists(at offsets: IndexSet) {
        let unwanted = Set(offsets.map { lists[$0].id })
        lists.removeAll { unwanted.contains($0.id) && $0.kind != .favourites }
    }

    /// Saves songs as an Apple Music playlist. Returns how many were added.
    func saveQueue(_ songs: [AppleSong], name: String) async throws -> Int {
        let list = SavedList(name: name, kind: .download, songs: songs)
        progress = 0
        defer { progress = nil }
        let refused = try await exporter.export(songs, to: list) { progress = $0 }
        guard refused < songs.count else {
            throw AppError("Apple Music didn't accept these songs. Turn on Sync Library in Settings > Apps > Music.")
        }
        lists.append(list)
        return songs.count - refused
    }

    private func place(of list: SavedList) -> Int? { lists.firstIndex { $0.id == list.id } }

    private func save() {
        do {
            try FileManager.default.createDirectory(at: file.deletingLastPathComponent(), withIntermediateDirectories: true)
            try JSONEncoder().encode(lists).write(to: file, options: .atomic)
        } catch {
            messages.report(error)
        }
    }
}
