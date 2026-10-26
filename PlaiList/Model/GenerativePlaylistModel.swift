//
//  GenerativePlaylistModel.swift
//  PlaiList
//
//  Created by Bekir AKIN on 22.02.2024.
//

import Foundation

struct GenerativePlaylistModel: Codable, Hashable, Identifiable {
    let title: String
    let playlist: [PlaylistItem]
    var prompt: String? = nil
    var badges: [String] = []
    var id: UUID = UUID()

    static func == (lhs: GenerativePlaylistModel, rhs: GenerativePlaylistModel) -> Bool {
        lhs.id == rhs.id || (lhs.playlist.first == rhs.playlist.first && lhs.title == rhs.title && lhs.playlist.first != nil)
    }

    enum CodingKeys: String, CodingKey {
        case title, playlist
    }
}

struct PlaylistItem: Codable, Hashable, Identifiable {

    static func == (lhs: PlaylistItem, rhs: PlaylistItem) -> Bool {
        lhs.id == rhs.id
    }

    var id: String {
        "\(artist.lowercased().trimmingCharacters(in: .whitespacesAndNewlines)) - \(song.lowercased().trimmingCharacters(in: .whitespacesAndNewlines))"
    }

    let artist: String
    let song: String
    let album: String?
    var badge: String? = nil

    init(artist: String, song: String, album: String?, badge: String? = nil) {
        self.artist = artist
        self.song = song
        self.album = album
        self.badge = badge
    }
}
