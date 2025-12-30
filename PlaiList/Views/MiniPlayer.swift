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

    @State private var selected: PlaylistSong?
    @State private var isPlaying: Bool = false

    @State var appleSongCancellable: AnyCancellable?
    @State var applePlayingCancellable: AnyCancellable?

    @EnvironmentObject var viewModel: ViewModel

    var imageUrl: URL? {
        if let musicSong = selected?.musicSong {
            return musicSong.artwork?.url(width: 256, height: 256)
        } else if let youtubeVideo = selected?.youtubeVideo {
            return URL(string: youtubeVideo.thumbnail)
        }
        return nil
    }

    var title: String {
        selected?.musicSong?.title ?? selected?.youtubeVideo?.title ?? ""
    }

    var artist: String {
        selected?.musicSong?.artistName ?? selected?.youtubeVideo?.channelTitle ?? ""
    }

    var album: String {
        selected?.musicSong?.albumTitle ?? ""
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
        .padding(12)
        .background(.ultraThinMaterial)
        .clipShape(RoundedRectangle(cornerRadius: 16))
        .shadow(color: .black.opacity(0.1), radius: 10, x: 0, y: 5)
        .padding(.horizontal)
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
        }
        .onDisappear(perform: {
            appleSongCancellable?.cancel()
            applePlayingCancellable?.cancel()
            applePlayingCancellable = nil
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
        }
    }

    private func play() async throws {
        guard let playlist = viewModel.playlist else { return }
        if playlist.provider == .apple {
            try await AppleMusicManager.shared.play()
        } else if playlist.provider == .youtube {
            guard let selected = selected, let videoId = selected.youtubeVideo?.id,
                let url = URL(string: "https://www.youtube.com/watch?v=\(videoId)")
            else { return }
            await UIApplication.shared.open(url)
        }
    }
}

#Preview {
    MiniPlayer()
        .environmentObject(ViewModel())
}
