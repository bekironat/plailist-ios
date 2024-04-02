//
//  PreviewData.swift
//  PlaiList
//
//  Created by Bekir AKIN on 23.02.2024.
//

import Foundation

struct PreviewData {
    static let blackened = PlaylistItem(artist: "Metallica",
                                 song: "Blackened",
                                 //genre: "Trash Metal",
                                 //genre: "Trash Metal",
                                 year: 1988,
                                 rhythm: "fast",
                                 vocals: "clean",
                                 topics: [],
                                 themes: [],
                                 symbols: [])

    static let list = [blackened, blackened, blackened, blackened, blackened, blackened, blackened] + [blackened, blackened, blackened, blackened, blackened, blackened, blackened]
    static let playlistSongList = [PlaylistSong(item: blackened, musicSong: nil, spotifySong: nil),
                                   PlaylistSong(item: blackened, musicSong: nil, spotifySong: nil),
                                   PlaylistSong(item: blackened, musicSong: nil, spotifySong: nil),
                                   PlaylistSong(item: blackened, musicSong: nil, spotifySong: nil),
                                   PlaylistSong(item: blackened, musicSong: nil, spotifySong: nil),
                                   PlaylistSong(item: blackened, musicSong: nil, spotifySong: nil),
                                   PlaylistSong(item: blackened, musicSong: nil, spotifySong: nil),
                                   PlaylistSong(item: blackened, musicSong: nil, spotifySong: nil),
                                   PlaylistSong(item: blackened, musicSong: nil, spotifySong: nil),
                                   PlaylistSong(item: blackened, musicSong: nil, spotifySong: nil),
                                   PlaylistSong(item: blackened, musicSong: nil, spotifySong: nil)]

    static let result: GenerativePlaylistModel = GenerativePlaylistModel(playlist: list,
                                                                         title: "90's trash", prompt: "play some 90 metal")
    static let playlist = Playlist(title: "Nice One", provider: .apple, prompt: "Metallica songs", songs: playlistSongList)
}
