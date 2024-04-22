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
    @State var provider: PlaylistProvider?
    @State var loading: Bool = false
    @State var musicAuthorizationStatus: MusicAuthorization.Status = MusicAuthorization.Status.notDetermined
    @EnvironmentObject var viewModel: ViewModel
    @Binding var showPlaylist: Bool

    let spotifyAvailable = SpotifyManager.shared.isSpotifyAvalaible

    fileprivate func continueToAppleMusic() {
        viewModel.stopPlaying()
        provider = .apple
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
        provider = .spotify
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
                    ForEach(result.playlist) { song in
                        VStack(alignment: .leading, spacing: 8) {
                            Text(song.song)
                                .foregroundStyle(.white)
                                .font(.headline)
                                .frame(maxWidth: .greatestFiniteMagnitude, alignment: .leading)
                            Text(song.artist)
                                .foregroundStyle(.gray)
                                .font(.caption2)
                                .frame(maxWidth: .greatestFiniteMagnitude, alignment: .leading)
                            if let album = song.album {
                                Text(album)
                                    .foregroundStyle(.gray)
                                    .font(.caption2)
                                    .frame(maxWidth: .greatestFiniteMagnitude, alignment: .leading)
                            }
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
                HStack {
                    if viewModel.loading, provider == .apple {
                        ProgressView()
                            .tint(.white)
                            .padding(.leading, 8)
                    }
                    (Text("Generate a ") + Text(Image(systemName: "applelogo")) + Text(" Music").font(.system(size: 20, weight: .bold)) + Text(" playlist"))
                        .foregroundStyle(.white)
                        .font(.system(size: 20))
                        .padding()
                }
                .background {
                    RoundedRectangle(cornerRadius: 8)
                        .fill(Color.black)
                        .frame(height: 48)
                }
            }
            .disabled(viewModel.loading)
            if spotifyAvailable {
                Button {
                    continueToSpotify()
                } label: {
                    HStack {
                        if viewModel.loading , provider == .spotify {
                            ProgressView()
                                .tint(.white)
                                .padding(.leading, 8)
                        }
                        (Text("Generate a ") + Text("Spotify").font(.system(size: 20, weight: .bold)) + Text(" playlist"))
                            .foregroundStyle(.white)
                            .font(.system(size: 20))
                            .padding()
                    }
                    .background {
                        RoundedRectangle(cornerRadius: 8)
                            .fill(Color.spotify)
                            .frame(height: 48)
                    }
                }
                .disabled(viewModel.loading)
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
