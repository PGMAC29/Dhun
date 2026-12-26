//  HeroCard.swift
//  Author: Prakritish Ghosh
//
//  The big "Your mix" card at the top of Home.

import SwiftUI

struct HeroCard: View {
    static let height: CGFloat = 210
    let song: YTSong
    let play: (YTSong) -> Void

    var body: some View {
        Button { play(song) } label: {
            Color.clear
                .frame(height: Self.height)
                .overlay { RemoteImage(url: song.artwork) }
                .overlay {
                    LinearGradient(colors: [.clear, .black.opacity(0.85)], startPoint: .top, endPoint: .bottom)
                }
                .overlay(alignment: .bottomLeading) { caption }
                .clipShape(RoundedRectangle(cornerRadius: 20, style: .continuous))
                .contentShape(RoundedRectangle(cornerRadius: 20, style: .continuous))
        }
        .buttonStyle(Pressable())
    }

    private var caption: some View {
        HStack(alignment: .bottom) {
            VStack(alignment: .leading, spacing: 4) {
                Text("Your mix").font(Theme.title(.title)).foregroundStyle(.white)
                Text("Starting with \(song.title)")
                    .font(.subheadline).foregroundStyle(.white.opacity(0.8)).lineLimit(1)
            }
            Spacer()
            Image(systemName: "play.fill")
                .font(.title3)
                .foregroundStyle(Theme.onGold)
                .frame(width: 50, height: 50)
                .background(Theme.gold, in: Circle())
        }
        .padding()
    }
}
