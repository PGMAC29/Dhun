//  AppleCatalog.swift
//  Author: Prakritish Ghosh
//
//  Apple's public song search. It needs no developer account, but allows only
//  about 20 searches a minute.

import Foundation

struct AppleCatalog: Sendable {
    private struct Results: Decodable { let results: [AppleSong] }

    let http: HTTPFetching
    /// Leaves a few of the 20 free for urgent searches.
    private let limiter = RateLimiter(limit: 15, per: 61)

    init(http: HTTPFetching) { self.http = http }

    func search(_ term: String, urgent: Bool) async throws -> [AppleSong] {
        if urgent { await limiter.record() } else { try await limiter.wait() }
        let request = URLRequest(url: .make("https://itunes.apple.com/search", [
            "term": term, "country": Config.country, "entity": "song", "limit": "25",
        ]))
        var (body, status) = try await http.fetch(request)
        if !urgent, status == 403 || status == 429 {
            try await Task.sleep(for: .seconds(60))
            (body, status) = try await http.fetch(request)
        }
        guard status == 200 else {
            throw AppError("Apple's song search is busy (code \(status)). Wait a minute and try again.")
        }
        return try JSONDecoder().decode(Results.self, from: body).results
    }
}

/// Lets at most `limit` calls through in any `window` seconds.
actor RateLimiter {
    private let limit: Int
    private let window: TimeInterval
    private var calls: [Date] = []

    init(limit: Int, per window: TimeInterval) {
        self.limit = limit
        self.window = window
    }

    /// Counts a call that can't wait.
    func record() { calls.append(Date()) }

    func wait() async throws {
        dropOld()
        while calls.count >= limit, let oldest = calls.first {
            try await Task.sleep(for: .seconds(max(0.1, window - Date().timeIntervalSince(oldest))))
            dropOld()
        }
        record()
    }

    private func dropOld() { calls.removeAll { Date().timeIntervalSince($0) >= window } }
}
