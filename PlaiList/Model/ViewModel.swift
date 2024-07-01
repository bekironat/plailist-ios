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
    @Published var generativeResult: GenerativePlaylistModel?
    @Published var showMiniPlayer: Bool = false
    @Published var showPlayer: Bool = false
    @Published var selected: PlaylistSong?
    @Published var loading: Bool = false

    var canChangeSong: Bool = true
    
    @MainActor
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
        }
        showMiniPlayer = false
    }

    @MainActor
     func searchAndGenerateList(provider: PlaylistProvider, result: GenerativePlaylistModel) async {
        self.loading = true
        if provider == .apple {
            self.playlist = await generateListForAppleMusic(result)
        }
         if let playlist {
             FirebaseAnalytics.sendGenerated(playlist: playlist)
         }
        self.loading = false
    }

    private func generateListForAppleMusic(_ result: GenerativePlaylistModel) async -> Playlist {
        var list = Playlist(title: result.title, provider: .apple, prompt: result.prompt ?? "")
        for item in result.playlist {
            if let song = await searchInAppleMusic(item) {
                list.songs.append(song)
            }
        }
        return list
    }

    fileprivate func searchInAppleMusic(_ item: PlaylistItem) async -> PlaylistSong?  {
        do {
            return try await AppleMusicManager.shared.searchInAppleMusic(for: item)
        } catch {
            print("Not found Song: \(item.song) Artist: \(item.artist)")
            return nil
        }
    }
}
