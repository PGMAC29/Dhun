//  HomeView.swift
//  Author: Prakritish Ghosh
//
//  The dashboard: your YouTube Music home page, as songs you can start a radio from.

import SwiftUI

struct HomeView: View {
    @EnvironmentObject private var home: HomeFeed
    @EnvironmentObject private var account: YouTubeAccount
    @EnvironmentObject private var recents: RecentSongs
    let play: (YTSong) -> Void
    @State private var showLogin = false
    @State private var showAbout = false

    var body: some View {
        ScrollView {
            LazyVStack(alignment: .leading, spacing: 26) {
                header
                if !account.isSignedIn { signInCard }
                if home.mood == nil, let hero = home.hero { HeroCard(song: hero, play: play).padding(.horizontal) }
                if !home.moods.isEmpty { moodRow }
                if home.mood == nil, !recents.songs.isEmpty {
                    SongShelf(title: "Jump back in", songs: recents.songs, play: play)
                }
                ForEach(home.sections) {
                    SongShelf(title: $0.title, songs: $0.songs, play: play).transition(.opacity)
                }
                if home.isLoading { fillers }
            }
            .padding(.vertical)
            .animation(.smooth, value: home.sections.map(\.id))
            .animation(.smooth, value: home.mood)
        }
        .background(Theme.background)
        .refreshable { home.load(mood: home.mood) }
        .sheet(isPresented: $showAbout) { AboutView() }
        .sheet(isPresented: $showLogin) { YouTubeLoginView() }
    }

    private var header: some View {
        HStack {
            VStack(alignment: .leading, spacing: 2) {
                Text(greeting).font(.system(.title3, design: .serif)).foregroundStyle(.secondary)
                Text(Config.userName).font(Theme.title(.largeTitle)).lineLimit(1).minimumScaleFactor(0.6)
            }
            Spacer()
            SourceToggle()
            profileMenu
        }
        .padding(.horizontal)
    }

    private var greeting: String {
        switch Calendar.current.component(.hour, from: Date()) {
        case 5..<12: "Good morning,"
        case 12..<17: "Good afternoon,"
        default: "Good evening,"
        }
    }

    private var profileMenu: some View {
        Menu {
            Button("About Dhun", systemImage: "info.circle") { showAbout = true }
            Divider()
            if account.isSignedIn {
                Button("Sign out of YouTube", role: .destructive) { Task { await account.signOut() } }
            } else {
                Button("Sign in to YouTube") { showLogin = true }
            }
        } label: {
            Text(Config.userName.prefix(1))
                .font(Theme.title(.title3))
                .foregroundStyle(Theme.onGold)
                .frame(width: 42, height: 42)
                .background(Theme.gold, in: Circle())
        }
        .accessibilityLabel("Account")
    }

    private var signInCard: some View {
        Button { showLogin = true } label: {
            VStack(alignment: .leading, spacing: 4) {
                Text("Make this page yours").font(.headline)
                Text("Sign in to YouTube to see what you listen to there.")
                    .font(.subheadline).foregroundStyle(.secondary)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding()
            .background(Theme.card, in: RoundedRectangle(cornerRadius: 16))
        }
        .buttonStyle(Pressable())
        .padding(.horizontal)
    }

    private var moodRow: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 10) {
                ForEach(home.moods) { mood in
                    let isChosen = mood == home.mood
                    Button { home.load(mood: isChosen ? nil : mood) } label: { Text(mood.name).chip(isOn: isChosen) }
                        .buttonStyle(Pressable())
                        .accessibilityAddTraits(isChosen ? .isSelected : [])
                }
            }
            .padding(.horizontal)
        }
    }

    @ViewBuilder private var fillers: some View {
        if home.sections.isEmpty, home.mood == nil {
            Filler(height: HeroCard.height, corner: 20).padding(.horizontal)
        }
        ForEach(0..<(home.sections.isEmpty ? 3 : 1), id: \.self) { _ in FillerShelf() }
    }
}
