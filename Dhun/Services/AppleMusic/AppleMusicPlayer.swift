//  AppleMusicPlayer.swift
//  Author: Prakritish Ghosh
//
//  Plays songs through the Apple Music subscription on this iPhone. It uses the
//  MediaPlayer framework, because MusicKit needs a paid developer account.

import Combine
import MediaPlayer
import UIKit

enum MusicAccess {
    static func require() async throws {
        guard await MPMediaLibrary.requestAuthorization() == .authorized else {
            throw AppError("Allow Media & Apple Music for Dhun in the iPhone's Settings.")
        }
    }
}

@MainActor
final class AppleMusicPlayer: MusicPlaying {
    var onChange: (() -> Void)?
    private let player = MPMusicPlayerController.applicationQueuePlayer
    private var listeners: Set<AnyCancellable> = []

    init() {
        player.beginGeneratingPlaybackNotifications()
        let changes: [Notification.Name] = [
            .MPMusicPlayerControllerNowPlayingItemDidChange,
            .MPMusicPlayerControllerPlaybackStateDidChange,
            UIApplication.didBecomeActiveNotification,
        ]
        for change in changes {
            NotificationCenter.default.publisher(for: change)
                .receive(on: DispatchQueue.main)
                .sink { [weak self] _ in self?.onChange?() }
                .store(in: &listeners)
        }
    }

    var isPlaying: Bool { player.playbackState == .playing }
    var currentID: String? { player.nowPlayingItem?.playbackStoreID }
    var position: Double {
        let time = player.currentPlaybackTime
        return time.isFinite ? max(0, time) : 0
    }

    func requestAccess() async throws { try await MusicAccess.require() }

    func start(_ storeIDs: [String], at first: String, preferDownloads: Bool) {
        player.shuffleMode = .off
        player.repeatMode = .none
        if preferDownloads, let items = libraryItems(storeIDs) {
            let queue = MPMusicPlayerMediaItemQueueDescriptor(itemCollection: MPMediaItemCollection(items: items))
            queue.startItem = items.first { $0.playbackStoreID == first }
            player.setQueue(with: queue)
        } else {
            let queue = MPMusicPlayerStoreQueueDescriptor(storeIDs: storeIDs)
            queue.startItemID = first
            player.setQueue(with: queue)
        }
        player.play()
    }

    func append(_ storeIDs: [String]) {
        player.append(MPMusicPlayerStoreQueueDescriptor(storeIDs: storeIDs))
    }

    func removeAll(after storeID: String) async { await Self.removeAll(after: storeID, from: player) }

    func togglePlay() { isPlaying ? player.pause() : player.play() }
    func next() { player.skipToNextItem() }
    func seek(to time: Double) { player.currentPlaybackTime = time }

    /// Restarts the song, or goes back one if it has only just begun.
    func previous() { position > 4 ? player.skipToBeginning() : player.skipToPreviousItem() }

    /// The library's own copies, which play offline. Nil unless it has every song.
    private func libraryItems(_ storeIDs: [String]) -> [MPMediaItem]? {
        let wanted = Set(storeIDs)
        let owned = (MPMediaQuery.songs().items ?? []).filter { wanted.contains($0.playbackStoreID) }
        let byID = Dictionary(owned.map { ($0.playbackStoreID, $0) }, uniquingKeysWith: { first, _ in first })
        let items = storeIDs.compactMap { byID[$0] }
        return items.count == storeIDs.count ? items : nil
    }

    /// Outside the main actor, because the player calls these closures from its own queue.
    private nonisolated static func removeAll(after storeID: String,
                                              from player: MPMusicPlayerApplicationController) async {
        await withCheckedContinuation { (done: CheckedContinuation<Void, Never>) in
            player.perform(queueTransaction: { queue in
                guard let index = queue.items.lastIndex(where: { $0.playbackStoreID == storeID }) else { return }
                for item in queue.items[(index + 1)...] { queue.remove(item) }
            }, completionHandler: { _, _ in done.resume() })
        }
    }
}
