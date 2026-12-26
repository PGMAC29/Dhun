//  SourceToggle.swift
//  Author: Prakritish Ghosh
//
//  Switches recommendations between YouTube Mix and YouTube Music.

import SwiftUI

struct SourceToggle: View {
    @EnvironmentObject private var player: RadioPlayer
    @Namespace private var space

    var body: some View {
        HStack(spacing: 2) {
            ForEach(RadioSource.allCases) { option($0) }
        }
        .padding(3)
        .background(Color.primary.opacity(0.08), in: Capsule())
        .animation(.smooth(duration: 0.3), value: player.source)
        .sensoryFeedback(.selection, trigger: player.source)
    }

    private func option(_ source: RadioSource) -> some View {
        let isChosen = source == player.source
        return Button { player.use(source) } label: {
            SourceIcon(source: source)
                .frame(width: 22, height: 22)
                .opacity(isChosen ? 1 : 0.4)
                .frame(width: 44, height: 36)
                .background {
                    if isChosen {
                        Capsule().fill(Color.primary.opacity(0.16)).matchedGeometryEffect(id: "chosen", in: space)
                    }
                }
                .contentShape(Rectangle())
        }
        .buttonStyle(Pressable())
        .accessibilityLabel(source.rawValue)
        .accessibilityAddTraits(isChosen ? .isSelected : [])
    }
}
