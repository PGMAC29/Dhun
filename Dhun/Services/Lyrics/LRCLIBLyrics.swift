//  LRCLIBLyrics.swift
//  Author: Prakritish Ghosh
//
//  Lyrics from LRCLIB, a free community database. Apple doesn't share Apple
//  Music's own lyrics with other apps.

import Foundation

struct LRCLIBLyrics: LyricsFinding {
    private struct Entry: Decodable {
        let trackName: String?
        let artistName: String?
        let duration: Double?
        let plainLyrics: String?
        let syncedLyrics: String?
    }

    let http: HTTPFetching

    func lyrics(for song: AppleSong) async throws -> [LyricLine] {
        let title = TitleText.core(song.trackName)
        let artists = TitleText.names(song.artistName)
        let searches: [KeyValuePairs<String, String>] = [
            ["q": ([title] + artists.prefix(1)).joined(separator: " ")],
            ["track_name": title],
        ]
        for query in searches {
            let entries = try await search(query).filter {
                Similarity.ratio(TitleText.core($0.trackName ?? ""), title) >= 0.8
                    && SongMatch.artistScore(artists, $0.artistName ?? "") >= 0.6
            }
            let lines = Self.best(entries, length: song.seconds ?? 0)
            if !lines.isEmpty { return lines }
        }
        return []
    }

    /// Synced lyrics only line up with the same recording, so its length must agree.
    private static func best(_ entries: [Entry], length: Double) -> [LyricLine] {
        let sorted = entries.map { (entry: $0, gap: abs(($0.duration ?? 0) - length)) }.sorted { $0.gap < $1.gap }
        let synced = sorted.lazy.filter { $0.gap <= 3 }.map { LyricsParser.synced($0.entry.syncedLyrics ?? "") }
        let plain = sorted.lazy.map { LyricsParser.plain($0.entry.plainLyrics ?? "") }
        return synced.first(where: { !$0.isEmpty }) ?? plain.first(where: { !$0.isEmpty }) ?? []
    }

    private func search(_ query: KeyValuePairs<String, String>) async throws -> [Entry] {
        var request = URLRequest(url: .make("https://lrclib.net/api/search", query), timeoutInterval: 15)
        request.setValue("Dhun personal iPhone app", forHTTPHeaderField: "User-Agent")
        let (body, status) = try await http.fetch(request)
        guard status == 200 else { throw AppError("The lyrics service isn't answering right now.") }
        return try JSONDecoder().decode([Entry].self, from: body)
    }
}
