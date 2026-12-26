//  YouTubeHome.swift
//  Author: Prakritish Ghosh
//
//  Your YouTube Music home page: personal when signed in, general otherwise.

struct YouTubeHome: HomePageLoading {
    let client: YouTubeClient
    let credentials: CredentialStoring

    func page(mood: Mood?, next: String?) async throws -> HomePage {
        var body = ["browseId": "FEmusic_home"]
        body["params"] = mood?.params
        var page = YouTubeParser.homePage(try await client.post("browse", body, continuation: next))
        page.signInRejected = page.signInRejected && credentials.cookie != nil
        return page
    }
}
