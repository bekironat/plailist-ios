//
//  ViewModel.swift
//  PlaiList
//
//  Created by Bekir AKIN on 26.03.2024.
//

import Foundation

@MainActor
class ViewModel: ObservableObject {
    @Published var playlist: Playlist?
    @Published var showMiniPlayer: Bool = false
    @Published var showPlayer: Bool = false
    @Published var selected: PlaylistSong?

    var canChangeSong: Bool = true

    func selected(song: PlaylistSong?, from list: Playlist) {
        let foundSongs:[PlaylistSong] = if list.provider == .apple {
                 list.songs.filter { $0.musicSong != nil }
            } else {
                 list.songs.filter { $0.spotifySong != nil }
            }
        canChangeSong = false
        playlist = Playlist(title: list.title, provider: list.provider, prompt: list.prompt, songs: foundSongs)
        selected = song
        showPlayer = true
        Task {
            try await Task.sleep(nanoseconds: 500000)
            self.showMiniPlayer = true
        }
    }

    func playlistLoaded() {
        canChangeSong = true
    }

    func changed(_ song: PlaylistSong?) {
        if canChangeSong {
            selected = song
        }
    }

    func stopPlaying() {
        guard let playlist else { return }
        if playlist.provider == .apple {
            AppleMusicManager.shared.stop()
        } else {
            SpotifyManager.shared.stop()
        }
        showMiniPlayer = false
    }
}
