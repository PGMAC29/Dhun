//  FallbackRadio.swift
//  Author: Prakritish Ghosh
//
//  Tries one source, and uses another if it fails.

struct FallbackRadio: Recommending {
    let first: Recommending
    let backup: Recommending
    let onFallback: @Sendable () async -> Void

    func firstPage(from video: YTSong, playing song: AppleSong) async throws -> RadioPage {
        do {
            return try await first.firstPage(from: video, playing: song)
        } catch where !error.isCancellation {
            await onFallback()
            return try await backup.firstPage(from: video, playing: song)
        }
    }
}
