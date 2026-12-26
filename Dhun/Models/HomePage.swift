//  HomePage.swift
//  Author: Prakritish Ghosh
//
//  The parts of a YouTube Music home page that Dhun shows.

/// One row of songs, such as "Listen again".
struct HomeSection: Identifiable, Sendable {
    let title: String
    let songs: [YTSong]
    var id: String { title }
}

/// A filter from the top of the page, such as "Workout".
struct Mood: Identifiable, Hashable, Sendable {
    let name: String
    let params: String
    var id: String { name }
}

struct HomePage: Sendable {
    var sections: [HomeSection] = []
    var moods: [Mood] = []
    var next: String?
    /// True when a sign-in was sent but YouTube didn't recognise it.
    var signInRejected = false
}
