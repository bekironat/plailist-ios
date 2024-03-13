//
//  PlayerView.swift
//  PlaiList
//
//  Created by Bekir AKIN on 23.02.2024.
//

import SwiftUI
import MusicKit
import NukeUI
import Combine

struct PlayerView: View {
    let playlist: Playlist
    @State var selected: PlaylistSong?

    /// The MusicKit player to use for Apple Music playback.
    private let player = ApplicationMusicPlayer.shared
    @State private var queueObserver: AnyCancellable? = nil

    /// The state of the MusicKit player to use for Apple Music playback.
    @ObservedObject private var playerState = ApplicationMusicPlayer.shared.state

    @State private var musicSubscription: MusicSubscription?

    /// `true` when the player is playing.
    private var isPlaying: Bool {
        return (playerState.playbackStatus == .playing)
    }

    var imageUrl: URL? {
        if playlist.provider == .apple {
            return selected?.musicSong?.artwork?.url(width: 256, height: 256)
        } else {
            return URL(string: selected?.spotifySong?.images.first(where: { $0.width == 300 && $0.height == 300})?.url ?? "")
        }
    }

    var title: String {
        if playlist.provider == .apple {
            return selected?.musicSong?.title ?? ""
        } else {
            return selected?.spotifySong?.name ?? ""
        }
    }

    var artist: String {
        if playlist.provider == .apple {
            return selected?.musicSong?.artistName ?? ""
        } else {
            return selected?.spotifySong?.artist ?? ""
        }
    }

    var album: String {
        if playlist.provider == .apple {
           return selected?.musicSong?.albumTitle ?? ""
        } else {
            return selected?.spotifySong?.album ?? ""
        }
    }

    

    var body: some View {
        VStack(alignment: .center, spacing: 16) {
            AppImageView(imageUrl: imageUrl)
                .scaledToFit()
                .clipped()
                .frame(width: 208, height: 208)
                .clipShape(RoundedRectangle(cornerRadius: 8))
                .padding(.top, 32)

            Text(artist)
                .font(.title)
                .padding(.top, 1)
                .foregroundStyle(.text)
                .fontWeight(.medium)
                .multilineTextAlignment(.center)

            Text(title)
                .font(.headline)
                .fontWeight(.semibold)
                .padding(.top, 8)
                .foregroundStyle(.text)
                .multilineTextAlignment(.center)
            
            Text(album)
                .font(.headline)
                .padding(.top, 1)
                .fontWeight(.semibold)
                .foregroundStyle(.text)
                .multilineTextAlignment(.center)

            HStack {
                Spacer()
                Button {
                    skipPreviousSong()
                } label: {
                    Image(systemName: "backward.end.fill")
                        .resizable()
                        .scaledToFit()
                        .frame(width: 32, height: 32)
                }

                Spacer()
                Button {
                    playPause()
                } label: {
                    Image(systemName: isPlaying ? "pause.fill" : "play.fill")
                        .resizable()
                        .scaledToFit()
                        .frame(width: 32, height: 32)
                }
                Spacer()
                Button {
                    skipNextSong()
                } label: {
                    Image(systemName: "forward.end.fill")
                        .resizable()
                        .clipped()
                        .scaledToFit()
                        .frame(width: 32, height: 32)
                }
                Spacer()
            }
            .padding()
            .tint(.icon)
            List {
                ForEach(playlist.songs, id: \.item.id) { song in
                    Button {
                        selected(song: song)
                    } label: {
                        PlayerSongView(listing: song, isPlaying: selected == song)
                    }
                }
                .listRowBackground(Color.rowBackground)
                .listRowSeparatorTint(.listItem)
            }
            .scrollContentBackground(.hidden)

        }
        .background(Color.background)
        .task {
            loadTracks() 
        }
    }

    func queueItemChanged() {
        Task {
            try? await Task.sleep(nanoseconds: 1_000_000_000)
            if let currentSong = player.queue.currentEntry?.item {
                selected = playlist.songs.first { listSong in
                    listSong.musicSong?.id == currentSong.id
                }
            }
        }
    }

    private func loadTracks() {
        if playlist.provider == .apple {
            queueObserver?.cancel()
            queueObserver = nil

            guard let selectedSongs = selected?.musicSong else { return }
            let songs: [Song] = playlist.songs.compactMap({ item in
                guard let song = item.musicSong else { return  nil }
                return song
            })
            let loadedTracks = MusicItemCollection(songs)
            player.queue = ApplicationMusicPlayer.Queue(for: loadedTracks, startingAt: selectedSongs)
            queueObserver = player.queue.objectWillChange.sink {
                self.queueItemChanged()
            }
        } else {
            SpotifyManager.shared.loadTracks(playlist)
        }
        Task {
            try? await play()
        }
    }

    private func selected(song: PlaylistSong) {
        pause()
        selected = song
        if playlist.provider == .apple {
            loadTracks()
        } else {
            if let spotifySong = selected?.spotifySong {
                SpotifyManager.shared.loadTracks(playlist)
                SpotifyManager.shared.playSelected(spotifySong)
            }
        }
    }

    private func skipPreviousSong() {
        if playlist.provider == .apple {
            Task {
                try? await player.skipToPreviousEntry()
            }
        } else {
            pause()
            /*
            if let index = playlist.songs.firstIndex(of: song), index > 0 {
                let song = playlist.songs[index-1]
                selected = song
                SpotifyManager.shared.playSelected(song.spotifySong)
            }
             */
            SpotifyManager.shared.skipPrevious()
        }
    }

    private func playPause() {
        Task {
            if self.isPlaying {
                pause()
            } else {
                try? await play()
            }
        }
    }

    private func pause() {
        if playlist.provider == .apple {
            player.pause()
        } else {
            SpotifyManager.shared.pause()
        }
    }

    private func play() async throws {
        if playlist.provider == .apple {
            try await player.play()
        } else {
            SpotifyManager.shared.resume()
        }
    }

    private func skipNextSong() {
        if playlist.provider == .apple {
            Task {
                try? await self.player.skipToNextEntry()
            }
        } else {
            pause()
           /* if let index = playlist.songs.firstIndex(of: song), index < playlist.songs.endIndex {
                let song = playlist.songs[index+1]
                selected = song
                SpotifyManager.shared.playSelected(song.spotifySong)
            } */
            SpotifyManager.shared.skipNext()
        }
    }
}

#Preview {
    PlayerView(playlist: PreviewData.playlist, selected: nil)
}

struct PlayerSongView: View {
    let listing: PlaylistSong
    let isPlaying: Bool

    @ViewBuilder var actionImage: some View {
        if #available(iOS 17.0, *) {
            Image(systemName: isPlaying ? "speaker.wave.2.fill" : "play.circle")
                .tint(Color.appSecondary)
                .symbolEffect(.bounce.up.byLayer, value: isPlaying)
        } else {
            // Fallback on earlier versions
            Image(systemName: isPlaying ? "speaker.wave.2.fill" : "play.circle")
                .tint(Color.appSecondary)
        }
    }
    var body: some View {
        HStack {
            VStack(alignment: .leading, spacing: 4) {
                Text(listing.item.song)
                    .font(.callout)
                    .fontWeight(.medium)
                    .foregroundStyle(.appSecondary)
                Text(listing.item.artist)
                    .font(.caption)
                    .foregroundStyle(.appSecondary)
            }
            Spacer()
            actionImage
        }
    }
}
