//  TitleText.swift
//  Author: Prakritish Ghosh
//
//  Cleans up song titles and artist names so they can be compared.

import Foundation

enum TitleText {
    private static let brackets = "[(\\[].*?[)\\]]"
    private static let dash = "\\s[-–]\\s"
    private static let noise = ["official", "music", "lyrics?", "lyrical", "full", "hd", "4k", "video", "audio",
                                "songs?", "visuali[sz]er"]
    private static let videoNoise = noise + ["hq", "8k", "with", "title", "track", "promo", "exclusive", "latest",
                                             "new", "original", "ost"]

    /// Versions that are a different recording from the plain track.
    private static let versionWords: Set<String> = [
        "live", "remix", "cover", "karaoke", "instrumental", "acoustic", "lofi",
        "slowed", "reverb", "sped", "unplugged", "reprise", "mashup", "8d",
    ]

    /// Lower case, without accents or punctuation.
    static func plain(_ text: String) -> String {
        text.folding(options: [.diacriticInsensitive, .caseInsensitive, .widthInsensitive], locale: nil)
            .replacingOccurrences(of: "lo-fi", with: "lofi")
            .replacingOccurrences(of: "&", with: " and ")
            .replacing(pattern: "[^\\p{L}\\p{M}\\p{N}\\s]", with: " ")
            .words.joined(separator: " ")
    }

    /// The title without brackets, "| extra", featured artists or words like "official".
    static func core(_ title: String) -> String {
        let main = title.replacing(pattern: brackets, with: " ").components(separatedBy: "|")[0]
            .replacing(pattern: "(?i)(\\s[-–]\\sfrom\\b|\\b(feat|ft)\\b).*$", with: "")
        let clean = plain(main)
        return [without(noise, clean), clean].first { !$0.isEmpty } ?? plain(title)
    }

    /// "Akull - Laal Bindi (Official Video) | Label" → ["akull", "laal bindi", "label"]
    static func parts(_ title: String) -> [String] {
        title.replacing(pattern: "(?i)\\b(feat|ft)\\b.*?(?=[|)\\]]|$)", with: " ")
            .replacing(pattern: brackets, with: " ")
            .replacing(pattern: "[|:]|" + dash, with: "|")
            .components(separatedBy: "|")
            .map { without(videoNoise, plain($0)) }.filter { !$0.isEmpty }
    }

    /// "Race 2 (Original Motion Picture Soundtrack)" → "race 2"
    static func album(_ name: String) -> String {
        let main = name.replacing(pattern: "(?i)" + dash + "(ep|single)$", with: "")
            .replacing(pattern: brackets, with: " ")
        return without(videoNoise, plain(main))
            .replacing(pattern: "\\s*\\b(motion picture soundtrack|soundtrack)\\b", with: "")
    }

    /// "Jigar Saraiya & Ash King" → ["jigar saraiya", "ash king"]
    static func names(_ credit: String) -> [String] {
        credit.replacing(pattern: "(?i)\\s*(,|&|\\bfeat\\.?|\\bx\\b)\\s*", with: "|")
            .components(separatedBy: "|").map(plain).filter { !$0.isEmpty }
    }

    /// Read only from brackets or after a dash or pipe, so a song actually
    /// called "Live Forever" isn't treated as a live take.
    static func versions(_ title: String) -> Set<String> {
        var extra = title.parts(matching: brackets)
        if let split = title.range(of: "\\s[-–|]\\s", options: .regularExpression) {
            extra.append(String(title[split.upperBound...]))
        }
        return Set(plain(extra.joined(separator: " ")).words).intersection(versionWords)
    }

    private static func without(_ unwanted: [String], _ text: String) -> String {
        text.replacing(pattern: "\\b(" + unwanted.joined(separator: "|") + ")\\b", with: " ")
            .words.joined(separator: " ")
    }
}

enum Similarity {
    /// From 0 to 1, by repeatedly taking the longest shared run.
    static func ratio(_ a: String, _ b: String) -> Double {
        let a = Array(a), b = Array(b)
        if a.isEmpty, b.isEmpty { return 1 }
        return 2 * Double(shared(a[...], b[...])) / Double(a.count + b.count)
    }

    private static func shared(_ a: ArraySlice<Character>, _ b: ArraySlice<Character>) -> Int {
        guard !a.isEmpty, !b.isEmpty else { return 0 }
        var size = 0, endA = a.startIndex, endB = b.startIndex
        var previous = [Int](repeating: 0, count: b.count + 1)
        for i in a.indices {
            var row = [Int](repeating: 0, count: b.count + 1)
            for (n, j) in b.indices.enumerated() where a[i] == b[j] {
                row[n + 1] = previous[n] + 1
                if row[n + 1] > size { (size, endA, endB) = (row[n + 1], i + 1, j + 1) }
            }
            previous = row
        }
        guard size > 0 else { return 0 }
        return size + shared(a[..<(endA - size)], b[..<(endB - size)]) + shared(a[endA...], b[endB...])
    }
}
