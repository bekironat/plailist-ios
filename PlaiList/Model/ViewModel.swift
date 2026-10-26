//
//  ViewModel.swift
//  PlaiList
//
//  Created by Bekir AKIN on 26.03.2024.
//

import Foundation

@MainActor
class ViewModel: ObservableObject {
    @Published var criteria: PlaylistCriteria = PlaylistCriteria()
    @Published var selectedPresetId: String? = "late_night_drive"
    @Published var playlist: Playlist?
    @Published var generativeResult: GenerativePlaylistModel?
    @Published var showMiniPlayer: Bool = false
    @Published var showPlayer: Bool = false
    @Published var selected: PlaylistSong?
    @Published var loading: Bool = false

    var canChangeSong: Bool = true

    func applyPreset(_ preset: PlaylistPreset) {
        selectedPresetId = preset.id
        criteria = preset.criteria
    }

    func randomizeCriteria() {
        selectedPresetId = nil
        let randomMoods = Array(PlaylistMood.allCases.shuffled().prefix(2))
        let randomGenres = Array(PlaylistGenre.allCases.shuffled().prefix(2))
        var next = PlaylistCriteria(
            moods: Set(randomMoods),
            genres: Set(randomGenres),
            subgenres: [],
            tempoRange: TempoRange.allCases.randomElement() ?? .upbeat,
            targetBPM: 120,
            rhythm: RhythmStyle.allCases.randomElement() ?? .fourOnTheFloor,
            lyricsTheme: LyricsTheme.allCases.randomElement() ?? .nightlife,
            variance: Double(Int.random(in: 20...85)) / 100.0
        )
        next.targetBPM = next.tempoRange.defaultBPM
        next.subgenres = Set(next.availableSubgenres.shuffled().prefix(2))
        criteria = next
    }

    @MainActor
    func selected(song: PlaylistSong?, from list: Playlist) {
        let foundSongs: [PlaylistSong] =
            if list.provider == .apple {
                list.songs.filter { $0.musicSong != nil }
            } else if list.provider == .youtube {
                list.songs.filter { $0.youtubeVideo != nil }
            } else {
                list.songs.filter { $0.spotifySong != nil }
            }
        canChangeSong = false
        playlist = Playlist(
            title: list.title, provider: list.provider, prompt: list.prompt, songs: foundSongs)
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
        } else if provider == .youtube {
            self.playlist = await generateListForYouTube(result)
        }
        if let playlist {
            FirebaseAnalytics.sendGenerated(playlist: playlist)
        }
        self.loading = false
    }

    private func generateListForAppleMusic(_ result: GenerativePlaylistModel) async -> Playlist {
        var list = Playlist(title: result.title, provider: .apple, prompt: result.prompt ?? "")
        let items = result.playlist
        let matched: [(Int, PlaylistSong)] = await withTaskGroup(
            of: (Int, PlaylistSong?).self
        ) { group in
            for (index, item) in items.enumerated() {
                group.addTask {
                    let song = await self.searchInAppleMusic(item)
                    return (index, song)
                }
            }
            var collected: [(Int, PlaylistSong)] = []
            for await (index, maybeSong) in group {
                if let song = maybeSong {
                    collected.append((index, song))
                }
            }
            return collected.sorted { $0.0 < $1.0 }
        }
        list.songs = matched.map(\.1)
        return list
    }

    private func generateListForYouTube(_ result: GenerativePlaylistModel) async -> Playlist {
        var list = Playlist(title: result.title, provider: .youtube, prompt: result.prompt ?? "")
        let items = result.playlist
        let matched: [(Int, PlaylistSong)] = await withTaskGroup(
            of: (Int, PlaylistSong?).self
        ) { group in
            for (index, item) in items.enumerated() {
                group.addTask {
                    let song = await self.searchInYouTube(item)
                    return (index, song)
                }
            }
            var collected: [(Int, PlaylistSong)] = []
            for await (index, maybeSong) in group {
                if let song = maybeSong {
                    collected.append((index, song))
                }
            }
            return collected.sorted { $0.0 < $1.0 }
        }
        list.songs = matched.map(\.1)
        return list
    }

    nonisolated fileprivate func searchInAppleMusic(_ item: PlaylistItem) async -> PlaylistSong? {
        do {
            return try await AppleMusicManager.shared.searchInAppleMusic(for: item)
        } catch {
            print("Not found Song: \(item.song) Artist: \(item.artist)")
            return nil
        }
    }

    nonisolated fileprivate func searchInYouTube(_ item: PlaylistItem) async -> PlaylistSong? {
        do {
            if let video = try await YouTubeManager.shared.search(
                query: "\(item.artist) \(item.song)")
            {
                return PlaylistSong(
                    item: item, musicSong: nil, spotifySong: nil, youtubeVideo: video)
            }
            return nil
        } catch {
            print("YouTube Search Error: \(error)")
            return nil
        }
    }
}
