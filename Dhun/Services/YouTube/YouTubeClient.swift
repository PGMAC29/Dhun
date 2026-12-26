//  YouTubeClient.swift
//  Author: Prakritish Ghosh
//
//  Sends requests the way YouTube's own websites do. This is not an official
//  API: if the app suddenly finds nothing, look here and in YouTubeParser.

import Foundation

actor YouTubeClient {
    enum Site {
        case music, main

        var origin: String { self == .music ? "https://music.youtube.com" : "https://www.youtube.com" }
        var clientName: String { self == .music ? "WEB_REMIX" : "WEB" }
        var clientVersion: String {
            guard self == .music else { return "2.20260708.00.00" }
            let today = Date().formatted(.iso8601.year().month().day().dateSeparator(.omitted))
            return "1.\(today).01.00"
        }
    }

    private let http: HTTPFetching
    private let credentials: CredentialStoring
    private var visitors: [Site: String] = [:]

    init(http: HTTPFetching, credentials: CredentialStoring) {
        self.http = http
        self.credentials = credentials
    }

    /// Call after signing in or out, so the old visitor isn't mixed with the new account.
    func forgetVisitor() { visitors = [:] }

    func post(_ endpoint: String, _ body: [String: any Sendable], on site: Site = .music,
              continuation: String? = nil) async throws -> JSON {
        let cookie = credentials.cookie
        let request = try makeRequest(endpoint, body, site: site, continuation: continuation, cookie: cookie)
        let (data, status) = try await http.fetch(request)
        if cookie != nil, status == 401 || status == 403 {
            throw AppError("YouTube didn't accept your sign-in. Sign out and sign in again.")
        }
        guard status == 200 else { throw AppError("YouTube refused the request (code \(status)).") }
        let json = try JSON(data: data)
        if let visitor = json["responseContext"]["visitorData"].string { visitors[site] = visitor }
        return json
    }

    private func makeRequest(_ endpoint: String, _ body: [String: any Sendable], site: Site,
                             continuation: String?, cookie: String?) throws -> URLRequest {
        let address = "\(site.origin)/youtubei/v1/\(endpoint)"
        let url: URL
        if let continuation {
            url = .make(address, ["alt": "json", "ctoken": continuation, "continuation": continuation])
        } else {
            url = .make(address, ["alt": "json"])
        }

        var payload = body.mapValues { $0 as Any }
        payload["context"] = [
            "client": [
                "clientName": site.clientName,
                "clientVersion": site.clientVersion,
                "hl": "en",
                "gl": Config.country.uppercased(),
            ],
            "user": [String: String](),
        ] as [String: Any]

        var request = URLRequest(url: url, timeoutInterval: 20)
        request.httpMethod = "POST"
        request.httpBody = try JSONSerialization.data(withJSONObject: payload)
        var headers = [
            "Content-Type": "application/json",
            "Origin": site.origin,
            "X-Origin": site.origin,
            "User-Agent": "Mozilla/5.0 (Windows NT 10.0; Win64; x64; rv:88.0) Gecko/20100101 Firefox/88.0",
        ]
        headers["X-Goog-Visitor-Id"] = visitors[site]
        if let cookie, let signature = YouTubeSignature.make(cookie: cookie, origin: site.origin) {
            request.httpShouldHandleCookies = false
            headers["Cookie"] = cookie
            headers["Authorization"] = signature
            headers["X-Goog-AuthUser"] = "0"
        }
        headers.forEach { request.setValue($0.value, forHTTPHeaderField: $0.key) }
        return request
    }
}
