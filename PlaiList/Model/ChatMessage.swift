//
//  ChatItem.swift
//  PlaiList
//
//  Created by Bekir AKIN on 19.04.2024.
//

import Foundation

enum MessageOrigin {
    case system
    case user
}

enum MessageType {
    case error
    case result
    case text
}

struct ChatMessage: Equatable {
    var id: String = UUID().uuidString
    let origin: MessageOrigin
    let type: MessageType
    var text: String = ""
    var result: GenerativePlaylistModel?

}
