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
                                 album: "Trash Metal")

    static let list = [blackened, blackened, blackened, blackened, blackened, blackened, blackened] + [blackened, blackened, blackened, blackened, blackened, blackened, blackened]
    static let playlistSongList = [
        PlaylistSong(
            item: blackened,
            musicSong: nil,
            spotifySong: nil,
            youtubeVideo: nil
        ),
                                   PlaylistSong(item: blackened, musicSong: nil, spotifySong: nil,  youtubeVideo: nil),
                                   PlaylistSong(item: blackened, musicSong: nil, spotifySong: nil,   youtubeVideo: nil),
                                   PlaylistSong(item: blackened, musicSong: nil, spotifySong: nil,  youtubeVideo: nil),
                                   PlaylistSong(item: blackened, musicSong: nil, spotifySong: nil,   youtubeVideo: nil),
                                   PlaylistSong(item: blackened, musicSong: nil, spotifySong: nil,  youtubeVideo: nil),
                                   PlaylistSong(item: blackened, musicSong: nil, spotifySong: nil,  youtubeVideo: nil),
                                   PlaylistSong(item: blackened, musicSong: nil, spotifySong: nil,   youtubeVideo: nil),
                                   PlaylistSong(item: blackened, musicSong: nil, spotifySong: nil,   youtubeVideo: nil),
                                   PlaylistSong(item: blackened, musicSong: nil, spotifySong: nil,  youtubeVideo: nil),
                                   PlaylistSong(item: blackened, musicSong: nil, spotifySong: nil,  youtubeVideo: nil)
]


    static let playlist = Playlist(title: "Nice One", provider: .apple, prompt: "Metallica songs", songs: playlistSongList)
    static let result: GenerativePlaylistModel = GenerativePlaylistModel(title: "Bince tone", playlist: [])
}
