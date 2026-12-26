//  YouTubeParser.swift
//  Author: Prakritish Ghosh
//
//  Turns YouTube's JSON into the app's models. Nothing here uses the network.

import Foundation

enum YouTubeParser {
    // MARK: - Songs

    /// A row in YouTube Music's search results or home page.
    static func song(row: JSON) -> YTSong? {
        let columns = row["flexColumns"].array.map { $0["musicResponsiveListItemFlexColumnRenderer"]["text"] }
        guard columns.count > 1, let title = text(columns[0]) else { return nil }
        // On the home page the id can sit on the title's link instead.
        guard let id = row["playlistItemData"]["videoId"].string
                ?? columns[0].all("watchEndpoint").first?["videoId"].string else { return nil }
        // The second column reads "Artist & Artist • Album • 4:22".
        let details = text(columns[1]) ?? ""
        return YTSong(id: id, title: title, artists: artists(details),
                      seconds: seconds(details.components(separatedBy: "•").last ?? ""),
                      thumbnail: thumbnail(row["thumbnail"]))
    }

    /// A card on the home page. Albums, artists and playlists have no video id and are left out.
    static func song(card: JSON) -> YTSong? {
        let watch = card["navigationEndpoint"]["watchEndpoint"]
        guard let id = watch["videoId"].string, let title = text(card["title"]) else { return nil }
        let kind = watch["watchEndpointMusicSupportedConfigs"]["watchEndpointMusicConfig"]["musicVideoType"].string
        return YTSong(id: id, title: title, artists: artists(text(card["subtitle"]) ?? ""), seconds: 0,
                      isVideo: kind != nil && kind != "MUSIC_VIDEO_TYPE_ATV",
                      thumbnail: thumbnail(card["thumbnailRenderer"]))
    }

    /// A song in YouTube Music's queue.
    static func song(queueItem item: JSON) -> YTSong? {
        let wrapped = item["playlistPanelVideoWrapperRenderer"]["primaryRenderer"]
        let video = (wrapped.exists ? wrapped : item)["playlistPanelVideoRenderer"]
        guard !video["unplayableText"].exists, let id = video["videoId"].string,
              let title = text(video["title"]) else { return nil }
        return YTSong(id: id, title: title, artists: artists(text(video["longBylineText"]) ?? ""),
                      seconds: seconds(text(video["lengthText"]) ?? ""))
    }

    /// A video from the main YouTube site.
    static func video(_ row: JSON) -> YTSong? {
        guard let id = row["videoId"].string, let title = text(row["title"]) else { return nil }
        let channel = ["longBylineText", "shortBylineText", "ownerText"].lazy.compactMap { text(row[$0]) }.first
        return YTSong(id: id, title: title, artists: [channel ?? ""],
                      seconds: seconds(text(row["lengthText"]) ?? ""), isVideo: true)
    }

    // MARK: - Pages

    static func homePage(_ json: JSON) -> HomePage {
        guard let list = (json.all("sectionListRenderer") + json.all("sectionListContinuation")).first else {
            return HomePage()
        }
        let sections = list["contents"].array.compactMap { item -> HomeSection? in
            let shelf = item["musicCarouselShelfRenderer"]
            let songs = shelf["contents"].array.compactMap {
                song(row: $0["musicResponsiveListItemRenderer"]) ?? song(card: $0["musicTwoRowItemRenderer"])
            }
            guard songs.count > 1,
                  let title = text(shelf["header"]["musicCarouselShelfBasicHeaderRenderer"]["title"]) else { return nil }
            return HomeSection(title: title, songs: songs)
        }
        let moods = list["header"].all("chipCloudChipRenderer").compactMap { chip -> Mood? in
            guard let params = chip["navigationEndpoint"]["browseEndpoint"]["params"].string,
                  let name = text(chip["text"]), name != "Podcasts" else { return nil }
            return Mood(name: name, params: params)
        }
        return HomePage(sections: sections, moods: moods,
                        next: continuation(list, "nextContinuationData"),
                        signInRejected: signedIn(json) == false)
    }

    /// YouTube Music's queue, and the token for the rest of it.
    static func queue(_ json: JSON) -> (songs: [YTSong], next: String?) {
        guard let panel = (json.all("playlistPanelRenderer") + json.all("playlistPanelContinuation")).first else {
            return ([], nil)
        }
        return (panel["contents"].array.compactMap { song(queueItem: $0) },
                continuation(panel, "nextRadioContinuationData"))
    }

    /// The videos in a Mix, still as JSON because the last one links to the next page.
    static func mix(_ json: JSON) -> [JSON] {
        json["contents"]["twoColumnWatchNextResults"]["playlist"]["playlist"]["contents"].array
            .map { $0["playlistPanelVideoRenderer"] }.filter(\.exists)
    }

    /// The video id in a pasted YouTube link, if there is one.
    static func videoID(inLink text: String) -> String? {
        guard text.contains("youtu"),
              let found = text.range(of: "(?<=v=|youtu\\.be/|shorts/)[A-Za-z0-9_-]{11}",
                                     options: .regularExpression) else { return nil }
        return String(text[found])
    }

    // MARK: - Small pieces

    /// YouTube writes text either whole or in runs. Nil when it's empty.
    static func text(_ json: JSON) -> String? {
        let whole = json["simpleText"].string ?? json["runs"].array.compactMap { $0["text"].string }.joined()
        return whole.isEmpty ? nil : whole
    }

    /// "Song • Arijit Singh & Mithoon • Aashiqui 2" → ["Arijit Singh", "Mithoon"]
    static func artists(_ byline: String) -> [String] {
        let parts = byline.components(separatedBy: "•").map { $0.trimmingCharacters(in: .whitespaces) }
        let names = parts.first { !["Song", "Video"].contains($0) } ?? ""
        return names.replacingOccurrences(of: " & ", with: ",").components(separatedBy: ",")
            .map { $0.trimmingCharacters(in: .whitespaces) }.filter { !$0.isEmpty }
    }

    /// "4:22" → 262, and 0 for anything that isn't a length.
    static func seconds(_ length: String) -> Double {
        let parts = length.trimmingCharacters(in: .whitespaces).components(separatedBy: ":")
        let numbers = parts.compactMap(Double.init)
        return numbers.count == parts.count ? numbers.reduce(0) { $0 * 60 + $1 } : 0
    }

    private static func thumbnail(_ json: JSON) -> String? {
        json["musicThumbnailRenderer"]["thumbnail"]["thumbnails"].array.last?["url"].string
    }

    private static func continuation(_ list: JSON, _ kind: String) -> String? {
        list["continuations"].array.lazy.compactMap { $0[kind]["continuation"].string }.first
    }

    /// Whether YouTube recognised the account; nil if it didn't say.
    private static func signedIn(_ json: JSON) -> Bool? {
        json["responseContext"]["serviceTrackingParams"].array.flatMap { $0["params"].array }
            .first { $0["key"].string == "logged_in" }?["value"].string.map { $0 == "1" }
    }
}
