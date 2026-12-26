//  HTTP.swift
//  Author: Prakritish Ghosh
//
//  The one place that talks to the network, behind a protocol so tests can replace it.

import Foundation

protocol HTTPFetching: Sendable {
    func fetch(_ request: URLRequest) async throws -> (body: Data, status: Int)
}

extension URLSession: HTTPFetching {
    func fetch(_ request: URLRequest) async throws -> (body: Data, status: Int) {
        let (body, response) = try await data(for: request)
        return (body, (response as? HTTPURLResponse)?.statusCode ?? 0)
    }
}

extension URL {
    /// Builds an address from a fixed base and query values. The base must be a valid URL.
    static func make(_ base: String, _ query: KeyValuePairs<String, String>) -> URL {
        var parts = URLComponents(string: base)!
        parts.queryItems = query.map { URLQueryItem(name: $0.key, value: $0.value) }
        return parts.url!
    }
}
