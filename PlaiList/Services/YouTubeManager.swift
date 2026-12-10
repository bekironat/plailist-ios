//
//  YouTubeManager.swift
//  PlaiList
//
//  Created by Bekir AKIN on 30.12.2025.
//

import Foundation

enum YouTubeServiceError: LocalizedError {
    case missingAPIKey
    case invalidResponse
    case apiError(code: Int, message: String)

    var errorDescription: String? {
        switch self {
        case .missingAPIKey:
            return "YouTube API key is not configured. Copy PlaiList/Secrets.xcconfig.example to PlaiList/Secrets.xcconfig and set YOUTUBE_API_KEY."
        case .invalidResponse:
            return "YouTube returned an invalid response."
        case .apiError(let code, let message):
            return "YouTube API error \(code): \(message)"
        }
    }
}

class YouTubeManager {
    static let shared = YouTubeManager()

    private let baseURL = "https://www.googleapis.com/youtube/v3/search"
    private let videosURL = "https://www.googleapis.com/youtube/v3/videos"

    private var apiKey: String? {
        guard let rawKey = Bundle.main.object(forInfoDictionaryKey: "YOUTUBE_API_KEY") as? String else {
            return nil
        }
        let trimmed = rawKey.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty,
              !trimmed.hasPrefix("$("),
              trimmed != "YOUR_YOUTUBE_API_KEY_HERE" else {
            return nil
        }
        return trimmed
    }

    struct VideosResponse: Codable {
        let items: [VideoChartItem]
    }

    struct VideoChartItem: Codable {
        let id: String
        let snippet: Snippet
    }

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
        guard let apiKey else { throw YouTubeServiceError.missingAPIKey }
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

    func fetchTrendingMusic(genre: String? = nil, maxResults: Int = 10) async -> [PlaylistItem] {
        guard let apiKey else { return [] }
        guard var components = URLComponents(string: videosURL) else { return [] }
        components.queryItems = [
            URLQueryItem(name: "part", value: "snippet"),
            URLQueryItem(name: "chart", value: "mostPopular"),
            URLQueryItem(name: "videoCategoryId", value: "10"),
            URLQueryItem(name: "maxResults", value: "\(maxResults)"),
            URLQueryItem(name: "key", value: apiKey)
        ]
        guard let url = components.url else { return [] }
        var request = URLRequest(url: url)
        if let bundleID = Bundle.main.bundleIdentifier {
            request.setValue(bundleID, forHTTPHeaderField: "X-Ios-Bundle-Identifier")
        }

        do {
            let (data, response) = try await URLSession.shared.data(for: request)
            guard let httpResponse = response as? HTTPURLResponse,
                  (200...299).contains(httpResponse.statusCode) else {
                return []
            }
            let decoded = try JSONDecoder().decode(VideosResponse.self, from: data)
            return decoded.items.map { item in
                let parsed = Self.parseArtistAndSong(
                    rawTitle: item.snippet.title,
                    fallbackChannel: item.snippet.channelTitle
                )
                return PlaylistItem(
                    artist: parsed.artist,
                    song: parsed.song,
                    album: "YouTube Trending",
                    badge: "Trending"
                )
            }
        } catch {
            return []
        }
    }

    static func parseArtistAndSong(rawTitle: String, fallbackChannel: String) -> (artist: String, song: String) {
        let cleanedTitle = rawTitle
            .replacingOccurrences(of: #"\s*\((Official|Music|Lyric|Audio|Visualizer|HD|4K)[^)]*\)"#, with: "", options: [.regularExpression, .caseInsensitive])
            .replacingOccurrences(of: #"\s*\[(Official|Music|Lyric|Audio|Visualizer|HD|4K)[^\]]*\]"#, with: "", options: [.regularExpression, .caseInsensitive])
            .trimmingCharacters(in: .whitespacesAndNewlines)

        let parts = cleanedTitle.components(separatedBy: " - ")
        if parts.count >= 2 {
            let artist = parts[0].trimmingCharacters(in: .whitespacesAndNewlines)
            let song = parts.dropFirst().joined(separator: " - ").trimmingCharacters(in: .whitespacesAndNewlines)
            return (artist: artist.isEmpty ? fallbackChannel : artist, song: song.isEmpty ? cleanedTitle : song)
        }
        let cleanChannel = fallbackChannel
            .replacingOccurrences(of: " - Topic", with: "")
            .replacingOccurrences(of: "VEVO", with: "")
            .trimmingCharacters(in: .whitespacesAndNewlines)
        return (artist: cleanChannel.isEmpty ? fallbackChannel : cleanChannel, song: cleanedTitle)
    }

    private func logRequest(url: URL, query: String) {
        print("YouTube Search Request Query: \(query)")
        if var sanitized = URLComponents(url: url, resolvingAgainstBaseURL: false) {
            sanitized.queryItems = sanitized.queryItems?.map { item in
                item.name == "key" ? URLQueryItem(name: "key", value: "<REDACTED>") : item
            }
            print("YouTube Search Request URL: \(sanitized.string ?? "<invalid>")")
        }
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
