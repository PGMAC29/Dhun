//  YouTubeAccount.swift
//  Author: Prakritish Ghosh
//
//  Whether you're signed in to YouTube.

import Foundation

@MainActor
final class YouTubeAccount: ObservableObject {
    @Published private(set) var isSignedIn: Bool
    private let credentials: CredentialStoring
    private let client: YouTubeClient

    init(credentials: CredentialStoring, client: YouTubeClient) {
        self.credentials = credentials
        self.client = client
        isSignedIn = credentials.cookie != nil
    }

    /// Returns false if the text isn't a signed-in YouTube cookie.
    func signIn(cookie: String) async -> Bool {
        guard credentials.save(cookie) else { return false }
        await client.forgetVisitor()
        isSignedIn = true
        return true
    }

    func signOut() async {
        credentials.clear()
        await client.forgetVisitor()
        isSignedIn = false
    }
}
