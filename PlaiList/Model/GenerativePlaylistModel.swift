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
    var id: UUID = UUID()
    static func == (lhs: GenerativePlaylistModel, rhs: GenerativePlaylistModel) -> Bool {
        lhs.playlist.first == rhs.playlist.first && lhs.title == rhs.title && lhs.playlist.first != nil
    }

    enum CodingKeys: String, CodingKey {
        case title, playlist
    }
}

struct PlaylistItem: Codable, Hashable, Identifiable {

    static func == (lhs: PlaylistItem, rhs: PlaylistItem) -> Bool {
        lhs.id == lhs.id
    }
    
    var id: String {
        "\(artist) - \(song) - \(album ?? "")"
    }
    
    //let id: UUID = UUID()
    let artist: String
    let song: String
    let album: String?
}
