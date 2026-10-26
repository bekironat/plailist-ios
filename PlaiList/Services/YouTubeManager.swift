//
//  YouTubeManager.swift
//  PlaiList
//
//  Created by Bekir AKIN on 30.12.2025.
//

import Foundation

enum YouTubeServiceError: LocalizedError {
    case invalidResponse
    case apiError(code: Int, message: String)

    var errorDescription: String? {
        switch self {
        case .invalidResponse:
            return "YouTube returned an invalid response."
        case .apiError(let code, let message):
            return "YouTube API error \(code): \(message)"
        }
    }
}

class YouTubeManager {
    static let shared = YouTubeManager()

    // Using a placeholder - User must replace this with their actual key
    private let apiKey = "AIzaSyD8PTj6-N8jSCAhf7oJVbKReZFq69lBCHQ"
    private let baseURL = "https://www.googleapis.com/youtube/v3/search"

    struct SearchResponse: Codable {
        let items: [SearchItem]
    }

    struct ErrorResponse: Codable {
        let error: APIError
    }

    struct APIError: Codable {
        let code: Int
        let message: String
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
        logRequest(url: url, query: query)

        var request = URLRequest(url: url)
        if let bundleID = Bundle.main.bundleIdentifier {
            request.setValue(bundleID, forHTTPHeaderField: "X-Ios-Bundle-Identifier")
        }

        let (data, urlResponse) = try await URLSession.shared.data(for: request)
        let decoder = JSONDecoder()
        let responseBody = String(data: data, encoding: .utf8) ?? "<non-utf8 response>"

        if let errorResponse = try? decoder.decode(ErrorResponse.self, from: data) {
            logResponse(
                statusCode: (urlResponse as? HTTPURLResponse)?.statusCode,
                body: responseBody,
                itemCount: nil
            )
            throw YouTubeServiceError.apiError(
                code: errorResponse.error.code,
                message: errorResponse.error.message
            )
        }

        guard let httpResponse = urlResponse as? HTTPURLResponse else {
            throw YouTubeServiceError.invalidResponse
        }

        guard (200...299).contains(httpResponse.statusCode) else {
            logResponse(statusCode: httpResponse.statusCode, body: responseBody, itemCount: nil)
            throw YouTubeServiceError.apiError(
                code: httpResponse.statusCode,
                message: HTTPURLResponse.localizedString(forStatusCode: httpResponse.statusCode)
            )
        }

        let response = try decoder.decode(SearchResponse.self, from: data)
        logResponse(statusCode: httpResponse.statusCode, body: responseBody, itemCount: response.items.count)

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

    private func logRequest(url: URL, query: String) {
        print("YouTube Search Request Query: \(query)")
        print("YouTube Search Request URL: \(url.absoluteString)")
    }

    private func logResponse(statusCode: Int?, body: String, itemCount: Int?) {
        if let statusCode {
            print("YouTube Search Response Status: \(statusCode)")
        } else {
            print("YouTube Search Response Status: unavailable")
        }

        if let itemCount {
            print("YouTube Search Response Item Count: \(itemCount)")
        }

        print("YouTube Search Response Body: \(body)")
    }
}
