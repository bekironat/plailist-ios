//
//  PlayerView.swift
//  PlaiList
//
//  Created by Bekir AKIN on 23.02.2024.
//

import SwiftUI
import MusicKit
import NukeUI

struct PlayerView: View {
    let playlist: Playlist
    var selected: PlaylistSong?

    /// The MusicKit player to use for Apple Music playback.
    private let player = ApplicationMusicPlayer.shared

    /// The state of the MusicKit player to use for Apple Music playback.
    @ObservedObject private var playerState = ApplicationMusicPlayer.shared.state

    /// `true` when the album detail view sets a playback queue on the player.
    @State private var isPlaybackQueueSet = false

    @State private var musicSubscription: MusicSubscription?

    /// `true` when the player is playing.
    private var isPlaying: Bool {
        return (playerState.playbackStatus == .playing)
    }

    var body: some View {
        VStack(alignment: .center) {
            LazyImage(url: selected?.song?.artwork?.url(width: 256, height: 256))
                .background(Color.gray)
                .scaledToFit()
                .clipped()
                .frame(width: 256, height: 256)

            Text(selected?.song?.title ?? "Song")
                .font(.title)
            Text(selected?.song?.artistName ?? "Artist")
                .font(.headline)
            Text(selected?.song?.albumTitle ?? "Album")
                .font(.subheadline)

            HStack {
                Spacer()
                Button {
                    skipPreviousSong()
                } label: {
                    Image(systemName: "backward.end.fill")
                        .resizable()
                        .scaledToFit()
                        .frame(width: 36, height: 36)
                }

                Spacer()
                Button {
                    playPause()
                } label: {
                    Image(systemName: isPlaying ? "pause.fill" : "play.fill")
                        .resizable()
                        .scaledToFit()
                        .frame(width: 36, height: 36)
                }
                .frame(width: 48, height: 48)
                Spacer()
                Button {
                    skipNextSong()
                } label: {
                    Image(systemName: "forward.end.fill")
                        .resizable()
                        .scaledToFit()
                        .frame(width: 36, height: 36)
                }

                Spacer()
            }
            .padding()
        }
        .task {
            loadTracks() 
        }
    }

    private func loadTracks() {
        guard let selectedSongs = selected?.song else { return }
        let songs: [Song] = playlist.songs.compactMap({ item in
            guard let song = item.song else { return  nil }
            return song
        })
        let loadedTracks = MusicItemCollection(songs)
        player.queue = ApplicationMusicPlayer.Queue(for: loadedTracks, startingAt: selectedSongs)
        playPause()
    }

    private func skipPreviousSong() {
        
    }

    private func playPause() {
        Task {
            if self.isPlaying {
                try? await player.pause()
            } else {
                try? await player.play()
            }
        }
    }

    private func skipNextSong() {
    }
}

#Preview {
    PlayerView(playlist: PreviewData.playlist, selected: nil)
}
