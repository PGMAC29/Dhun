//  MiniPlayer.swift
//  Author: Prakritish Ghosh
//
//  The small player above the tabs.

import SwiftUI

struct MiniPlayer: View {
    @EnvironmentObject private var player: RadioPlayer
    let open: () -> Void

    var body: some View {
        ZStack {
            if let song = player.current {
                HStack(spacing: 14) {
                    SongRow(song: song)
                    PlayPauseButton()
                    IconButton(name: "Next", icon: "forward.fill", size: .title3) { player.next() }
                }
                .buttonStyle(Pressable())
                .padding(8)
                .background(.regularMaterial, in: RoundedRectangle(cornerRadius: 16, style: .continuous))
                .padding(.horizontal, 10)
                .padding(.bottom, 6)
                .contentShape(Rectangle())
                .onTapGesture(perform: open)
                .transition(.move(edge: .bottom).combined(with: .opacity))
            }
        }
        .animation(.smooth, value: player.current)
    }
}
