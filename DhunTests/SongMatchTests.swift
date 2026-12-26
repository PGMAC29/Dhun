//  SongMatchTests.swift
//  Author: Prakritish Ghosh

import XCTest
@testable import Dhun

final class SongMatchTests: XCTestCase {
    func testFilmSongMatchesWhenArtistsAreInADifferentOrder() {
        let song = YTSong(id: "1", title: "Tum Hi Ho", artists: ["Arijit Singh", "Mithoon"], seconds: 262)
        XCTAssertTrue(matches(song, .make("Tum Hi Ho (From \"Aashiqui 2\")", by: "Mithoon & Arijit Singh", 262)))
    }

    func testOtherVersionsAreRejected() {
        let live = YTSong(id: "1", title: "Fix You", artists: ["Coldplay"], seconds: 295)
        XCTAssertFalse(matches(live, .make("Fix You (Live)", by: "Coldplay", 296)))
        let remix = YTSong(id: "2", title: "Closer (Remix)", artists: ["The Chainsmokers"], seconds: 244)
        XCTAssertFalse(matches(remix, .make("Closer", by: "The Chainsmokers", 244)))
    }

    func testCoverByAnotherArtistIsRejected() {
        let song = YTSong(id: "1", title: "Hallelujah", artists: ["Jeff Buckley"], seconds: 413)
        XCTAssertFalse(matches(song, .make("Hallelujah", by: "Pentatonix", 268)))
    }

    func testTitleContainingAVersionWordStillMatches() {
        let song = YTSong(id: "1", title: "Live Forever", artists: ["Oasis"], seconds: 276)
        XCTAssertTrue(matches(song, .make("Live Forever", by: "Oasis", 276)))
    }

    func testMessyVideoTitlesMatch() {
        let artistFirst = video("Akull - Laal Bindi", channel: "Universal Music India", 199)
        XCTAssertTrue(matches(artistFirst, .make("Laal Bindi", by: "Akull", 198)))

        let filmOnly = video("Lat Lag Gayee | Race 2 | Saif Ali Khan", channel: "Tips", 247)
        XCTAssertTrue(matches(filmOnly, .make("Lat Lag Gayee", by: "Pritam", 262,
                                              album: "Race 2 (Original Motion Picture Soundtrack)")))
    }

    func testVideoWithSameTitleButNothingElseInCommonIsRejected() {
        let song = video("Akull - Laal Bindi", channel: "Universal Music India", 199)
        XCTAssertFalse(matches(song, .make("Laal Bindi", by: "Someone Else", 150, album: "Other")))
    }

    func testBestPicksTheClosestLength() {
        let song = YTSong(id: "1", title: "Kesariya", artists: ["Arijit Singh"], seconds: 268)
        let found = [AppleSong.make("Kesariya", by: "Arijit Singh", 290, id: 1),
                     AppleSong.make("Kesariya", by: "Arijit Singh", 268, id: 2)]
        XCTAssertEqual(SongMatch.best(for: song, in: found)?.id, 2)
    }

    func testSearchTermsNameTheArtistOnTopicChannels() {
        let song = video("Right Now Now", channel: "Wajid Ali - Topic", 247)
        XCTAssertEqual(SongMatch.searchTerms(for: song).first, "right now now Wajid Ali")
    }

    private func matches(_ song: YTSong, _ apple: AppleSong) -> Bool {
        SongMatch.accepts(SongMatch.score(song, apple))
    }

    private func video(_ title: String, channel: String, _ seconds: Double) -> YTSong {
        YTSong(id: "v", title: title, artists: [channel], seconds: seconds, isVideo: true)
    }
}
