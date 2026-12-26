//  AddToPlaylistSheet.swift
//  Author: Prakritish Ghosh
//
//  Adds a song to a playlist, or to a new one.

import SwiftUI

struct AddToPlaylistSheet: View {
    @EnvironmentObject private var library: Library
    @Environment(\.dismiss) private var dismiss
    let song: AppleSong
    @State private var name = ""

    private var newName: String { name.trimmingCharacters(in: .whitespaces) }

    var body: some View {
        NavigationStack {
            List {
                Section("New playlist") {
                    HStack {
                        TextField("Name", text: $name)
                        Button("Create") {
                            library.createPlaylist(newName, with: song)
                            dismiss()
                        }
                        .disabled(newName.isEmpty)
                    }
                }
                if !library.playlists.isEmpty {
                    Section("Your playlists") {
                        ForEach(library.playlists) { list in
                            Button {
                                library.add(song, to: list)
                                dismiss()
                            } label: {
                                Label(list.name, systemImage: list.contains(song) ? "checkmark" : "plus")
                            }
                            .disabled(list.contains(song))
                        }
                    }
                }
            }
            .navigationTitle("Add to playlist")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) { Button("Cancel") { dismiss() } }
            }
        }
        .tint(Theme.gold)
        .presentationDetents([.medium, .large])
    }
}
