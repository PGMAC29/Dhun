//  ParserTests.swift
//  Author: Prakritish Ghosh

import XCTest
@testable import Dhun

final class ParserTests: XCTestCase {
    // MARK: - YouTube

    func testReadsLengths() {
        XCTAssertEqual(YouTubeParser.seconds("4:22"), 262)
        XCTAssertEqual(YouTubeParser.seconds("1:02:03"), 3723)
        XCTAssertEqual(YouTubeParser.seconds("12M views"), 0)
    }

    func testReadsArtists() {
        XCTAssertEqual(YouTubeParser.artists("Song • Arijit Singh & Mithoon • Aashiqui 2"), ["Arijit Singh", "Mithoon"])
    }

    func testFindsTheVideoInALink() {
        XCTAssertEqual(YouTubeParser.videoID(inLink: "https://www.youtube.com/watch?v=I__sgfKQK40&list=RD"), "I__sgfKQK40")
        XCTAssertEqual(YouTubeParser.videoID(inLink: "https://youtu.be/I__sgfKQK40"), "I__sgfKQK40")
        XCTAssertNil(YouTubeParser.videoID(inLink: "ek dafaa chinnamma"))
    }

    func testReadsAMix() throws {
        let json = try JSON(data: Data("""
        {"contents": {"twoColumnWatchNextResults": {"playlist": {"playlist": {"contents": [
          {"playlistPanelVideoRenderer": {"videoId": "abc", "title": {"simpleText": "Laal Bindi"},
            "longBylineText": {"runs": [{"text": "Akull"}]}, "lengthText": {"simpleText": "3:19"}}},
          {"somethingElse": {}}
        ]}}}}}
        """.utf8))
        let songs = YouTubeParser.mix(json).compactMap(YouTubeParser.video)
        XCTAssertEqual(songs, [YTSong(id: "abc", title: "Laal Bindi", artists: ["Akull"], seconds: 199, isVideo: true)])
    }

    // MARK: - Lyrics

    func testMarksIntrosAndBreaksAsMusic() {
        let lines = LyricsParser.synced("[00:10.00] First line\n[00:13.00] Second line\n[00:40.00] Third line")
        XCTAssertEqual(lines.map(\.isMusic), [true, false, false, true, false])
        XCTAssertEqual(lines.first?.end, 10)
        XCTAssertEqual(lines.map(\.id), Array(0..<5))
    }

    func testPlainLyricsHaveNoTimes() {
        let lines = LyricsParser.plain("One\n\nTwo")
        XCTAssertEqual(lines.map(\.text), ["One", "", "Two"])
        XCTAssertTrue(lines.allSatisfy { $0.time == nil && !$0.isMusic })
    }
}
