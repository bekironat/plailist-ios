//
//  Playlist.swift
//  PlaiList
//
//  Created by Bekir AKIN on 23.02.2024.
//

import MusicKit

enum PlaylistProvider {
    case youtube
    case apple
}
typealias AppleSong = Song

struct SpotifySong: Codable, Hashable {
    let id: String
    let name: String
    let uri: String
    let artist: String
    let album: String
    let images: [SpotifyArtwork]
    static func == (lhs: SpotifySong, rhs: SpotifySong) -> Bool {
        lhs.id == rhs.id
    }

    struct SpotifyArtwork: Codable, Hashable {
        let url: String
        let width: Int
        let height: Int

        static func == (lhs: SpotifyArtwork, rhs: SpotifyArtwork) -> Bool {
            lhs.url == rhs.url
        }
    }

}

struct Playlist: Hashable {
    static func == (lhs: Playlist, rhs: Playlist) -> Bool {
        lhs.title == rhs.title
    }

    let title: String
    let provider: PlaylistProvider
    let prompt: String
    var songs: [PlaylistSong] = []

}

struct YouTubeVideo: Codable, Hashable {
    let id: String
    let title: String
    let channelTitle: String
    let thumbnail: String

    static func == (lhs: YouTubeVideo, rhs: YouTubeVideo) -> Bool {
        lhs.id == rhs.id
    }

    var uri: String {
        "https://www.youtube.com/watch?v=\(id)"
    }
}

struct PlaylistSong: Hashable, Identifiable {
    static func == (lhs: PlaylistSong, rhs: PlaylistSong) -> Bool {
        lhs.id == rhs.id
    }
    var id: String {
        item.id
    }
    let item: PlaylistItem
    let musicSong: AppleSong?
    let spotifySong: SpotifySong?
    let youtubeVideo: YouTubeVideo?
}
