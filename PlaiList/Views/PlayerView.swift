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

    private let accentCrimson = Color(red: 0.98, green: 0.141, blue: 0.235)
    private let cardSurface = Color(red: 0.11, green: 0.11, blue: 0.118)
    private let obsidianBg = Color(red: 0.075, green: 0.075, blue: 0.082)

    var imageUrl: URL? {
        guard let playlist = viewModel.playlist, let selected = viewModel.selected else {
            return nil
        }
        if playlist.provider == .apple {
            return selected.musicSong?.artwork?.url(width: 400, height: 400)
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
            return selected.musicSong?.title ?? selected.item.song
        } else if playlist.provider == .youtube {
            return selected.youtubeVideo?.title ?? selected.item.song
        } else {
            return selected.spotifySong?.name ?? selected.item.song
        }
    }

    var artist: String {
        guard let playlist = viewModel.playlist, let selected = viewModel.selected else {
            return ""
        }
        if playlist.provider == .apple {
            return selected.musicSong?.artistName ?? selected.item.artist
        } else if playlist.provider == .youtube {
            return selected.youtubeVideo?.channelTitle ?? selected.item.artist
        } else {
            return selected.spotifySong?.artist ?? selected.item.artist
        }
    }

    var album: String {
        guard let playlist = viewModel.playlist, let selected = viewModel.selected else {
            return ""
        }
        if playlist.provider == .apple {
            return selected.musicSong?.albumTitle ?? ""
        } else {
            return ""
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
                .frame(width: 240, height: 240)
                .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
                .shadow(color: accentCrimson.opacity(0.25), radius: 20, x: 0, y: 10)
        } else if viewModel.playlist?.provider == .youtube,
            let videoId = viewModel.selected?.youtubeVideo?.id
        {
            YouTubePlayerView(videoId: videoId)
                .frame(maxWidth: .infinity)
                .frame(height: 215)
                .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
                .overlay(
                    RoundedRectangle(cornerRadius: 16, style: .continuous)
                        .stroke(Color.white.opacity(0.1), lineWidth: 1)
                )
        } else {
            AppImageView(imageUrl: imageUrl)
                .scaledToFit()
                .clipped()
                .frame(width: 240, height: 240)
                .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
        }
    }

    var body: some View {
        ZStack {
            obsidianBg.ignoresSafeArea()

            VStack(alignment: .center, spacing: 14) {
                Capsule()
                    .fill(Color.white.opacity(0.25))
                    .frame(width: 40, height: 5)
                    .padding(.top, 10)

                artwork
                    .padding(.top, 8)

                VStack(spacing: 4) {
                    Text(title)
                        .font(.system(size: 19, weight: .bold))
                        .foregroundStyle(.white)
                        .multilineTextAlignment(.center)
                        .lineLimit(2)

                    Text(artist)
                        .font(.system(size: 15, weight: .medium))
                        .foregroundStyle(accentCrimson)
                        .multilineTextAlignment(.center)
                        .lineLimit(1)

                    if !album.isEmpty {
                        Text(album)
                            .font(.system(size: 12, weight: .regular))
                            .foregroundStyle(.white.opacity(0.55))
                            .multilineTextAlignment(.center)
                            .lineLimit(1)
                    }
                }
                .padding(.horizontal, 16)

                HStack(spacing: 48) {
                    Button {
                        skipPreviousSong()
                    } label: {
                        Image(systemName: "backward.end.fill")
                            .font(.system(size: 26, weight: .semibold))
                            .foregroundStyle(.white)
                    }

                    Button {
                        playPause()
                    } label: {
                        ZStack {
                            Circle()
                                .fill(accentCrimson)
                                .frame(width: 60, height: 60)
                                .shadow(color: accentCrimson.opacity(0.4), radius: 10, x: 0, y: 4)
                            Image(systemName: isPlaying ? "pause.fill" : "play.fill")
                                .font(.system(size: 24, weight: .bold))
                                .foregroundStyle(.white)
                        }
                    }

                    Button {
                        skipNextSong()
                    } label: {
                        Image(systemName: "forward.end.fill")
                            .font(.system(size: 26, weight: .semibold))
                            .foregroundStyle(.white)
                    }
                }
                .padding(.vertical, 6)

                if viewModel.playlist?.provider == .youtube {
                    Button {
                        openOnYoutube()
                    } label: {
                        HStack(spacing: 8) {
                            Image(systemName: "play.rectangle.fill")
                                .font(.system(size: 16, weight: .bold))
                                .foregroundStyle(Color(red: 1.0, green: 0.15, blue: 0.15))
                            Text("Watch in YouTube App")
                                .font(.system(size: 14, weight: .semibold))
                                .foregroundStyle(.white)
                            Image(systemName: "arrow.up.right")
                                .font(.system(size: 12, weight: .bold))
                                .foregroundStyle(.white.opacity(0.6))
                        }
                        .padding(.horizontal, 18)
                        .padding(.vertical, 10)
                        .background(
                            Capsule(style: .continuous)
                                .fill(cardSurface)
                                .overlay(
                                    Capsule(style: .continuous)
                                        .stroke(Color.white.opacity(0.12), lineWidth: 1)
                                )
                        )
                    }
                }

                VStack(alignment: .leading, spacing: 8) {
                    Text("UP NEXT IN MIX")
                        .font(.system(size: 11, weight: .bold))
                        .tracking(1.1)
                        .foregroundStyle(.white.opacity(0.5))
                        .padding(.horizontal, 4)

                    ScrollView {
                        VStack(spacing: 8) {
                            ForEach(songs, id: \.item.id) { song in
                                Button {
                                    selected(song: song)
                                } label: {
                                    PlayerSongView(
                                        listing: song,
                                        isPlaying: viewModel.selected == song
                                    )
                                }
                                .buttonStyle(.plain)
                            }
                        }
                    }
                    .scrollIndicators(.hidden)
                }
                .padding(.top, 4)
            }
            .padding(.horizontal, 16)
            .padding(.bottom, 12)
        }
        .onAppear {
            playerObserver?.cancel()
            playerObserver = nil
            songObserver?.cancel()
            songObserver = nil

            if viewModel.playlist?.provider == .apple {
                playerObserver = AppleMusicManager.shared.playing.sink { playing in
                    self.isPlaying = playing
                }

                songObserver = AppleMusicManager.shared.playingSong.sink { song in
                    guard let song else { return }
                    viewModel.changed(song)
                }
            } else if viewModel.playlist?.provider == .youtube {
                self.isPlaying = true
            }

            loadTracks()
        }
        .onDisappear {
            playerObserver?.cancel()
            playerObserver = nil
            songObserver?.cancel()
            songObserver = nil
        }
    }

    private func openOnYoutube() {
        guard let uri = viewModel.selected?.youtubeVideo?.uri,
            let youtubeURL = URL(string: uri)
        else { return }
        openUrl(youtubeURL)
    }

    private func loadTracks() {
        guard let playlist = viewModel.playlist, let selected = viewModel.selected else { return }
        Task {
            if playlist.provider == .apple {
                AppleMusicManager.shared.loadTracks(playlist, selectedSong: selected)
            }
            FirebaseAnalytics.sendPlaying(track: selected)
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
        FirebaseAnalytics.sendPlaying(track: song)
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
        } else if playlist.provider == .youtube {
            self.isPlaying = false
        }
    }

    private func play() async throws {
        guard let playlist = viewModel.playlist else { return }
        if playlist.provider == .apple {
            try await AppleMusicManager.shared.play()
        } else if playlist.provider == .youtube {
            self.isPlaying = true
        }
    }

    private func skipNextSong() {
        guard let playlist = viewModel.playlist, !songs.isEmpty else { return }
        if playlist.provider == .apple {
            AppleMusicManager.shared.skipNextSong()
        } else if playlist.provider == .youtube {
            guard let currentIndex = songs.firstIndex(where: { $0 == viewModel.selected }) else {
                return
            }
            let nextIndex = (currentIndex + 1) % songs.count
            selected(song: songs[nextIndex])
        }
    }

    private func skipPreviousSong() {
        guard let playlist = viewModel.playlist, !songs.isEmpty else { return }
        if playlist.provider == .apple {
            AppleMusicManager.shared.skipPreviousSong()
        } else if playlist.provider == .youtube {
            guard let currentIndex = songs.firstIndex(where: { $0 == viewModel.selected }) else {
                return
            }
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

    private let accentCrimson = Color(red: 0.98, green: 0.141, blue: 0.235)
    private let cardSurface = Color(red: 0.11, green: 0.11, blue: 0.118)

    var imageUrl: URL? {
        if let musicSong = listing.musicSong {
            return musicSong.artwork?.url(width: 96, height: 96)
        } else if let youtubeVideo = listing.youtubeVideo {
            return URL(string: youtubeVideo.thumbnail)
        }
        return nil
    }

    @ViewBuilder var actionImage: some View {
        Image(systemName: isPlaying ? "waveform" : "play.circle")
            .font(.system(size: 18, weight: .semibold))
            .foregroundStyle(isPlaying ? accentCrimson : Color.white.opacity(0.5))
            .symbolEffect(.bounce.up.byLayer, value: isPlaying)
    }

    var body: some View {
        HStack(spacing: 12) {
            AppImageView(imageUrl: imageUrl)
                .background(Color.promptBackground)
                .scaledToFit()
                .clipped()
                .frame(width: 48, height: 48)
                .clipShape(RoundedRectangle(cornerRadius: 8, style: .continuous))

            VStack(alignment: .leading, spacing: 3) {
                Text(listing.item.song)
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundStyle(isPlaying ? accentCrimson : .white)
                    .lineLimit(1)
                Text(listing.item.artist)
                    .font(.system(size: 12, weight: .regular))
                    .foregroundStyle(.white.opacity(0.6))
                    .lineLimit(1)
            }
            Spacer()
            actionImage
        }
        .padding(10)
        .background(
            RoundedRectangle(cornerRadius: 12, style: .continuous)
                .fill(isPlaying ? accentCrimson.opacity(0.14) : cardSurface)
                .overlay(
                    RoundedRectangle(cornerRadius: 12, style: .continuous)
                        .stroke(
                            isPlaying ? accentCrimson.opacity(0.5) : Color.white.opacity(0.05),
                            lineWidth: 1
                        )
                )
        )
    }
}
