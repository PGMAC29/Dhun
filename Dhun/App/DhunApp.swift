//  DhunApp.swift
//  Author: Prakritish Ghosh
//
//  Dhun: YouTube's taste, Apple Music's sound.

import SwiftUI

@main
struct DhunApp: App {
    @StateObject private var model = AppModel()

    var body: some Scene {
        WindowGroup {
            ContentView()
                .environmentObject(model.messages)
                .environmentObject(model.recents)
                .environmentObject(model.account)
                .environmentObject(model.home)
                .environmentObject(model.search)
                .environmentObject(model.player)
                .environmentObject(model.library)
                .environmentObject(model.lyrics)
        }
    }
}
