//
//  ViewModel.swift
//  PlaiList
//
//  Created by Bekir AKIN on 26.03.2024.
//

import Foundation


class ViewModel: ObservableObject {
    @Published var playlist: Playlist?
    @Published var showMiniPlayer: Bool = false
    @Published var showPlayer: Bool = false
    @Published var listenItem: PlaylistSong? 

    func selected(song: PlaylistSong?, from list: Playlist) {
        let foundSongs:[PlaylistSong] = if list.provider == .apple {
                 list.songs.filter { $0.musicSong != nil }
            } else {
                 list.songs.filter { $0.spotifySong != nil }
            }

        playlist = Playlist(title: list.title, provider: list.provider, songs: foundSongs)
        listenItem = song
        showPlayer = true
        showMiniPlayer = true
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
