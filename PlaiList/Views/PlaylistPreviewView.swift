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
    @Environment(\.router) var router
    @EnvironmentObject var viewModel: ViewModel

    @State var playlist: Playlist?
    @State var showPlaylist = false
    @State var hasMissingSong: Bool = false
    @State var loading: Bool = false
    @State var alertMessage: AlertMessage?
    @State var musicAuthorizationStatus: MusicAuthorization.Status = MusicAuthorization.Status.notDetermined

    fileprivate func continueToAppleMusic() {
        playlist = nil
        showPlaylist = false
        viewModel.stopPlaying()
        switch musicAuthorizationStatus {
        case .authorized:
            Task {
                await self.searchAndGenerateList(provider: .apple)
            }
        default:
            print("Error")
        }
    }

    fileprivate func continueToSpotify() {
        playlist = nil
        showPlaylist = false
        viewModel.stopPlaying()
        if SpotifyManager.shared.isValidToken {
            Task {
                await self.searchAndGenerateList(provider: .spotify)
            }
        } else {
            SpotifyManager.shared.authorize()
        }
    }

    var body: some View {
        ZStack {
            Color.background.ignoresSafeArea()
            VStack {
                ScrollView {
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
                }
                playlistActions()
            }
            if loading {
                LoadingView()
            }
        }
        .navigationTitle("\(result.title)")
        .navigationBarTitleDisplayMode(.inline)
        .navigationDestination(isPresented: $showPlaylist) {
            if let model = playlist {
                router.route(to: .playlist(list: model))
            }
        }
        .onReceive(NotificationCenter.default.publisher(for: SpotifyManager.SpotifyConnectionNotification)) { notification in
            guard let state = notification.object as? SpotifyConnectionStatus else { return }
            switch state {
            case .connected:
                if !self.showPlaylist {
                    Task {
                        await searchAndGenerateList(provider: .spotify)
                    }
                }
            case .disconnected(let errorMessage):
                alertMessage = AlertMessage(name: "Spotify Connection Error", message: errorMessage ?? "Spotify app connection can not be verified")
            }
        }
        .alert(item: $alertMessage) { item in
            Alert(title: Text(item.name), message: Text(item.message), dismissButton: .cancel(Text("OK")))
        }
        .task {
            viewModel.stopPlaying()
            self.musicAuthorizationStatus = await MusicAuthorization.request()
        }
    }

    @ViewBuilder func playlistActions() -> some View {
        HStack {
            Spacer()
            Button {
                continueToAppleMusic()
            } label: {
                (Text("Generate a ") + Text(Image(systemName: "applelogo")) + Text(" Music").font(.system(size: 20, weight: .bold)) + Text(" playlist"))
                    .foregroundStyle(.white)
                    .font(.system(size: 20))
                    .padding()
                    .background {
                        RoundedRectangle(cornerRadius: 20)
                            .fill(Color.black)
                            .frame(height: 68)
                    }
            }

            Button {
                continueToSpotify()
            } label: {
                (Text("Generate a ") + Text("Spotify").font(.system(size: 20, weight: .bold)) + Text(" playlist"))
                    .foregroundStyle(.white)
                    .font(.system(size: 20))
                    .padding()
                    .background {
                        RoundedRectangle(cornerRadius: 20)
                            .fill(Color.spotify)
                            .frame(height: 64)
                    }
            }

            Spacer()
        }
        .padding(8)
    }

    fileprivate func searchInAppleMusic(_ item: PlaylistItem) async -> PlaylistSong?  {
        do {
            let searchTerm = "\(item.artist) , \(item.song)"
            var searchRequest = MusicCatalogSearchRequest(term: searchTerm, types: [Song.self])
            searchRequest.limit = 1
            let searchResponse = try await searchRequest.response()
            return PlaylistSong(item: item, musicSong: searchResponse.songs.first, spotifySong: nil)
        } catch {
            print("Not found Song: \(item.song) Artist: \(item.artist)")
            return nil
        }
    }

    fileprivate func searchInSpotify(_ item: PlaylistItem) async -> PlaylistSong? {
        do {
            let searchResponse = try await SpotifyManager.shared.search(artist: item.artist, song: item.song)
            if let song = searchResponse.tracks.items.first {
                let artwork = song.album.images?.map({ SpotifySong.SpotifyArtwork(url: $0.url,
                                                                                  width: $0.width,
                                                                                  height: $0.height)}) ?? []
                return PlaylistSong(item: item,
                                    musicSong: nil,
                                    spotifySong: SpotifySong(id: song.id,
                                                             name: song.name,
                                                             uri: song.uri,
                                                             artist: song.artists.first?.name ?? "",
                                                             album: song.album.name,
                                                             images: artwork))
            }

        } catch {
            print("Not found Song: \(item.song) Artist: \(item.artist)")
        }
        return nil
    }

    private func searchAndGenerateList(provider: PlaylistProvider) async {
        self.loading = true
        if provider == .apple {
            self.playlist = await generateListForAppleMusic()
        } else {
            self.playlist = await generateListForSpotify()
        }
        self.loading = false
        self.showPlaylist = true
    }

    private func generateListForAppleMusic()  async -> Playlist {
        var list = Playlist(title: result.title, provider: .apple)
        for item in result.playlist {
            if let song = await searchInAppleMusic(item) {
                list.songs.append(song)
            }
        }
        return list
    }

    private func generateListForSpotify() async -> Playlist {
        var list = Playlist(title: result.title, provider: .spotify)
        for item in result.playlist {
            if let song = await searchInSpotify(item) {
                list.songs.append(song)
            }
        }
        return list
    }

    private func previewTitle(item: PlaylistItem) -> String {
        "\(item.song) - \(item.artist)"
    }
}

#Preview {
    NavigationStack {
        PlaylistPreviewView(result: PreviewData.result)
            .environmentObject(ViewModel())
    }
}
