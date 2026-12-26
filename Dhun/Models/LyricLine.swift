//  LyricLine.swift
//  Author: Prakritish Ghosh
//
//  One line of lyrics, or a stretch of music between lines.

struct LyricLine: Identifiable, Equatable, Sendable {
    let id: Int
    var time: Double?       // nil when the lyrics aren't synced
    var end = 0.0
    let text: String

    /// An intro or break with no singing.
    var isMusic: Bool { time != nil && text.isEmpty }
}
