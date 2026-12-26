//  Pictures.swift
//  Author: Prakritish Ghosh
//
//  Pictures from the web, kept in memory and faded in.

import SwiftUI
import UIKit

/// Keeps pictures in memory, so they don't blink when a screen redraws.
enum Pictures {
    private static let cache: NSCache<NSURL, UIImage> = {
        let cache = NSCache<NSURL, UIImage>()
        cache.countLimit = 300
        return cache
    }()

    static func ready(_ url: URL?) -> UIImage? {
        guard let url else { return nil }
        return cache.object(forKey: url as NSURL)
    }

    static func load(_ url: URL) async -> UIImage? {
        if let image = ready(url) { return image }
        guard let (data, _) = try? await URLSession.shared.data(from: url),
              let image = await UIImage(data: data)?.byPreparingForDisplay() else { return nil }
        cache.setObject(image, forKey: url as NSURL)
        return image
    }
}

/// Fades from one picture to the next, with a shimmer until the first arrives.
struct RemoteImage: View {
    let url: URL?
    @State private var image: UIImage?
    @State private var failed = false

    init(url: URL?) {
        self.url = url
        _image = State(initialValue: Pictures.ready(url))
    }

    var body: some View {
        ZStack {
            if let image {
                Image(uiImage: image).resizable().scaledToFill().id(image).transition(.opacity)
            } else if failed || url == nil {
                Theme.filler.overlay { Image(systemName: "music.note").foregroundStyle(.secondary) }
            } else {
                Theme.filler.shimmer()
            }
        }
        .task(id: url) {
            guard let url else {
                image = nil
                return
            }
            failed = false
            let loaded = await Pictures.load(url)
            guard !Task.isCancelled else { return }
            if loaded == nil { failed = true }
            guard loaded !== image else { return }
            withAnimation(.easeInOut(duration: 0.35)) { image = loaded }
        }
    }
}

/// A square picture. Wide video thumbnails are cropped to the middle.
struct Artwork: View {
    let url: URL?
    var corner: CGFloat = 10

    var body: some View {
        Color.clear
            .aspectRatio(1, contentMode: .fit)
            .overlay { RemoteImage(url: url) }
            .clipShape(RoundedRectangle(cornerRadius: corner, style: .continuous))
    }
}
