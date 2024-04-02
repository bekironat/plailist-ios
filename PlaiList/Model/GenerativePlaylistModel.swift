//
//  GenerativePlaylistModel.swift
//  PlaiList
//
//  Created by Bekir AKIN on 22.02.2024.
//

import Foundation

struct GenerativePlaylistModel: Codable, Hashable {
    static func == (lhs: GenerativePlaylistModel, rhs: GenerativePlaylistModel) -> Bool {
        lhs.playlist.first == rhs.playlist.first && lhs.title == rhs.title && lhs.playlist.first != nil
    }
    
    let playlist: [PlaylistItem]
    let title: String
    var prompt: String?
}

struct PlaylistItem: Codable, Hashable {

    static func == (lhs: PlaylistItem, rhs: PlaylistItem) -> Bool {
        lhs.id == lhs.id
    }
    let id: UUID = UUID()
    let artist: String
    let song: String
    //let genre: String?
    let year: Int?
    let rhythm: String?
    let vocals: String?
    let topics: [String]?
    let themes: [String]?
    let symbols: [String]?
}
