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
    @State var alertMessage: AlertMessage?


    var foundSongs: [PlaylistSong] {
        if  list.provider == .apple {
            //return list.songs.filter { $0.musicSong != nil }
            return list.songs
        } else {
            return list.songs.filter { $0.spotifySong != nil }
        }
    }

    var body: some View {
        ZStack {
            Color.background.ignoresSafeArea()
            VStack {
                ScrollView {
                    VStack(alignment: .leading) {
                        Spacer(minLength: 16)
                        ForEach(foundSongs, id: \.item.id) { song in
                            Button {
                                listenItem = song
                            } label: {
                                SongView(listing: song, provider: list.provider)
                            }
                        }
                        .padding(.bottom, 8)
                        .padding(.horizontal, 32)
                    }
                }
                HStack {
                    Spacer()
                    Button {
                        startPlaying()
                    } label: {
                        let text = if list.provider == .apple {
                            (Text("Start Listening in ") +  Text(Image(systemName: "applelogo")) + Text(" Music"))
                        } else {
                            Text("Start Listening in ") + Text(" Spotify").font(.system(size: 20,weight: .bold))
                        }
                        text
                            .foregroundStyle(.white)
                            .padding()
                    }
                    .background {
                        RoundedRectangle(cornerRadius: 20)
                            .fill(list.provider == .apple ? Color.black : Color.spotify)
                    }
                    Spacer()
                }
                .padding(0)

            }
        }
        .navigationTitle("Songs in \(list.provider == .apple ? "Apple Music" : "Spotify")")
        .navigationBarTitleDisplayMode(.inline)
        .sheet(item: $listenItem, content: { firstSong in
            router.route(to: .player(list: Playlist(title: list.title, provider: list.provider, songs: foundSongs), playing: firstSong))
        })
        .alert(item: $alertMessage) { item in
            Alert(title: Text(item.name), message: Text(item.message), dismissButton: .cancel(Text("OK")))
        }
    }

    private func startPlaying() {
        listenItem = foundSongs.first
    }

}

#Preview {
    NavigationStack {
        PlaylistView(list: PreviewData.playlist)
    }
}

struct SongView: View {
    let listing: PlaylistSong
    let provider: PlaylistProvider

    var imageUrl: URL? {
        if provider == .apple {
           return listing.musicSong?.artwork?.url(width: 64, height: 64)
        } else {
            return URL(string: listing.spotifySong?.images.first(where: { $0.width == 64 && $0.height == 64})?.url ?? "")
        }
    }

    var title: String {
        if provider == .apple {
           return listing.musicSong?.title ?? ""
        } else {
            return listing.spotifySong?.name ?? ""
        }
    }

    var artist: String {
        if provider == .apple {
           return listing.musicSong?.artistName ?? ""
        } else {
            return listing.spotifySong?.artist ?? ""
        }
    }


    var body: some View {
        HStack {
            LazyImage(url: imageUrl)
                .background(Color.imagePlaceholder)
                .scaledToFit()
                .clipped()
                .frame(width: 64, height: 64)
                .clipShape(RoundedRectangle(cornerRadius: 8))

            VStack(alignment: .leading, spacing: 4) {
                Text(title)
                    .font(.callout)
                    .fontWeight(.medium)
                    .foregroundStyle(.text)
                Text(artist)
                    .font(.caption)
                    .foregroundStyle(.gray)
            }
            Spacer()
        }
    }
}
