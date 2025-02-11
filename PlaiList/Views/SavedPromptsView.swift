//
//  SavedPromptsView.swift
//  PlaiList
//
//  Created by Bekir AKIN on 10.06.2024.
//

import SwiftUI

struct SavedPromptsView: View {
    @State var responses: [GenerativePlaylistModel] = []
    @State var playlist: GenerativePlaylistModel?
    @State var showList: Bool = false
    @Environment(\.router) var router
    @EnvironmentObject var viewModel: ViewModel
    var body: some View {
        ZStack {
            Color.background
            if responses.isEmpty {
                VStack {
                    Image(systemName: "icloud.slash.fill")
                        .resizable()
                        .frame(width: /*@START_MENU_TOKEN@*/100/*@END_MENU_TOKEN@*/, height: 100)
                        .foregroundStyle(Color.appText)
                    Text("You did not save any prompt results yet")
                        .foregroundStyle(Color.appText)
                }
            } else {
                List {
                    ForEach(responses) { response in
                        NavigationLink(value: response, label: {
                            Text(response.title)
                                .foregroundStyle(Color.appText)
                        })
                        .listRowBackground(RoundedRectangle(cornerRadius: 10).fill(Color.appSecondary))
                    }
                    .onDelete(perform: { indexSet in
                        guard let index = indexSet.first else { return}
                        let list = responses[index]
                        CoreDataStack.shared.deleteSaved(playlistId: list.id.uuidString)
                        responses.remove(at: index)
                    })
                }
                .padding()
                .listStyle(PlainListStyle())
                .background(Color.clear)
            }
        }
        .navigationDestination(for: GenerativePlaylistModel.self) { list in
            ScrollView {
                PlaylistPreviewView(result: list, fromSavedSection: true, showPlaylist: $showList)
                    .navigationTitle(list.title)
            }
            .background(Color.background)
        }
        .navigationDestination(isPresented: $showList) {
            if let model = viewModel.playlist {
                router.route(to: .playlist(list: model))
            }
        }
        .onAppear(
perform: {
                responses = CoreDataStack.shared.fetchPlaylists().map { list in
                    let arr = list.items?.compactMap({ item -> PlaylistItem? in
                        guard let item = item as? PlaylistItemEntity else { return nil }
                        return PlaylistItem(artist: item.artist ?? "", song: item.song ?? "", album: item.album ?? "")
                    })  ?? []
                    let playlistId = UUID(uuidString: list.playlistId ?? "") ?? UUID()
                    return GenerativePlaylistModel(
                        title: list.title ?? "",
                        playlist: arr,
                        prompt: list.prompt ?? "",
                        id: playlistId
                    )
                }
        })
    }
}

#Preview {
    SavedPromptsView()
        .background(Color.background)
}
