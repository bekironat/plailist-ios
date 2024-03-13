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

    static let result: GenerativePlaylistModel = GenerativePlaylistModel(playlist: [blackened],
                                                                         title: "90's trash")
    static let playlist = Playlist(title: "Nice One", provider: .apple, songs: [PlaylistSong(item: blackened, musicSong: nil, spotifySong: nil)])
}
