//  AboutView.swift
//  Author: Prakritish Ghosh
//
//  The story behind Dhun. Edit the words in `story` to change it.

import SwiftUI

struct AboutView: View {
    @Environment(\.dismiss) private var dismiss

    private let story: [(icon: String, title: String, text: String)] = [
        ("heart", "Why I made this",
         "I love how Apple Music sounds, but YouTube has always known what I want to hear next. I was tired of choosing between the two, so I made an app that gives me both."),
        ("car", "Made for the road and the gym",
         "When I'm driving or in the middle of a set, I don't want to keep picking songs. With Dhun I choose one, and the rest follows."),
        ("music.note", "The name",
         "Dhun means “tune” in Hindi: the one that gets stuck in your head and stays there all day."),
        ("wand.and.stars", "How it works",
         "YouTube suggests what comes next. Dhun finds those same songs on Apple Music and plays them through my own subscription."),
        ("hands.clap", "Who made it",
         "Made by Prakritish Ghosh, built together with Claude. It went from an idea to a working app in one evening, on 26 December 2026."),
    ]

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 28) {
                    VStack(spacing: 10) {
                        Image("Logo")
                            .resizable()
                            .frame(width: 110, height: 110)
                            .clipShape(RoundedRectangle(cornerRadius: 25, style: .continuous))
                            .shadow(color: .black.opacity(0.2), radius: 14, y: 6)
                            .accessibilityHidden(true)
                        Text("Dhun").font(Theme.title(.largeTitle))
                        Text("YouTube's taste. Apple Music's sound.")
                            .font(.system(.body, design: .serif)).foregroundStyle(.secondary)
                    }

                    VStack(alignment: .leading, spacing: 24) {
                        ForEach(story, id: \.title) { part in
                            HStack(alignment: .top, spacing: 14) {
                                Image(systemName: part.icon)
                                    .font(.title3)
                                    .foregroundStyle(Theme.gold)
                                    .frame(width: 30)
                                    .accessibilityHidden(true)
                                VStack(alignment: .leading, spacing: 5) {
                                    Text(part.title).font(Theme.title(.title3))
                                    Text(part.text).foregroundStyle(.secondary).lineSpacing(3)
                                }
                            }
                        }
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)

                    Text("Lyrics come from LRCLIB. Dhun is a personal project and isn't connected to Apple, YouTube or Google.")
                        .font(.caption)
                        .foregroundStyle(.tertiary)
                        .multilineTextAlignment(.center)
                }
                .padding(24)
            }
            .background(Theme.background)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) { Button("Done") { dismiss() } }
            }
        }
        .tint(Theme.gold)
    }
}
