//  DownloadSheet.swift
//  Author: Prakritish Ghosh
//
//  Saves part of the queue to Apple Music, where it can be downloaded.

import SwiftUI
import UIKit

struct DownloadSheet: View {
    @EnvironmentObject private var library: Library
    @Environment(\.dismiss) private var dismiss
    let songs: [AppleSong]
    let name: String
    @State private var count: Int
    @State private var saved: Int?
    @State private var problem: String?
    @State private var work: Task<Void, Never>?

    init(songs: [AppleSong], name: String) {
        self.songs = songs
        self.name = name
        _count = State(initialValue: Self.choices(upTo: songs.count).first ?? 0)
    }

    /// 10, 20, 30 and 50, or everything that's ready if the queue falls between them.
    static func choices(upTo available: Int) -> [Int] {
        let sizes = [10, 20, 30, 50].filter { $0 <= available }
        let needsAll = (1..<50).contains(available) && !sizes.contains(available)
        return needsAll ? sizes + [available] : sizes
    }

    var body: some View {
        VStack(spacing: 20) {
            Image(systemName: saved == nil ? "arrow.down.circle" : "checkmark.circle.fill")
                .font(.system(size: 46))
                .foregroundStyle(Theme.gold)
                .contentTransition(.symbolEffect(.replace))
            Text(saved == nil ? "Download this queue" : "One tap left").font(Theme.title(.title2))
            if let saved { finished(saved) } else { chooser }
        }
        .multilineTextAlignment(.center)
        .padding(28)
        .animation(.smooth, value: library.progress == nil)
        .animation(.smooth, value: saved)
        .tint(Theme.gold)
        .presentationDetents([.height(380)])
        .onDisappear { work?.cancel() }
    }

    @ViewBuilder private var chooser: some View {
        Text("How many songs? \(songs.count) are ready.").foregroundStyle(.secondary)
        Picker("Songs", selection: $count) {
            ForEach(Self.choices(upTo: songs.count), id: \.self) { Text("\($0)").tag($0) }
        }
        .pickerStyle(.segmented)
        .disabled(library.progress != nil)
        if let progress = library.progress {
            ProgressView(value: progress) { Text("Adding to Apple Music").font(.footnote) }
        } else {
            goldButton("Save \(count) songs") { save() }.disabled(count == 0)
        }
        if let problem { Text(problem).font(.footnote).foregroundStyle(.red) }
    }

    @ViewBuilder private func finished(_ saved: Int) -> some View {
        Text("\(saved) songs are now in Apple Music as “\(AppleMusicLibrary.playlistName(name))”. Open that playlist there and tap ↓ to download it.")
            .foregroundStyle(.secondary)
        goldButton("Open Apple Music") {
            if let music = URL(string: "music://") { UIApplication.shared.open(music) }
            dismiss()
        }
    }

    private func goldButton(_ title: String, action: @escaping () -> Void) -> some View {
        Button(title, action: action).buttonStyle(.borderedProminent).foregroundStyle(Theme.onGold)
    }

    private func save() {
        problem = nil
        work = Task {
            do {
                saved = try await library.saveQueue(Array(songs.prefix(count)), name: name)
            } catch {
                if !error.isCancellation { problem = error.localizedDescription }
            }
        }
    }
}
