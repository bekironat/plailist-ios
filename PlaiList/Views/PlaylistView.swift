//
//  PlaylistView.swift
//  PlaiList
//
//  Created by Bekir AKIN on 26.02.2024.
//

import SwiftUI
import MusicKit
import NukeUI

struct PlaylistView: View {
    let list: Playlist
    @Environment(\.router) var router
    @State var listenItem: PlaylistSong?

    var body: some View {
        List {
            ForEach(list.songs, id: \.item) { song in
                ZStack {
                    Button {
                        listenItem = song
                    } label: {
                        SongView(listing: song)
                    }
                }
            }
            HStack {
                Spacer()
                Button {
                    startPlaying()
                } label: {
                    (Text("Start Listening in ") + Text(Image(systemName: "applelogo")) + Text(" Music"))
                        .foregroundStyle(.white)
                        .padding()
                }
                .background {
                    RoundedRectangle(cornerRadius: 20)
                        .fill(Color.appSecondary)
                }
                Spacer()
            }
        }
        .background(Color.background)
        .scrollContentBackground(.hidden)
        .scrollIndicators(.hidden)
        .ignoresSafeArea()
        .padding()

        .sheet(item: $listenItem, content: { firstSong in
            router.route(to: .player(list: list, playing: firstSong))
        })
    }

    private func startPlaying() {
        listenItem = list.songs.first
    }

}

#Preview {
    PlaylistView(list: PreviewData.playlist)
}

struct SongView: View {
    let listing: PlaylistSong
    var body: some View {
        HStack {
            LazyImage(url: listing.song?.artwork?.url(width: 64, height: 64))
                .background(Color.gray)
                .scaledToFit()
                .clipped()
                .frame(width: 64, height: 64)

            VStack(alignment: .leading, spacing: 4) {
                Text(listing.item.song)
                    .font(.callout)
                    .fontWeight(.medium)
                Text(listing.item.artist)
                    .font(.caption)
            }
            Spacer()
            Image(systemName: listing.song == nil ? "xmark" : "play.circle")
                .tint(listing.song == nil ? Color.red : Color.appSecondary)

        }
    }
}
