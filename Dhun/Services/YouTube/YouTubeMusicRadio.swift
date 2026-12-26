//  YouTubeMusicRadio.swift
//  Author: Prakritish Ghosh
//
//  The queue YouTube Music shows when you press play on a song.

struct YouTubeMusicRadio: Recommending {
    let client: YouTubeClient

    func firstPage(from video: YTSong, playing song: AppleSong) async throws -> RadioPage {
        let config: [String: any Sendable] = [
            "hasPersistentPlaylistPanel": true, "musicVideoType": "MUSIC_VIDEO_TYPE_ATV",
        ]
        let page = try await load([
            "videoId": video.id,
            "playlistId": "RDAMVM" + video.id,
            "watchEndpointMusicSupportedConfigs": ["watchEndpointMusicConfig": config],
            "tunerSettingValue": "AUTOMIX_SETTING_NORMAL",
        ])
        guard !page.songs.isEmpty else { throw AppError("YouTube Music has no queue for this song.") }
        return page
    }

    private func load(_ details: [String: any Sendable], continuation: String? = nil) async throws -> RadioPage {
        var body = details
        body["enablePersistentPlaylistPanel"] = true
        body["isAudioOnly"] = true
        let (songs, token) = YouTubeParser.queue(try await client.post("next", body, continuation: continuation))
        guard let token else { return RadioPage(songs: songs, next: nil) }
        return RadioPage(songs: songs, next: { try await load([:], continuation: token) })
    }
}
