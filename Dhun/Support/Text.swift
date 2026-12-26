//  Text.swift
//  Author: Prakritish Ghosh
//
//  Small text helpers.

import Foundation

extension String {
    var words: [String] { split(whereSeparator: \.isWhitespace).map(String.init) }

    func replacing(pattern: String, with replacement: String) -> String {
        replacingOccurrences(of: pattern, with: replacement, options: .regularExpression)
    }

    /// Every part of the text that fits a regular expression.
    func parts(matching pattern: String) -> [String] {
        var found: [String] = [], start = startIndex
        while let match = range(of: pattern, options: .regularExpression, range: start..<endIndex), !match.isEmpty {
            found.append(String(self[match]))
            start = match.upperBound
        }
        return found
    }

    /// Whether whole words appear in this order.
    func hasPhrase(_ phrase: String) -> Bool {
        !phrase.isEmpty && " \(self) ".contains(" \(phrase) ")
    }
}

extension Double {
    /// 262 → "4:22"
    var clock: String { String(format: "%d:%02d", Int(self) / 60, Int(self) % 60) }

    func limited(to range: ClosedRange<Double>) -> Double { min(range.upperBound, max(range.lowerBound, self)) }
}
