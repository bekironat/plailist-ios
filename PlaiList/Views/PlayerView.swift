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
    @Environment(\.dismiss) var dismiss
    @EnvironmentObject var viewModel: ViewModel
    @State var selected: PlaylistSong?
    @State private var isPlaying: Bool = false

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
            VStack(alignment: .center, spacing: 12) {
                HStack {
                    Spacer()
                    Button {
                        self.dismiss()
                    } label: {
                        Image(systemName: "xmark.circle")
                            .resizable()
                            .clipped()
                            .scaledToFit()
                            .frame(width: 30, height: 30)
                            .padding(.horizontal, 36)
                            .tint(.white)
                    }
                }
                AppImageView(imageUrl: imageUrl)
                    .scaledToFit()
                    .clipped()
                    .frame(width: 256, height: 256)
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
                    .padding(.top, 1)
                    .foregroundStyle(.text)
                    .multilineTextAlignment(.center)

                Text(album)
                    .font(.headline)
                    .padding(.top, 1)
                    .fontWeight(.semibold)
                    .foregroundStyle(.text)
                    .multilineTextAlignment(.center)

                HStack {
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
                }
                .padding(.horizontal, 40)
                .tint(.white)
                
                ScrollView {
                    VStack {
                        ForEach(playlist.songs, id: \.item.id) { song in
                            Button {
                                selected(song: song)
                            } label: {
                                PlayerSongView(listing: song, isPlaying: selected == song)
                            }
                        }
                    }
                }
                .padding()
                .padding(.top, 8)
                .scrollIndicators(.hidden)
            }
            .padding()
            .background(Color.background)
            .interactiveDismissDisabled()
            .onAppear(perform: {
                guard let list = viewModel.playlist else  { return }

                AppleMusicManager.shared.playing.sink { playing in
                    self.isPlaying = playing
                }

                AppleMusicManager.shared.playingSong.sink { song in
                    guard let song else { return }
                    self.selected = song
                }
                loadTracks()
            })
            .onReceive(NotificationCenter.default.publisher(for: SpotifyManager.SpotifyTrackNotification), perform: { notification in
                guard let state = notification.object as? SPTAppRemotePlayerState else { return }

                selected = playlist.songs.first { listSong in
                    listSong.spotifySong?.uri == state.track.uri
                }

                self.isPlaying = !state.isPaused

            })
    }

    private func loadTracks() {
        if playlist.provider == .apple {
            AppleMusicManager.shared.loadTracks(playlist, selectedSong: selected)
        } else {
            SpotifyManager.shared.loadTracks(playlist)
            if let song = selected?.spotifySong {
                SpotifyManager.shared.playSelected(song)
            }
        }
    }

    private func selected(song: PlaylistSong) {

        if playlist.provider == .apple {
            AppleMusicManager.shared.pause()
            selected = song
            AppleMusicManager.shared.loadTracks(playlist, selectedSong: song)
        } else {
            if let spotifySong = song.spotifySong {
                SpotifyManager.shared.playSelected(spotifySong)
                SpotifyManager.shared.loadTracks(playlist)
            }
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
            AppleMusicManager.shared.pause()
        } else {
            SpotifyManager.shared.pause()
            isPlaying = false
        }
    }

    private func play() async throws {
        if playlist.provider == .apple {
            try await AppleMusicManager.shared.play()
        } else {
            if let current = selected?.spotifySong {
                SpotifyManager.shared.resume(song: current)
            }
        }
    }

    private func skipNextSong() {
        if playlist.provider == .apple {
            AppleMusicManager.shared.skipNextSong()
        } else {
            if let current = selected, let index = playlist.songs.firstIndex(of: current), index < playlist.songs.count {
                let song = playlist.songs[index+1]
               if let spotifySong = song.spotifySong {
                   SpotifyManager.shared.playSelected(spotifySong)
               }
            }
        }
    }

    private func skipPreviousSong() {
        if playlist.provider == .apple {
            AppleMusicManager.shared.skipPreviousSong()
        } else {
            if let current = selected, let index = playlist.songs.firstIndex(of: current), index > 0 {
                let song = playlist.songs[index-1]
                if let spotifySong = song.spotifySong {
                    SpotifyManager.shared.playSelected(spotifySong)
                }
            }
        }
    }

}

#Preview {
    PlayerView(playlist: PreviewData.playlist, selected: nil)
        .environmentObject(ViewModel())
}

struct PlayerSongView: View {
    let listing: PlaylistSong
    let isPlaying: Bool

    var imageUrl: URL? {
        if let song = listing.musicSong {
            return song.artwork?.url(width: 48, height: 48)
        } else {
            return URL(string: listing.spotifySong?.images.first(where: { $0.width == 64 && $0.height == 64})?.url ?? "")
        }
    }

    @ViewBuilder var actionImage: some View {
        if #available(iOS 17.0, *) {
            Image(systemName: isPlaying ? "speaker.wave.2.fill" : "play.circle")
                .tint(Color.white.opacity(isPlaying ? 1 : 0.6))
                .symbolEffect(.bounce.up.byLayer, value: isPlaying)
        } else {
            // Fallback on earlier versions
            Image(systemName: isPlaying ? "speaker.wave.2.fill" : "play.circle")
                .tint(Color.white.opacity(isPlaying ? 1 : 0.6))
        }
    }

    var body: some View {
        HStack {
            AppImageView(imageUrl: imageUrl)
                .background(Color.imagePlaceholder)
                .scaledToFit()
                .clipped()
                .frame(width: 64, height: 64)
                .clipShape(RoundedRectangle(cornerRadius: 8))
            VStack(alignment: .leading, spacing: 4) {
                Text(listing.item.song)
                    .font(.callout)
                    .fontWeight(.medium)
                    .foregroundStyle(.white.opacity(isPlaying ? 1 : 0.6))
                Text(listing.item.artist)
                    .font(.caption)
                    .foregroundStyle(.white.opacity(isPlaying ? 1 : 0.6))
            }
            Spacer()
            actionImage

        }
    }
}
