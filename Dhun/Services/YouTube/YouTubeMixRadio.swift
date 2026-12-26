//  YouTubeMixRadio.swift
//  Author: Prakritish Ghosh
//
//  The "Mix" that youtube.com shows beside a video.

struct YouTubeMixRadio: Recommending {
    let client: YouTubeClient
    let search: YouTubeSearch

    func firstPage(from video: YTSong, playing song: AppleSong) async throws -> RadioPage {
        let id = try await videoID(for: video, playing: song)
        return try page(try await client.mix(of: id), list: YouTubeClient.mixList(id), leavingOut: id)
    }

    /// A Mix depends on the exact video, so use the one YouTube's own search puts first.
    private func videoID(for video: YTSong, playing song: AppleSong) async throws -> String {
        if video.isVideo { return video.id }
        let found = try await search.videos(matching: "\(video.title) \(video.displaySubtitle)")
        return found.first { SongMatch.accepts(SongMatch.score($0, song)) }?.id ?? video.id
    }

    private func page(_ rows: [JSON], list: String, leavingOut seed: String) throws -> RadioPage {
        guard let last = rows.last, let lastID = last["videoId"].string else {
            throw AppError("YouTube has no Mix for this song.")
        }
        let link = last["navigationEndpoint"]["watchEndpoint"]
        let index = link["index"].int ?? rows.count
        let params = link["params"].string ?? "OAE%3D"
        return RadioPage(
            songs: rows.compactMap(YouTubeParser.video).filter { $0.id != seed },
            next: {
                let more = try await client.mix(list, [
                    "videoId": lastID, "playlistIndex": index, "index": index, "params": params,
                ])
                return try page(more, list: list, leavingOut: seed)
            }
        )
    }
}

extension YouTubeClient {
    static func mixList(_ videoID: String) -> String { "RD" + videoID }

    func mix(of videoID: String) async throws -> [JSON] {
        try await mix(Self.mixList(videoID), ["videoId": videoID])
    }

    func mix(_ list: String, _ details: [String: any Sendable]) async throws -> [JSON] {
        var body = details
        body["playlistId"] = list
        return YouTubeParser.mix(try await post("next", body, on: .main))
    }
}
