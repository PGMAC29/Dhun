//  ContentView.swift
//  Author: Prakritish Ghosh
//
//  The three tabs, and the mini player that sits above them.

import SwiftUI
import UIKit

struct ContentView: View {
    @EnvironmentObject private var player: RadioPlayer
    @EnvironmentObject private var home: HomeFeed
    @EnvironmentObject private var account: YouTubeAccount
    @State private var showPlayer = false

    var body: some View {
        TabView {
            tab("Home", "house.fill") {
                HomeView(play: { startRadio(from: $0) })
            }
            tab("Search", "magnifyingglass") {
                SearchView(play: { startRadio(from: $0) })
            }
            tab("Saved", "heart.fill") {
                LibraryView(play: { list, song in
                    player.play(list, from: song)
                    showPlayer = true
                })
            }
        }
        .tint(Theme.gold)
        .fullScreenCover(isPresented: $showPlayer) { PlayerView() }
        .overlay(alignment: .top) {
            if !showPlayer { Banner() }
        }
        .task { home.load() }
        .onChange(of: account.isSignedIn) { home.load() }
        .onChange(of: player.isLoading) { _, loading in
            // iOS pauses the app once the screen locks, which would stop the queue filling.
            UIApplication.shared.isIdleTimerDisabled = loading
        }
    }

    private func startRadio(from song: YTSong) {
        player.startRadio(from: song)
        showPlayer = true
    }

    private func tab<Content: View>(_ name: String, _ icon: String, content: () -> Content) -> some View {
        content()
            .safeAreaInset(edge: .bottom) { MiniPlayer(open: { showPlayer = true }) }
            .tabItem { Label(name, systemImage: icon) }
    }
}
