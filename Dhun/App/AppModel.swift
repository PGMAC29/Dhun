//  AppModel.swift
//  Author: Prakritish Ghosh
//
//  Builds every service and store once, and connects them. This is the only
//  place that chooses real services.

import Foundation

@MainActor
final class AppModel: ObservableObject {
    let messages = Messages()
    let recents = RecentSongs()
    let account: YouTubeAccount
    let home: HomeFeed
    let search: SongSearch
    let player: RadioPlayer
    let library: Library
    let lyrics: LyricsStore

    init() {
        let http = URLSession.shared
        let messages = self.messages
        let credentials = KeychainCredentials()
        let youtube = YouTubeClient(http: http, credentials: credentials)
        let youtubeSearch = YouTubeSearch(client: youtube)
        let youtubeMusic = YouTubeMusicRadio(client: youtube)
        let matcher = AppleMatcher(catalog: AppleCatalog(http: http))

        account = YouTubeAccount(credentials: credentials, client: youtube)
        home = HomeFeed(source: YouTubeHome(client: youtube, credentials: credentials), messages: messages)
        search = SongSearch(source: youtubeSearch, matcher: matcher, messages: messages)
        player = RadioPlayer(
            music: AppleMusicPlayer(),
            matcher: matcher,
            recommenders: [
                .mix: FallbackRadio(
                    first: YouTubeMixRadio(client: youtube, search: youtubeSearch),
                    backup: youtubeMusic,
                    onFallback: { @MainActor in
                        messages.text = "YouTube didn't give a Mix for this song, so this is YouTube Music's queue."
                    }
                ),
                .music: youtubeMusic,
            ],
            recents: recents,
            messages: messages
        )
        library = Library(exporter: AppleMusicLibrary(), messages: messages)
        lyrics = LyricsStore(source: LRCLIBLyrics(http: http))
    }
}
