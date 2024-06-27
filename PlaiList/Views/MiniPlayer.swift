//
//  MiniPlayer.swift
//  PlaiList
//
//  Created by Bekir AKIN on 26.03.2024.
//

import SwiftUI
import NukeUI
import Combine
import MusicKit

struct MiniPlayer: View {

    @State private var selected: PlaylistSong?
    @State private var isPlaying: Bool = false

    @State var appleSongCancellable: AnyCancellable?
    @State var applePlayingCancellable: AnyCancellable?
    @State var spotifyCancellable: AnyCancellable?

    @EnvironmentObject var viewModel: ViewModel

    var imageUrl: URL? {
        if selected?.musicSong != nil {
            return selected?.musicSong?.artwork?.url(width: 256, height: 256)
        } else {
            return URL(string: selected?.spotifySong?.images.first(where: { $0.width == 300 && $0.height == 300})?.url ?? "")
        }
    }

    var title: String {
        if  selected?.musicSong != nil {
            return selected?.musicSong?.title ?? ""
        } else {
            return selected?.spotifySong?.name ?? ""
        }
    }

    var artist: String {
        if  selected?.musicSong != nil {
            return selected?.musicSong?.artistName ?? ""
        } else {
            return selected?.spotifySong?.artist ?? ""
        }
    }

    var album: String {
        if  selected?.musicSong != nil {
           return selected?.musicSong?.albumTitle ?? ""
        } else {
            return selected?.spotifySong?.album ?? ""
        }
    }

    var body: some View {
        HStack {
            //Image("albumCover")
            LazyImage(url: imageUrl)
                .background(Color.promptBackground)
                .scaledToFit()
                .clipped()
                .frame(width: 48, height: 48)
                .clipShape(RoundedRectangle(cornerRadius: 8))

            VStack(alignment: .leading, spacing: 4) {
                Text(title)
                    .font(.callout)
                    .fontWeight(.bold)
                    .foregroundStyle(Color.appText)
                Text(artist)
                    .font(.caption)
                    .foregroundStyle(.appText)
            }
            Spacer()
            Button {
                playPause()
            } label: {
                Image(systemName: isPlaying ? "pause.fill" : "play.fill")
                    .resizable()
                    .scaledToFit()
                    .tint(.white)
                    .padding(6)
                    .frame(width: 36, height: 36)
            }
        } 
        .padding()
        .background(Color.appPrimary)
        .onTapGesture {
            viewModel.showPlayer = true
        }
        .onAppear {
            appleSongCancellable = AppleMusicManager.shared.playingSong.sink { song in
                self.selected = song
                viewModel.changed(song)
            }
            applePlayingCancellable = AppleMusicManager.shared.playing.sink { playing in
                isPlaying = playing
            }

            spotifyCancellable = SpotifyManager.shared.state.sink { state in
                guard let state, let playlist = viewModel.playlist else { return }
                selected = playlist.songs.first { listSong in
                    listSong.spotifySong?.uri == state.track.uri
                }
                self.isPlaying = !state.isPaused
                if let song = selected {
                    viewModel.changed(song)
                }
            }
        }
        .onDisappear(perform: {
            appleSongCancellable?.cancel()
            applePlayingCancellable?.cancel()
            spotifyCancellable?.cancel()
            appleSongCancellable = nil
            applePlayingCancellable = nil
            spotifyCancellable = nil
        })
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
        guard let playlist = viewModel.playlist else { return }
        if playlist.provider == .apple {
            AppleMusicManager.shared.pause()
        } else {
            SpotifyManager.shared.pause()
            isPlaying = false
        }
    }

    private func play() async throws {
        guard let playlist = viewModel.playlist else { return }
        if playlist.provider == .apple {
            try await AppleMusicManager.shared.play()
        } else {
            if let current = selected?.spotifySong {
                SpotifyManager.shared.resume(song: current)
            }
        }
    }
}

#Preview {
    MiniPlayer()
        .environmentObject(ViewModel())
}
