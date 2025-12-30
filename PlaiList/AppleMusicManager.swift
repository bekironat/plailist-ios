//
//  AppleMusicManager.swift
//  PlaiList
//
//  Created by Bekir AKIN on 26.03.2024.
//

import Foundation
import MusicKit
import Combine
import MediaPlayer

class AppleMusicManager {


    static let shared: AppleMusicManager = {
        AppleMusicManager()
    }()

    private let player = ApplicationMusicPlayer.shared
    private var queueObserver: AnyCancellable? = nil
    private var playerObserver: AnyCancellable? = nil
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
    private let songSubject = PassthroughSubject<PlaylistSong?, Never>()
    private let playingSubject = PassthroughSubject<Bool, Never>()

    var playingSong: AnyPublisher<PlaylistSong?, Never> { songSubject.eraseToAnyPublisher() }
    var playing: AnyPublisher<Bool, Never> { playingSubject.eraseToAnyPublisher() }


    func loadTracks(_ playlist: Playlist, selectedSong: PlaylistSong?) {
        queueObserver?.cancel()
        queueObserver = nil

        playerObserver?.cancel()
        playerObserver = nil
        isPlaying = (playerState.playbackStatus == .playing)

        if !isPlaying || selected != selectedSong {
            let songs: [Song] = playlist.songs.compactMap({ item in
                guard let song = item.musicSong else { return  nil }
                return song
            })

            selected = selectedSong
            if let selected {
                FirebaseAnalytics.sendPlaying(track: selected)
            }
            let song = selected?.musicSong
            let loadedTracks = MusicItemCollection(songs)
            player.queue = ApplicationMusicPlayer.Queue(for: loadedTracks, startingAt: song)

            Task {
                try? await play()
                try? await Task.sleep(nanoseconds: 1000000)
                isPlaying = (playerState.playbackStatus == .playing)
            }
        }

        queueObserver = player.queue.objectWillChange.sink {
            self.queueItemChanged(playlist)
        }

        playerObserver = ApplicationMusicPlayer.shared.state.objectWillChange.sink {
            self.isPlaying = ( ApplicationMusicPlayer.shared.state.playbackStatus == .playing)
        }
    }

    func searchInAppleMusic(for item: PlaylistItem) async throws -> PlaylistSong {
        let searchTerm = "\(item.artist) , \(item.song)"
        var searchRequest = MusicCatalogSearchRequest(term: searchTerm, types: [Song.self])
        searchRequest.limit = 1
        let searchResponse = try await searchRequest.response()
        return PlaylistSong(
            item: item,
            musicSong: searchResponse.songs.first,
            spotifySong: nil,
            youtubeVideo: nil
        )
    }

    func queueItemChanged(_ playlist: Playlist) {
        Task {
            isPlaying = (playerState.playbackStatus == .playing)
            try? await Task.sleep(nanoseconds: 1_000_000_000)
            if let current = player.queue.currentEntry?.item {
                await MainActor.run {
                    self.selected = playlist.songs.first { song in song.musicSong?.id == current.id }
                    if let selected {
                        FirebaseAnalytics.sendPlaying(track: selected)
                    }
                }

            }
        }
    }

    func save(playlist: Playlist) async throws -> URL? {
        let today = DateOperations.shared.todayString
        let songs: [Song] = playlist.songs.compactMap({ item in
            guard let song = item.musicSong else { return  nil }
            return song
        })

        let loadedTracks = MusicItemCollection(songs)
        let musiclist = try await MusicLibrary.shared.createPlaylist(name: "\(playlist.title) (\(today))",
                                                                     description: "Created by PLAIList for user prompt: \(playlist.prompt)",
                                                                     authorDisplayName: "PLAIList app",
                                                                     items: loadedTracks)
        return musiclist.url
    }


    func check(playlist: Playlist) async -> Bool {
        let savedList = await fetch(playlist: playlist)
        if let _ = savedList {
            return true
        }
        return false
    }

    func fetchFromCatalog(id: String) async -> MusicKit.Playlist? {
        var searchRequest = MusicCatalogResourceRequest<MusicKit.Playlist>(matching: \.id, equalTo: MusicItemID(id))
        searchRequest.limit = 1
        let response = try? await searchRequest.response()
        return response?.items.first
    }

    func searchLibraryFor(playlist: Playlist) -> String? {
        let today = DateOperations.shared.todayString
        let searchTerm = "\(playlist.title) (\(today))"
        let query = MPMediaQuery.playlists()
        let predicate = MPMediaPropertyPredicate(value: searchTerm, forProperty: MPMediaPlaylistPropertyName)
        query.addFilterPredicate(predicate)
        guard let playlists = query.collections as? [MPMediaPlaylist] else {
            print("No playlists found")
            return nil
        }
        return playlists.first?.cloudGlobalID
    }

    func fetch(playlist: Playlist) async -> URL? {
        guard let listId = searchLibraryFor(playlist: playlist) else { return nil }
        let list = await fetchFromCatalog(id: listId)
        return list?.url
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

        func pause() {
        player.pause()
        isPlaying = (playerState.playbackStatus == .playing)
    }

        func play() async throws {
        try await player.play()
        isPlaying = (playerState.playbackStatus == .playing)
    }

    func stop() {
        player.stop()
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

