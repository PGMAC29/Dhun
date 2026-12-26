//  Controls.swift
//  Author: Prakritish Ghosh
//
//  Buttons and rows used on several screens.

import SwiftUI

/// Buttons that dip slightly when pressed.
struct Pressable: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .scaleEffect(configuration.isPressed ? 0.95 : 1)
            .opacity(configuration.isPressed ? 0.8 : 1)
            .animation(.smooth(duration: 0.2), value: configuration.isPressed)
    }
}

/// An icon with a full-size touch area and a name for VoiceOver.
struct IconButton: View {
    let name: String
    let icon: String
    let size: Font
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Image(systemName: icon)
                .font(size)
                .contentTransition(.symbolEffect(.replace))
                .frame(minWidth: 44, minHeight: 44)
                .contentShape(Rectangle())
        }
        .accessibilityLabel(name)
    }
}

struct PlayPauseButton: View {
    @EnvironmentObject private var player: RadioPlayer
    /// The big gold one, rather than a plain icon.
    var isProminent = false

    var body: some View {
        Button { player.togglePlay() } label: {
            Image(systemName: player.isPlaying ? "pause.fill" : "play.fill")
                .contentTransition(.symbolEffect(.replace))
                .font(isProminent ? .system(size: 28) : .title2)
                .foregroundStyle(isProminent ? Theme.onGold : Color.primary)
                .frame(width: isProminent ? 72 : 44, height: isProminent ? 72 : 44)
                .background(isProminent ? Theme.gold : Color.clear, in: Circle())
                .contentShape(Circle())
        }
        .accessibilityLabel(player.isPlaying ? "Pause" : "Play")
    }
}

struct SongRow: View {
    let song: any DisplayableSong

    var body: some View {
        HStack(spacing: 12) {
            Artwork(url: song.artwork, corner: 8).frame(width: 50, height: 50)
            VStack(alignment: .leading, spacing: 3) {
                Text(song.displayTitle).font(.body.weight(.medium)).lineLimit(1)
                Text(song.displaySubtitle).font(.subheadline).foregroundStyle(.secondary).lineLimit(1)
            }
            Spacer(minLength: 0)
        }
        .contentShape(Rectangle())
    }
}

extension View {
    /// A pill that turns gold when it's on.
    func chip(isOn: Bool) -> some View {
        font(.subheadline.weight(.medium))
            .fixedSize()
            .foregroundStyle(isOn ? Theme.onGold : Color.primary)
            .padding(.horizontal, 16)
            .padding(.vertical, 10)
            .background(isOn ? Theme.gold : Color.primary.opacity(0.1), in: Capsule())
    }
}
