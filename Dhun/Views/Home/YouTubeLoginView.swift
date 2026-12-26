//  YouTubeLoginView.swift
//  Author: Prakritish Ghosh
//
//  Signing in to YouTube, on Google's own page or by pasting a cookie.

import SwiftUI
import UIKit
import WebKit

struct YouTubeLoginView: View {
    @EnvironmentObject private var account: YouTubeAccount
    @Environment(\.dismiss) private var dismiss
    @State private var problem: String?

    var body: some View {
        NavigationStack {
            YouTubeLoginPage { cookie in signIn(with: cookie) }
                .safeAreaInset(edge: .bottom) { pasteBar }
                .navigationTitle("YouTube")
                .navigationBarTitleDisplayMode(.inline)
                .toolbar {
                    ToolbarItem(placement: .cancellationAction) { Button("Cancel") { dismiss() } }
                }
        }
    }

    private var pasteBar: some View {
        VStack(spacing: 6) {
            Text(problem ?? "If Google won't let you sign in here, copy the cookie from your Mac instead.")
                .font(.footnote)
                .foregroundStyle(.secondary)
            Button("Paste cookie") {
                signIn(with: UIPasteboard.general.string ?? "") { UIPasteboard.general.string = "" }
            }
        }
        .multilineTextAlignment(.center)
        .padding()
        .frame(maxWidth: .infinity)
        .background(.regularMaterial)
    }

    private func signIn(with cookie: String, then finish: @escaping () -> Void = {}) {
        Task {
            if await account.signIn(cookie: cookie) {
                finish()
                dismiss()
            } else {
                problem = "That isn't a signed-in YouTube Music cookie. Copy the whole value and try again."
            }
        }
    }
}

private struct YouTubeLoginPage: UIViewRepresentable {
    let onCookie: (String) -> Void

    private static let address: URL = {
        let back = URL.make("https://www.youtube.com/signin", [
            "action_handle_signin": "true", "next": "https://music.youtube.com/",
        ])
        return .make("https://accounts.google.com/ServiceLogin", [
            "service": "youtube", "continue": back.absoluteString,
        ])
    }()

    func makeCoordinator() -> Coordinator { Coordinator(onCookie: onCookie) }

    func makeUIView(context: Context) -> WKWebView {
        // A private store: nothing from this page stays behind after it closes.
        let setup = WKWebViewConfiguration()
        setup.websiteDataStore = .nonPersistent()
        let view = WKWebView(frame: .zero, configuration: setup)
        view.navigationDelegate = context.coordinator
        view.load(URLRequest(url: Self.address))
        return view
    }

    func updateUIView(_ view: WKWebView, context: Context) {}

    final class Coordinator: NSObject, WKNavigationDelegate {
        private let onCookie: (String) -> Void
        private var isDone = false

        init(onCookie: @escaping (String) -> Void) { self.onCookie = onCookie }

        func webView(_ webView: WKWebView, didFinish navigation: WKNavigation!) {
            guard webView.url?.host == "music.youtube.com" else { return }
            webView.configuration.websiteDataStore.httpCookieStore.getAllCookies { [weak self] cookies in
                guard let self, !self.isDone else { return }
                let cookie = cookies
                    .filter { $0.domain == "youtube.com" || $0.domain.hasSuffix(".youtube.com") }
                    .map { "\($0.name)=\($0.value)" }.joined(separator: "; ")
                guard YouTubeSignature.secret(in: cookie) != nil else { return }
                self.isDone = true
                self.onCookie(cookie)
            }
        }
    }
}
