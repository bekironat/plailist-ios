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

    var body: some View {
        VStack(alignment: .center, spacing: 16) {
            AppImageView(imageUrl: selected?.song?.artwork?.url(width: 256, height: 256))
                .scaledToFit()
                .clipped()
                .frame(width: 208, height: 208)
                .clipShape(RoundedRectangle(cornerRadius: 8))
                .padding(.top, 32)

            Text(selected?.song?.artistName ?? "Artist")
                .font(.title)
                .padding(.top, 1)
                .foregroundStyle(.text)
                .fontWeight(.medium)
                .multilineTextAlignment(.center)

            Text(selected?.song?.title ?? "Song")
                .font(.headline)
                .fontWeight(.semibold)
                .padding(.top, 8)
                .foregroundStyle(.text)
                .multilineTextAlignment(.center)
            
            Text(selected?.song?.albumTitle ?? "Album")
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
                ForEach(playlist.songs, id: \.item) { song in
                    Button {
                        pause()
                        selected = song
                        loadTracks()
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
                    listSong.song?.id == currentSong.id
                }
            }
        }
    }

    private func loadTracks() {
        queueObserver?.cancel()
        queueObserver = nil

        guard let selectedSongs = selected?.song else { return }
        let songs: [Song] = playlist.songs.compactMap({ item in
            guard let song = item.song else { return  nil }
            return song
        })
        let loadedTracks = MusicItemCollection(songs)
        player.queue = ApplicationMusicPlayer.Queue(for: loadedTracks, startingAt: selectedSongs)
        queueObserver = player.queue.objectWillChange.sink {
            self.queueItemChanged()
        }
        Task {
            try? await play()
        }
    }

    private func skipPreviousSong() {
        Task {
            try? await player.skipToPreviousEntry()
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
        player.pause()
    }

    private func play() async throws{
        try await player.play()
    }

    private func skipNextSong() {
        Task {
            try? await self.player.skipToNextEntry()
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
