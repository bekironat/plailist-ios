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
        selected?.musicSong?.artwork?.url(width: 256, height: 256)
    }

    var title: String {
        selected?.musicSong?.title ?? ""
    }

    var artist: String {
        selected?.musicSong?.artistName ?? ""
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
        }
    }
}

#Preview {
    MiniPlayer()
        .environmentObject(ViewModel())
}
