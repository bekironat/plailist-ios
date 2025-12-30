//
//  YouTubeManager.swift
//  PlaiList
//
//  Created by Bekir AKIN on 30.12.2025.
//

import Foundation

class YouTubeManager {
    static let shared = YouTubeManager()

    // Using a placeholder - User must replace this with their actual key
    private let apiKey = "YOUR_YOUTUBE_API_KEY"
    private let baseURL = "https://www.googleapis.com/youtube/v3/search"

    struct SearchResponse: Codable {
        let items: [SearchItem]
    }

    struct SearchItem: Codable {
        let id: VideoID
        let snippet: Snippet
    }

    struct VideoID: Codable {
        let videoId: String?
    }

    struct Snippet: Codable {
        let title: String
        let channelTitle: String
        let thumbnails: Thumbnails
    }

    struct Thumbnails: Codable {
        let high: ThumbnailInfo?
        let medium: ThumbnailInfo?
        let default_thumb: ThumbnailInfo?

        enum CodingKeys: String, CodingKey {
            case high
            case medium
            case default_thumb = "default"
        }
    }

    struct ThumbnailInfo: Codable {
        let url: String
    }

    func search(query: String) async throws -> YouTubeVideo? {
        guard var components = URLComponents(string: baseURL) else { return nil }

        components.queryItems = [
            URLQueryItem(name: "part", value: "snippet"),
            URLQueryItem(name: "maxResults", value: "1"),
            URLQueryItem(name: "q", value: query),
            URLQueryItem(name: "type", value: "video"),
            URLQueryItem(name: "key", value: apiKey),
        ]

        guard let url = components.url else { return nil }

        let (data, _) = try await URLSession.shared.data(from: url)
        let response = try JSONDecoder().decode(SearchResponse.self, from: data)

        guard let item = response.items.first,
            let videoId = item.id.videoId
        else { return nil }

        // Prefer high quality, fallback to medium then default
        let thumbUrl =
            item.snippet.thumbnails.high?.url ?? item.snippet.thumbnails.medium?.url ?? item.snippet
            .thumbnails.default_thumb?.url ?? ""

        return YouTubeVideo(
            id: videoId,
            title: item.snippet.title,
            channelTitle: item.snippet.channelTitle,
            thumbnail: thumbUrl
        )
    }
}
