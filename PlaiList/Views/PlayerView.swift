//
//  PlayerView.swift
//  PlaiList
//
//  Created by Bekir AKIN on 23.02.2024.
//

import Combine
import MusicKit
import NukeUI
import SwiftUI

struct PlayerView: View {

    @Environment(\.openURL) var openUrl
    @EnvironmentObject var viewModel: ViewModel
    @State private var isPlaying: Bool = false

    @State private var songObserver: AnyCancellable? = nil
    @State private var playerObserver: AnyCancellable? = nil
    @State private var spotifyObserver: AnyCancellable? = nil

    var imageUrl: URL? {
        guard let playlist = viewModel.playlist, let selected = viewModel.selected else {
            return nil
        }
        if playlist.provider == .apple {
            return selected.musicSong?.artwork?.url(width: 256, height: 256)
        } else if playlist.provider == .youtube {
            return URL(string: selected.youtubeVideo?.thumbnail ?? "")
        } else {
            return URL(
                string: selected.spotifySong?.images.first(where: {
                    $0.width == 300 && $0.height == 300
                })?.url ?? "")
        }
    }

    var title: String {
        guard let playlist = viewModel.playlist, let selected = viewModel.selected else {
            return ""
        }
        if playlist.provider == .apple {
            return selected.musicSong?.title ?? ""
        } else if playlist.provider == .youtube {
            return selected.youtubeVideo?.title ?? ""
        } else {
            return selected.spotifySong?.name ?? ""
        }
    }

    var artist: String {
        guard let playlist = viewModel.playlist, let selected = viewModel.selected else {
            return ""
        }
        if playlist.provider == .apple {
            return selected.musicSong?.artistName ?? ""
        } else if playlist.provider == .youtube {
            return selected.youtubeVideo?.channelTitle ?? ""
        } else {
            return selected.spotifySong?.artist ?? ""
        }
    }

    var album: String {
        guard let playlist = viewModel.playlist, let selected = viewModel.selected else {
            return ""
        }
        if playlist.provider == .apple {
            return selected.musicSong?.albumTitle ?? ""
        } else if playlist.provider == .youtube {
            return ""
        } else {
            return selected.spotifySong?.album ?? ""
        }
    }

    var songs: [PlaylistSong] {
        viewModel.playlist?.songs ?? []
    }

    @ViewBuilder var artwork: some View {
        if viewModel.playlist?.provider == .apple {
            AppImageView(imageUrl: imageUrl)
                .scaledToFit()
                .clipped()
                .frame(width: 256, height: 256)
                .clipShape(RoundedRectangle(cornerRadius: 8))
        } else if viewModel.playlist?.provider == .youtube, let videoId = viewModel.selected?.youtubeVideo?.id {
            YouTubePlayerView(videoId: videoId)
                .frame(width: 256, height: 256)
                .clipShape(RoundedRectangle(cornerRadius: 8))
        } else {
            AppImageView(imageUrl: imageUrl)
                .scaledToFit()
                .clipped()
                .frame(width: 256, height: 256)
        }
    }

    var body: some View {
        VStack(alignment: .center, spacing: 16) {
            artwork
                .padding(.top, 32)

            Text(artist)
                .font(.title)
                .padding(.top, 1)
                .foregroundStyle(.appText)
                .fontWeight(.medium)
                .multilineTextAlignment(.center)

            Text(title)
                .font(.headline)
                .fontWeight(.semibold)
                .padding(.top, 1)
                .foregroundStyle(.appText)
                .multilineTextAlignment(.center)

            Text(album)
                .font(.headline)
                .padding(.top, 1)
                .fontWeight(.semibold)
                .foregroundStyle(.appText)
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
            .padding(.top, 1)
            .tint(.white)

            if viewModel.playlist?.provider == .youtube {
                Button {
                    openOnSpotify()
                } label: {
                    HStack(spacing: 8) {
                        Spacer()
                        Text("Play on")
                            .foregroundStyle(Color.appText)
                            .font(.system(size: 20, weight: .bold))
                        Image("SpotifyLogo")
                            .resizable()
                            .frame(width: 116, height: 34)
                        Spacer()
                    }
                    .background {
                        RoundedRectangle(cornerRadius: 8)
                            .fill(Color.black)
                            .frame(height: 48)
                    }
                    .padding()
                }
                .padding(.bottom, 0)
            }

            ScrollView {
                VStack {
                    ForEach(songs, id: \.item.id) { song in
                        Button {
                            selected(song: song)
                        } label: {
                            PlayerSongView(listing: song, isPlaying: viewModel.selected == song)
                        }
                    }
                }
            }
            .padding(.top, 16)
            .scrollIndicators(.hidden)
        }
        .padding(.horizontal)
        .padding(.vertical, 8)
        .padding(.vertical, 8)
        .onAppear(perform: {
            playerObserver?.cancel()
            playerObserver = nil
            songObserver?.cancel()
            songObserver = nil
            spotifyObserver?.cancel()
            spotifyObserver = nil

            playerObserver = AppleMusicManager.shared.playing.sink { playing in
                self.isPlaying = playing
            }

            songObserver = AppleMusicManager.shared.playingSong.sink { song in
                guard let song else { return }
                viewModel.changed(song)
            }

            loadTracks()
        })
        .onDisappear {
            playerObserver?.cancel()
            playerObserver = nil
            songObserver?.cancel()
            songObserver = nil
            spotifyObserver?.cancel()
            spotifyObserver = nil
        }
    }

    private func openOnSpotify() {
        guard let uri = viewModel.selected?.spotifySong?.uri, let spotifyUrl = URL(string: uri)
        else { return }
        openUrl(spotifyUrl)
    }

    private func openOnYoutube() {
        guard let uri = viewModel.selected?.youtubeVideo?.uri, let youtubeURL = URL(
            string: uri
        )
        else { return }
        openUrl(youtubeURL)
    }

    private func loadTracks() {
        guard let playlist = viewModel.playlist, let selected = viewModel.selected else { return }
        Task {
            if playlist.provider == .apple {
                AppleMusicManager.shared.loadTracks(playlist, selectedSong: selected)
            }
            viewModel.playlistLoaded()
        }
    }

    private func selected(song: PlaylistSong) {
        guard let playlist = viewModel.playlist else { return }
        if playlist.provider == .apple {
            AppleMusicManager.shared.pause()
            AppleMusicManager.shared.loadTracks(playlist, selectedSong: song)
            viewModel.changed(song)
        } else if playlist.provider == .youtube {
            viewModel.changed(song)
            self.isPlaying = true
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
        guard let playlist = viewModel.playlist else { return }
        if playlist.provider == .apple {
            AppleMusicManager.shared.pause()
        }
    }

    private func play() async throws {
        guard let playlist = viewModel.playlist, let selected = viewModel.selected else { return }
        if playlist.provider == .apple {
            try await AppleMusicManager.shared.play()
        } else if playlist.provider == .youtube {
            // For now, we rely on the YouTubePlayerView's autoplay.
            // We can improve this later with a full YouTube player controller.
            self.isPlaying = true
        }
    }

    private func skipNextSong() {
        guard let playlist = viewModel.playlist else { return }
        if playlist.provider == .apple {
            AppleMusicManager.shared.skipNextSong()
        } else if playlist.provider == .youtube {
            guard let currentIndex = songs.firstIndex(where: { $0 == viewModel.selected }) else { return }
            let nextIndex = (currentIndex + 1) % songs.count
            selected(song: songs[nextIndex])
        }
    }

    private func skipPreviousSong() {
        guard let playlist = viewModel.playlist else { return }
        if playlist.provider == .apple {
            AppleMusicManager.shared.skipPreviousSong()
        } else if playlist.provider == .youtube {
            guard let currentIndex = songs.firstIndex(where: { $0 == viewModel.selected }) else { return }
            let previousIndex = (currentIndex - 1 + songs.count) % songs.count
            selected(song: songs[previousIndex])
        }
    }

}

#Preview {
    PlayerView()
        .environmentObject(ViewModel())
}

struct PlayerSongView: View {
    let listing: PlaylistSong
    let isPlaying: Bool

    var imageUrl: URL? {
        if let musicSong = listing.musicSong {
            return musicSong.artwork?.url(width: 48, height: 48)
        } else if let youtubeVideo = listing.youtubeVideo {
            return URL(string: youtubeVideo.thumbnail)
        }
        return nil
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
                .background(Color.promptBackground)
                .scaledToFit()
                .clipped()
                .frame(width: 64, height: 64)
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
