//
//  Playlist.swift
//  PlaiList
//
//  Created by Bekir AKIN on 23.02.2024.
//

import MusicKit

struct Playlist: Hashable {
    static func == (lhs: Playlist, rhs: Playlist) -> Bool {
        lhs.title == rhs.title
    }

    let title: String
    var songs: [PlaylistSong] = []

}

struct PlaylistSong: Hashable, Identifiable {
    static func == (lhs: PlaylistSong, rhs: PlaylistSong) -> Bool {
        lhs.item == rhs.item
    }

    var id: String {
        item.artist+item.song
    }
    let item: PlaylistItem
    let song: Song?
}
