//  Messages.swift
//  Author: Prakritish Ghosh
//
//  The one message shown at the top of the screen.

import Foundation

@MainActor
final class Messages: ObservableObject {
    @Published var text: String?

    func report(_ error: Error) {
        if !error.isCancellation { text = error.localizedDescription }
    }
}
