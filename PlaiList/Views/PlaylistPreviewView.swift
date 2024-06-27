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
    var fromSavedSection: Bool = false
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
            VStack {
                VStack(alignment: .leading) {
                    Spacer(minLength: 16)
                    ForEach(result.playlist) { song in
                        VStack(alignment: .leading, spacing: 8) {
                            Text(song.song)
                                .foregroundStyle(Color.appText)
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
        .navigationTitle("\(result.title)")
        .navigationBarTitleDisplayMode(.inline)
        .onAppear(perform: {
            Task {
                self.musicAuthorizationStatus = await MusicAuthorization.request()
            }
        })
    }

    @ViewBuilder func appleMusicAction() -> some View {
        Button {
            continueToAppleMusic()
        } label: {
            HStack {
                if viewModel.loading, provider == .apple {
                    ProgressView()
                        .tint(.white)
                        .padding(.leading, 8)
                }
                HStack(spacing: 8) {
                    Spacer()
                    (Text(Image(systemName: "applelogo")).font(.system(size: 28, weight: .bold)) + Text(" Music").font(.system(size: 22, weight: .bold)))
                        .foregroundStyle(Color.appText)
                        .frame(width: 96, height: 34)
                    Text("playlist")
                        .foregroundStyle(Color.appText)
                        .font(.system(size: 18))
                    Spacer()
                }
                .padding()
            }
            .background {
                RoundedRectangle(cornerRadius: 8)
                    .fill(Color.black)
                    .frame(height: 48)
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 0)
        }
        .disabled(viewModel.loading)
        .padding(.horizontal, 8)
        .padding(.vertical, 0)
    }
    
    @ViewBuilder func spotifyAction() -> some View {
        Button {
            continueToSpotify()
        } label: {
            HStack {
                if viewModel.loading , provider == .spotify {
                    ProgressView()
                        .tint(.white)
                        .padding(.leading, 8)
                }
                HStack(spacing: 8) {
                    Spacer()
                    Image("SpotifyLogo")
                        .resizable()
                        .frame(width: 116, height: 34)
                    Text("playlist")
                        .foregroundStyle(Color.appText)
                        .font(.system(size: 18))
                    Spacer()
                }
                .padding()
            }
            .background {
                RoundedRectangle(cornerRadius: 8)
                    .fill(Color.black)
                    .frame(height: 48)
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 0)
        }
        .disabled(viewModel.loading)
        .padding(.horizontal, 8)
        .padding(.vertical, 0)
    }
    
    @ViewBuilder func saveAction() -> some View {
         Button {
            saveGenerativeResponse()
        } label: {
            HStack {
                if viewModel.loading {
                    ProgressView()
                        .tint(.white)
                        .padding(.leading, 8)
                }
                HStack(spacing: 8) {
                    Spacer()
                    Text("Save the Prompt")
                        .foregroundStyle(Color.appText)
                        .font(.system(size: 18))
                    Spacer()
                }
                .padding()
            }
            .background {
                RoundedRectangle(cornerRadius: 8)
                    .fill(Color.black)
                    .frame(height: 48)
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 0)
        }
    }
    
    @ViewBuilder func playlistActions() -> some View {
        VStack(spacing: 0) {
            appleMusicAction()

            if spotifyAvailable {
                spotifyAction()
            }
            if !fromSavedSection {
                saveAction()
                .disabled(viewModel.loading)
                .padding(.horizontal, 8)
                .padding(.vertical, 0)
            }

        }
        .padding(.bottom, 16)
    }

    private func saveGenerativeResponse() {
        CoreDataStack.shared.savePlaylist(title: result.title,
                                          prompt: result.prompt ?? "",
                                          id: result.id,
                                          items: result.playlist)
    }

    private func previewTitle(item: PlaylistItem) -> String {
        "\(item.song) - \(item.artist)"
    }
}

#Preview {
    NavigationStack {
        ScrollView {
            PlaylistPreviewView(result: PreviewData.result, showPlaylist: .constant(false))
                .environmentObject(ViewModel())
        }
    }
}
