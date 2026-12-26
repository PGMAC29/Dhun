//  SongMatch.swift
//  Author: Prakritish Ghosh
//
//  The rules that decide whether a YouTube song and an Apple Music song are the
//  same recording. Title counts for 45%, artist for 30% and length for 25%.

import Foundation

enum SongMatch {
    // MARK: - Scoring

    static func best(for song: YTSong, in found: [AppleSong]) -> AppleSong? {
        found.map { (song: $0, score: score(song, $0)) }
            .filter { accepts($0.score) }
            .max { $0.score < $1.score }?.song
    }

    /// Allows for rounding right at the limit.
    static func accepts(_ score: Double) -> Bool { score >= Config.minimumMatch - 0.001 }

    /// From 0 to 1. A live, remixed or cover version never matches the plain one.
    static func score(_ yt: YTSong, _ apple: AppleSong) -> Double {
        guard TitleText.versions(yt.title) == TitleText.versions(apple.trackName) else { return 0 }
        return yt.isVideo ? videoScore(yt, apple) : songScore(yt, apple)
    }

    private static func songScore(_ yt: YTSong, _ apple: AppleSong) -> Double {
        let title = Similarity.ratio(TitleText.core(yt.title), TitleText.core(apple.trackName))
        let artist = artistScore(yt.artists, apple.artistName)
        guard title >= 0.6, artist >= 0.5 else { return 0 }
        return total(title: title, artist: artist, length: lengthScore(yt, apple, zeroAt: 30))
    }

    /// Video titles mix song, film, actors and singers in any order, so check
    /// each part of the title, then look for the artist or film anywhere in it.
    private static func videoScore(_ yt: YTSong, _ apple: AppleSong) -> Double {
        let wanted = TitleText.core(apple.trackName)
        let artist = videoArtistScore(yt, apple, title: wanted)
        let parts = TitleText.parts(yt.title)
        var title = parts.map { Similarity.ratio($0, wanted) }.max() ?? 0
        let isDistinct = wanted.contains(" ") || wanted.count >= 6
        if title < 0.9, artist >= 0.9, isDistinct, parts.contains(where: { $0.hasPhrase(wanted) }) {
            title = 0.9
        }
        guard title >= 0.8 else { return 0 }
        // Videos often have intros, so length counts more gently.
        return total(title: title, artist: artist, length: lengthScore(yt, apple, zeroAt: 60))
    }

    private static func total(title: Double, artist: Double, length: Double) -> Double {
        0.45 * title + 0.30 * artist + 0.25 * length
    }

    /// Best overlap of any credited artist: film songs list singers and
    /// composers in different orders on the two services.
    static func artistScore(_ names: [String], _ credit: String) -> Double {
        let credited = TitleText.names(credit)
        return names.map(TitleText.plain).filter { !$0.isEmpty }
            .flatMap { name in credited.map { Similarity.ratio(name, $0) } }.max() ?? 0
    }

    private static func videoArtistScore(_ yt: YTSong, _ apple: AppleSong, title: String) -> Double {
        let channel = yt.artists.joined(separator: " ").replacing(pattern: topicSuffix + "$", with: "")
        let everything = TitleText.plain("\(yt.title) \(channel)")
        if TitleText.names(apple.artistName).contains(where: { everything.hasPhrase($0) }) { return 1 }
        let album = TitleText.album(apple.collectionName ?? "")
        return album != title && everything.hasPhrase(album) ? 0.9 : 0.3
    }

    /// 1 within 3 seconds, falling to 0 at `limit`. Half when a length is unknown.
    private static func lengthScore(_ yt: YTSong, _ apple: AppleSong, zeroAt limit: Double) -> Double {
        guard yt.seconds > 0, let seconds = apple.seconds else { return 0.5 }
        let allowed = 3.0
        let gap = abs(yt.seconds - seconds)
        return gap <= allowed ? 1 : max(0, 1 - (gap - allowed) / (limit - allowed))
    }

    // MARK: - Searching

    /// "Artist - Topic" channels name the artist; record label channels don't.
    private static let topicSuffix = "\\s-\\sTopic"

    /// What to type into Apple's search, best first.
    static func searchTerms(for song: YTSong) -> [String] {
        guard song.isVideo else {
            return [([TitleText.core(song.title)] + song.artists.prefix(1)).joined(separator: " ")]
        }
        let sections = song.title.components(separatedBy: "|").map(TitleText.parts).filter { !$0.isEmpty }
        guard let first = sections.first else { return [TitleText.plain(song.title)] }
        let channel = song.artists.first ?? ""
        let artist = channel.replacing(pattern: topicSuffix + "$", with: "")
        let main = (first + (artist == channel ? [] : [artist])).joined(separator: " ")
        var backup = first[0]
        if backup == main, sections.count > 1 { backup += " " + sections[1][0] }
        return backup == main ? [main] : [main, backup]
    }
}
