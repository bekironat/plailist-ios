//
//  AppleMusicManager.swift
//  PlaiList
//
//  Created by Bekir AKIN on 26.03.2024.
//

import Foundation
import MusicKit
import Combine

class AppleMusicManager {


    static let shared: AppleMusicManager = {
        AppleMusicManager()
    }()

    private let player = ApplicationMusicPlayer.shared
    private var queueObserver: AnyCancellable? = nil
    private var playerState = ApplicationMusicPlayer.shared.state

    private var isPlaying: Bool = false {
        didSet {
            playingSubject.send(isPlaying)
        }
    }
    private var selected: PlaylistSong? {
        didSet {
            songSubject.send(selected)
        }
    }
    private let songSubject = CurrentValueSubject<PlaylistSong?, Never>(nil)
    private let playingSubject = CurrentValueSubject<Bool, Never>(false)

    var playingSong: AnyPublisher<PlaylistSong?, Never> { songSubject.eraseToAnyPublisher() }
    var playing: AnyPublisher<Bool, Never> { playingSubject.eraseToAnyPublisher() }


    func loadTracks(_ playlist: Playlist, selectedSong: PlaylistSong?) {
        queueObserver?.cancel()
        queueObserver = nil

        let songs: [Song] = playlist.songs.compactMap({ item in
            guard let song = item.musicSong else { return  nil }
            return song
        })

        selected = selectedSong
        let song = selected?.musicSong
        let loadedTracks = MusicItemCollection(songs)
        player.queue = ApplicationMusicPlayer.Queue(for: loadedTracks, startingAt: song)
        queueObserver = player.queue.objectWillChange.sink {
            self.queueItemChanged(playlist)
        }
        Task {
            try? await play()
        }
    }

    func queueItemChanged(_ playlist: Playlist) {
        Task {
            isPlaying = (playerState.playbackStatus == .playing)
            try? await Task.sleep(nanoseconds: 1_000_000_000)
            if let current = player.queue.currentEntry?.item {
                self.selected = playlist.songs.first { song in song.musicSong?.id == current.id }
            }
        }
    }

    func playPause() {
        Task {
            if self.isPlaying {
                pause()
            } else {
                try? await play()
            }
        }
    }

        @Sendable 
        func pause() {
        player.pause()
        isPlaying = (playerState.playbackStatus == .playing)
    }

        @Sendable 
        func play() async throws {
        try await player.play()
        isPlaying = (playerState.playbackStatus == .playing)
    }

    func skipNextSong() {
        Task {
            try? await self.player.skipToNextEntry()
        }
    }

    func skipPreviousSong() {
        Task {
            try? await player.skipToPreviousEntry()
        }
    }
}

