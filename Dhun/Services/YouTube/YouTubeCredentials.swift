//  YouTubeCredentials.swift
//  Author: Prakritish Ghosh
//
//  Keeps the YouTube sign-in. The cookie works like a password, so it lives in
//  this iPhone's Keychain and is sent only to youtube.com and music.youtube.com.

import CryptoKit
import Foundation
import Security

struct KeychainCredentials: CredentialStoring {
    private var query: [String: Any] {
        [
            kSecClass as String: kSecClassGenericPassword,
            // The app's first name. Changing it would sign everyone out.
            kSecAttrService as String: "RadioApp.YouTubeSession",
            kSecAttrAccount as String: "cookie",
        ]
    }

    var cookie: String? {
        var search = query
        search[kSecReturnData as String] = true
        var item: CFTypeRef?
        guard SecItemCopyMatching(search as CFDictionary, &item) == errSecSuccess,
              let data = item as? Data else { return nil }
        return String(data: data, encoding: .utf8)
    }

    func save(_ text: String) -> Bool {
        var cookie = text.trimmingCharacters(in: .whitespacesAndNewlines)
        if cookie.lowercased().hasPrefix("cookie:") {
            cookie = cookie.dropFirst(7).trimmingCharacters(in: .whitespacesAndNewlines)
        }
        guard YouTubeSignature.secret(in: cookie) != nil, !cookie.contains("\n") else { return false }
        clear()
        var item = query
        item[kSecValueData as String] = Data(cookie.utf8)
        item[kSecAttrAccessible as String] = kSecAttrAccessibleAfterFirstUnlockThisDeviceOnly
        return SecItemAdd(item as CFDictionary, nil) == errSecSuccess
    }

    func clear() { SecItemDelete(query as CFDictionary) }
}

/// The signature YouTube's own website sends with each signed-in request.
enum YouTubeSignature {
    static func make(cookie: String, origin: String, at date: Date = Date()) -> String? {
        guard let key = secret(in: cookie) else { return nil }
        let time = Int(date.timeIntervalSince1970)
        let digest = Insecure.SHA1.hash(data: Data("\(time) \(key) \(origin)".utf8))
        return "SAPISIDHASH \(time)_" + digest.map { String(format: "%02x", $0) }.joined()
    }

    static func secret(in cookie: String) -> String? {
        var values: [String: String] = [:]
        for part in cookie.components(separatedBy: ";") {
            let pair = part.split(separator: "=", maxSplits: 1).map { $0.trimmingCharacters(in: .whitespaces) }
            if pair.count == 2 { values[pair[0]] = pair[1] }
        }
        return values["__Secure-3PAPISID"] ?? values["SAPISID"]
    }
}
