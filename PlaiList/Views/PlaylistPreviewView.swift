//
//  PlaylistView.swift
//  PlaiList
//
//  Created by Bekir AKIN on 23.02.2024.
//

import SwiftUI
import MusicKit

struct PlaylistPreviewView: View {

    let result: GenerativePlaylistModel
    @State var hasMissingSong: Bool = false
    @State var loading: Bool = false
    @State var musicAuthorizationStatus: MusicAuthorization.Status = MusicAuthorization.Status.notDetermined
    @EnvironmentObject var viewModel: ViewModel
    @Binding var showPlaylist: Bool

    let spotifyAvailable = SpotifyManager.shared.isSpotifyAvalaible

    fileprivate func continueToAppleMusic() {
        viewModel.stopPlaying()
        switch musicAuthorizationStatus {
        case .authorized:
            Task {
                await viewModel.searchAndGenerateList(provider: .apple, result: result)
                showPlaylist = true
            }
        default:
            print("Error")
        }
    }

    fileprivate func continueToSpotify() {
        viewModel.stopPlaying()
        if SpotifyManager.shared.isValidToken {
            Task {
                await viewModel.searchAndGenerateList(provider: .spotify, result: result)
                showPlaylist = true
            }
        } else {
            SpotifyManager.shared.authorize()
        }
    }

    var body: some View {
        ZStack {
            Color.background.ignoresSafeArea()
            VStack {
                    VStack(alignment: .leading) {
                        Spacer(minLength: 16)
                        ForEach(result.playlist, id: \.song) { song in
                            VStack(alignment: .leading, spacing: 8) {
                                Text(song.song)
                                    .foregroundStyle(.white)
                                    .font(.headline)
                                    .frame(maxWidth: .greatestFiniteMagnitude, alignment: .leading)
                                Text(song.artist)
                                    .foregroundStyle(.gray)
                                    .font(.caption2)
                                    .frame(maxWidth: .greatestFiniteMagnitude, alignment: .leading)
                            }
                            .padding(.bottom, 8)
                            .padding(.horizontal, 32)
                        }
                    }
                playlistActions()
            }
            if loading {
                LoadingView()
            }
        }
        .navigationTitle("\(result.title)")
        .navigationBarTitleDisplayMode(.inline)
        .onAppear(perform: {
            Task {
                viewModel.stopPlaying()
                self.musicAuthorizationStatus = await MusicAuthorization.request()
            }
        })
    }

    @ViewBuilder func playlistActions() -> some View {
        VStack {
            Button {
                continueToAppleMusic()
            } label: {
                (Text("Generate a ") + Text(Image(systemName: "applelogo")) + Text(" Music").font(.system(size: 20, weight: .bold)) + Text(" playlist"))
                    .foregroundStyle(.white)
                    .font(.system(size: 20))
                    .padding()
                    .background {
                        RoundedRectangle(cornerRadius: 8)
                            .fill(Color.black)
                            .frame(height: 48)
                    }
            }
            if spotifyAvailable {
                Button {
                    continueToSpotify()
                } label: {
                    (Text("Generate a ") + Text("Spotify").font(.system(size: 20, weight: .bold)) + Text(" playlist"))
                        .foregroundStyle(.white)
                        .font(.system(size: 20))
                        .padding()
                        .background {
                            RoundedRectangle(cornerRadius: 8)
                                .fill(Color.spotify)
                                .frame(height: 48)
                        }
                }
            }
        }
    }

    private func previewTitle(item: PlaylistItem) -> String {
        "\(item.song) - \(item.artist)"
    }
}

#Preview {
    NavigationStack {
        PlaylistPreviewView(result: PreviewData.result, showPlaylist: .constant(false))
            .environmentObject(ViewModel())
    }
}
