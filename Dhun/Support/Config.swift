//  Config.swift
//  Author: Prakritish Ghosh
//
//  Settings to change before building your own copy.

enum Config {
    static let userName = "Prakritish"
    /// Two-letter country of your Apple account.
    static let country = "in"
    /// How alike two songs must be, from 0 to 1. Lower skips fewer songs; higher avoids wrong ones.
    static let minimumMatch = 0.75
    /// How many songs to line up before stopping.
    static let queueTarget = 50
}
