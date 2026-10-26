//
//  MiniPlayer.swift
//  PlaiList
//
//  Created by Bekir AKIN on 26.03.2024.
//

import Combine
import MusicKit
import NukeUI
import SwiftUI

struct MiniPlayer: View {

    @State private var isPlaying: Bool = false

    @State var appleSongCancellable: AnyCancellable?
    @State var applePlayingCancellable: AnyCancellable?

    @EnvironmentObject var viewModel: ViewModel

    private let accentCrimson = Color(red: 0.98, green: 0.141, blue: 0.235)

    private var activeSong: PlaylistSong? {
        viewModel.selected
    }

    var imageUrl: URL? {
        if let musicSong = activeSong?.musicSong {
            return musicSong.artwork?.url(width: 120, height: 120)
        } else if let youtubeVideo = activeSong?.youtubeVideo {
            return URL(string: youtubeVideo.thumbnail)
        }
        return nil
    }

    var title: String {
        activeSong?.musicSong?.title
            ?? activeSong?.youtubeVideo?.title
            ?? activeSong?.item.song
            ?? ""
    }

    var artist: String {
        activeSong?.musicSong?.artistName
            ?? activeSong?.youtubeVideo?.channelTitle
            ?? activeSong?.item.artist
            ?? ""
    }

    var body: some View {
        HStack(spacing: 12) {
            LazyImage(url: imageUrl) { state in
                if let image = state.image {
                    image
                        .resizable()
                        .scaledToFill()
                } else {
                    ZStack {
                        Color.white.opacity(0.08)
                        Image(systemName: "waveform")
                            .foregroundStyle(accentCrimson)
                    }
                }
            }
            .frame(width: 44, height: 44)
            .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))

            VStack(alignment: .leading, spacing: 2) {
                Text(title)
                    .font(.system(size: 14, weight: .bold))
                    .foregroundStyle(.white)
                    .lineLimit(1)
                Text(artist)
                    .font(.system(size: 12, weight: .medium))
                    .foregroundStyle(.white.opacity(0.65))
                    .lineLimit(1)
            }
            Spacer()
            Button {
                playPause()
            } label: {
                Image(systemName: isPlaying ? "pause.fill" : "play.fill")
                    .font(.system(size: 18, weight: .bold))
                    .foregroundStyle(.white)
                    .frame(width: 36, height: 36)
                    .background(Circle().fill(accentCrimson))
            }
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 8)
        .background(
            RoundedRectangle(cornerRadius: 16, style: .continuous)
                .fill(Color(red: 0.12, green: 0.12, blue: 0.14).opacity(0.96))
                .overlay(
                    RoundedRectangle(cornerRadius: 16, style: .continuous)
                        .stroke(Color.white.opacity(0.12), lineWidth: 1)
                )
        )
        .shadow(color: .black.opacity(0.35), radius: 12, x: 0, y: 6)
        .padding(.horizontal, 16)
        .onTapGesture {
            viewModel.showPlayer = true
        }
        .onAppear {
            if viewModel.playlist?.provider == .youtube {
                isPlaying = true
            }
            appleSongCancellable = AppleMusicManager.shared.playingSong.sink { song in
                guard let song else { return }
                viewModel.changed(song)
            }
            applePlayingCancellable = AppleMusicManager.shared.playing.sink { playing in
                if viewModel.playlist?.provider == .apple {
                    isPlaying = playing
                }
            }
        }
        .onDisappear {
            appleSongCancellable?.cancel()
            applePlayingCancellable?.cancel()
            applePlayingCancellable = nil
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
            viewModel.showPlayer = true
        }
    }
}

#Preview {
    MiniPlayer()
        .environmentObject(ViewModel())
}
