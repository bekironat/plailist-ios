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

    @State var playlist: Playlist?
    @State var showPlaylist = false
    @State var hasMissingSong: Bool = false
    @State var loading: Bool = false

    var body: some View {
        ZStack {
            List {
                ForEach(result.playlist, id: \.song) {
                    Label(previewTitle(item: $0), systemImage: "headphones")
                }
                HStack {
                    Spacer()
                    Button {
                        generateList()
                    } label: {
                        (Text("Generate ") + Text(Image(systemName: "applelogo")) + Text(" Music playlist"))
                            .foregroundStyle(.white)
                            .padding()
                    }
                    .background {
                        RoundedRectangle(cornerRadius: 20)
                            .fill(Color.black)
                    }
                    Spacer()
                }
            }
            .scrollContentBackground(.hidden)

            if loading {
                VStack {
                    ProgressView()
                        .tint(.white)
                        .padding(4)
                    Text("Loading")
                        .font(.callout)
                        .fontWeight(.semibold)
                        .tint(.white)
                }
                .frame(width: 120, height: 120)
                .background {
                    RoundedRectangle(cornerRadius: 20)
                        .fill(Color.appSecondary)
                }
            }
        }
        .ignoresSafeArea()
        .padding()
        .background(Color.background)
        .navigationDestination(isPresented:  $showPlaylist) {
            if let model = playlist {
                router.route(to: .playlist(list: model))
            }
        }
    }

    private func generateList() {
        Task {
            let musicAuthorizationStatus = await MusicAuthorization.request()
            switch musicAuthorizationStatus {
            case .authorized:
                self.searchAndGenerateList()
            default:
                print("Error")
            }
        }
    }

    private func searchAndGenerateList() {
        Task {
            var playlist = Playlist(title: result.title)
            self.loading = true
            for item in result.playlist {
                do {
                    let searchTerm = "\(item.artist) , \(item.song)"
                    var searchRequest = MusicCatalogSearchRequest(term: searchTerm, types: [Song.self])
                    searchRequest.limit = 1
                    let searchResponse = try await searchRequest.response()
                    print("Found Song: \(searchResponse.songs.first?.title) Artist: \(searchResponse.songs.first?.artistName)")
                    playlist.songs.append(PlaylistSong(item: item, song: searchResponse.songs.first))
                } catch {
                    self.hasMissingSong = true
                    print("Not found Song: \(item.song) Artist: \(item.artist)")
                }
            }
            self.loading = false
            self.playlist = playlist
            self.showPlaylist = true
        }
    }

    private func previewTitle(item: PlaylistItem) -> String {
        "\(item.song) - \(item.artist)"
    }
}

#Preview {
    PlaylistPreviewView(result: PreviewData.result)
}
