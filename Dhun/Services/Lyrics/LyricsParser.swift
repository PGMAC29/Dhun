//  LyricsParser.swift
//  Author: Prakritish Ghosh
//
//  Reads lyrics files, and works out which stretches are only music.

import Foundation

enum LyricsParser {
    private static let shortestBreak = 3.0
    private static let shortestIntro = 4.0

    static func plain(_ text: String) -> [LyricLine] {
        guard !text.isEmpty else { return [] }
        return text.components(separatedBy: "\n").enumerated().map { LyricLine(id: $0.offset, text: $0.element) }
    }

    /// Reads lines like "[01:23.45] words".
    static func synced(_ text: String) -> [LyricLine] {
        let rows = text.components(separatedBy: "\n").compactMap(row)
        var lines: [LyricLine] = []
        func add(_ start: Double, _ end: Double, _ words: String) {
            lines.append(LyricLine(id: lines.count, time: start, end: end, text: words))
        }

        if let first = rows.first, first.time >= shortestIntro { add(0, first.time, "") }
        for (index, row) in rows.enumerated() {
            let next = index + 1 < rows.count ? rows[index + 1].time : row.time + 6
            guard !row.words.isEmpty else {
                if next - row.time >= shortestBreak { add(row.time, next, "") }
                continue
            }
            // A long wait after a line is mostly music, even if the file doesn't say so.
            let sung = row.time + (Double(row.words.words.count) * 0.5).limited(to: 2.5...6)
            let hasBreak = next - sung >= 5
            add(row.time, hasBreak ? sung : next, row.words)
            if hasBreak { add(sung, next, "") }
        }
        return lines
    }

    private static func row(_ line: String) -> (time: Double, words: String)? {
        guard line.hasPrefix("["), let close = line.firstIndex(of: "]") else { return nil }
        let stamp = line[line.index(after: line.startIndex)..<close].components(separatedBy: ":")
        guard stamp.count == 2, let minutes = Double(stamp[0]), let seconds = Double(stamp[1]) else { return nil }
        let words = line[line.index(after: close)...].trimmingCharacters(in: .whitespaces)
        return (minutes * 60 + seconds, words == "♪" ? "" : words)
    }
}
