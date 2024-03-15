//
//  NavigationRouter.swift
//  PlaiList
//
//  Created by Bekir AKIN on 22.02.2024.
//

import SwiftUI
import MusicKit

enum NavigationRoute {
    case home
    case player(list: Playlist, playing: PlaylistSong)
    case playlist(list: Playlist)
    case preview(results: GenerativePlaylistModel)
}

class NavigationRouter {

    @ViewBuilder func route(to route: NavigationRoute) -> some View {
        switch route {
        case .home:
            HomeView()
        case .player(let playlist, let item):
            PlayerView(playlist: playlist, selected: item)
                .navigationTitle("")
                .toolbar(Visibility.hidden, for: .navigationBar)
                .presentationDetents([.medium, .large, .fraction(0.8)])
        case .playlist(let playlist):
            PlaylistView(list: playlist)
                .navigationTitle(playlist.title)
        case .preview(let results):
            PlaylistPreviewView(result: results)
                .navigationTitle(results.title)
                .tint(.appPrimary)
        }
    }
}
