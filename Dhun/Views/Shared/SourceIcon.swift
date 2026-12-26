//  SourceIcon.swift
//  Author: Prakritish Ghosh
//
//  Each site's own icon, loaded from the web rather than kept in the app.

import SwiftUI

struct SourceIcon: View {
    let source: RadioSource
    @State private var image: UIImage?

    private var address: URL {
        let site = source == .mix ? "www.youtube.com" : "music.youtube.com"
        return .make("https://www.google.com/s2/favicons", ["domain": site, "sz": "128"])
    }

    var body: some View {
        ZStack {
            if let image {
                Image(uiImage: image).resizable().scaledToFit()
            } else {
                // Shown offline, or until the icon arrives.
                Image(systemName: source == .mix ? "play.rectangle.fill" : "music.note")
                    .resizable().scaledToFit().foregroundStyle(.secondary)
            }
        }
        .task(id: source) {
            image = Pictures.ready(address)
            if image == nil { image = await Pictures.load(address) }
        }
        .accessibilityLabel(source.rawValue)
    }
}
