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

    var foundSongs: [PlaylistSong] {
        list.songs.filter { $0.song != nil }
    }

    var body: some View {
        List {
            Text("Songs in Apple Music")
                .font(.title3)
                .foregroundStyle(.text)
                .listRowBackground(Color.rowBackground)
                ForEach(foundSongs, id: \.item) { song in
                        Button {
                            listenItem = song
                        } label: {
                            SongView(listing: song)
                        }
                }
                .listRowBackground(Color.rowBackground)
                .listRowSeparatorTint(.listItem)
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
            .listRowBackground(Color.rowBackground)
        }
        .scrollContentBackground(.hidden)
        .scrollIndicators(.hidden)
        .ignoresSafeArea()
        .padding()
        .background(Color.background)
        .sheet(item: $listenItem, content: { firstSong in
            router.route(to: .player(list: Playlist(title: list.title, songs: foundSongs), playing: firstSong))
        })
    }

    private func startPlaying() {
        listenItem = foundSongs.first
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
                .background(Color.imagePlaceholder)
                .scaledToFit()
                .clipped()
                .frame(width: 64, height: 64)

            VStack(alignment: .leading, spacing: 4) {
                Text(listing.song?.title ?? "")
                    .font(.callout)
                    .fontWeight(.medium)
                    .foregroundStyle(.listItem)
                Text(listing.song?.artistName ?? "")
                    .font(.caption)
                    .foregroundStyle(.listItem)
            }
            Spacer()
            Image(systemName: listing.song == nil ? "xmark" : "play.circle")
                .tint(listing.song == nil ? Color.red : Color.appSecondary)

        }
    }
}
