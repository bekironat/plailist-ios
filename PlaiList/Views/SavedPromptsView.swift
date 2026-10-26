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

    private let accentCrimson = Color(red: 0.98, green: 0.141, blue: 0.235)
    private let cardSurface = Color(red: 0.11, green: 0.11, blue: 0.118)

    var body: some View {
        ZStack {
            Color(red: 0.075, green: 0.075, blue: 0.082)
                .ignoresSafeArea()

            if responses.isEmpty {
                VStack(spacing: 14) {
                    ZStack {
                        Circle()
                            .fill(accentCrimson.opacity(0.14))
                            .frame(width: 84, height: 84)
                        Image(systemName: "music.note.list")
                            .font(.system(size: 34, weight: .semibold))
                            .foregroundStyle(accentCrimson)
                    }
                    Text("No Saved Mixes Yet")
                        .font(.system(size: 20, weight: .bold))
                        .foregroundStyle(.white)
                    Text("Generate a mix in the Studio and tap \"Save Mix to Library\" to keep it here for quick Apple Music or YouTube playback.")
                        .font(.system(size: 14))
                        .foregroundStyle(.white.opacity(0.6))
                        .multilineTextAlignment(.center)
                        .padding(.horizontal, 40)
                }
            } else {
                List {
                    ForEach(responses) { response in
                        NavigationLink(value: response) {
                            HStack(spacing: 14) {
                                ZStack {
                                    RoundedRectangle(cornerRadius: 12, style: .continuous)
                                        .fill(
                                            LinearGradient(
                                                colors: [
                                                    accentCrimson,
                                                    Color(red: 0.55, green: 0.08, blue: 0.25),
                                                ],
                                                startPoint: .topLeading,
                                                endPoint: .bottomTrailing
                                            )
                                        )
                                        .frame(width: 48, height: 48)
                                    Image(systemName: "waveform")
                                        .font(.system(size: 18, weight: .bold))
                                        .foregroundStyle(.white)
                                }

                                VStack(alignment: .leading, spacing: 4) {
                                    Text(response.title)
                                        .font(.system(size: 16, weight: .semibold))
                                        .foregroundStyle(.white)
                                        .lineLimit(1)
                                    Text("\(response.playlist.count) tracks • Tap to open or match")
                                        .font(.system(size: 12, weight: .medium))
                                        .foregroundStyle(.white.opacity(0.55))
                                }

                                Spacer()
                            }
                            .padding(.vertical, 6)
                        }
                        .listRowBackground(
                            RoundedRectangle(cornerRadius: 14, style: .continuous)
                                .fill(cardSurface)
                                .padding(.vertical, 4)
                        )
                        .listRowSeparator(.hidden)
                    }
                    .onDelete { indexSet in
                        guard let index = indexSet.first else { return }
                        let list = responses[index]
                        CoreDataStack.shared.deleteSaved(playlistId: list.id.uuidString)
                        responses.remove(at: index)
                    }
                }
                .listStyle(.plain)
                .scrollContentBackground(.hidden)
            }
        }
        .navigationDestination(for: GenerativePlaylistModel.self) { list in
            ScrollView {
                PlaylistPreviewView(result: list, fromSavedSection: true, showPlaylist: $showList)
            }
            .background(Color(red: 0.075, green: 0.075, blue: 0.082).ignoresSafeArea())
        }
        .navigationDestination(isPresented: $showList) {
            if let model = viewModel.playlist {
                router.route(to: .playlist(list: model))
            }
        }
        .onAppear {
            responses = CoreDataStack.shared.fetchPlaylists().map { list in
                let arr =
                    list.items?.compactMap { item -> PlaylistItem? in
                        guard let item = item as? PlaylistItemEntity else { return nil }
                        return PlaylistItem(
                            artist: item.artist ?? "",
                            song: item.song ?? "",
                            album: item.album ?? "",
                            badge: "Saved"
                        )
                    } ?? []
                let playlistId = UUID(uuidString: list.playlistId ?? "") ?? UUID()
                return GenerativePlaylistModel(
                    title: list.title ?? "",
                    playlist: arr,
                    prompt: list.prompt ?? "",
                    id: playlistId
                )
            }
        }
    }
}

#Preview {
    SavedPromptsView()
        .environmentObject(ViewModel())
}
