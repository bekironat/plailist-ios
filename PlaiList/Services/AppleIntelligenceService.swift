//
//  AppleIntelligenceService.swift
//  PlaiList
//
//  Created for PlaiList v2 On-Device Apple Intelligence (FoundationModels) Agent.
//

import Foundation
import FoundationModels

enum GenerativeAIServiceError: LocalizedError {
    case notValidData(response: String)
    case responseEmpty
    case backendConfiguration(message: String)

    var errorDescription: String? {
        switch self {
        case .notValidData(let response):
            return "Invalid playlist data received: \(response)"
        case .responseEmpty:
            return "No songs could be generated for the selected studio settings."
        case .backendConfiguration(let message):
            return message
        }
    }
}

protocol GenerativeAIService {
    func generatePlaylist(for criteria: PlaylistCriteria) async throws -> GenerativePlaylistModel
    func generateContent(text: String) async throws -> GenerativePlaylistModel
}

@Generable(description: "A single curated song recommendation in a playlist.")
struct GeneratedTrackEntry: Sendable {
    @Guide(description: "Exact song title available on Apple Music and YouTube")
    var song: String

    @Guide(description: "Primary artist or band name")
    var artist: String

    @Guide(description: "Album title the song belongs to")
    var album: String

    @Guide(description: "Curation badge: Trending, Top Chart, New Release, Deep Cut, or AI Pick")
    var badge: String
}

@Generable(description: "A complete curated 15-song playlist tailored to user mood, genre, tempo, rhythm, lyrics theme, and variance.")
struct GeneratedPlaylistSchema: Sendable {
    @Guide(description: "Creative 2 to 4 word Apple Music editorial playlist title")
    var title: String

    @Guide(description: "List of 15 unique songs without duplicates")
    var playlist: [GeneratedTrackEntry]
}

/// Apple Intelligence Tool that fetches live top charts and trending music from Apple Music RSS, MusicKit Charts, and YouTube.
struct FetchTrendingChartsTool: Tool {
    let name = "fetchTrendingCharts"
    let description = "Fetches current top chart songs and trending tracks from Apple Music and YouTube for a given music genre."

    @Generable
    struct Arguments: Sendable {
        @Guide(description: "Music genre such as Pop, Rock, Electronic, Indie, Hip-Hop, R&B, Metal, Jazz")
        var genre: String
    }

    func call(arguments: Arguments) async throws -> String {
        async let rssSongs = MusicTrendsService.shared.fetchAppleMusicRSSTopSongs(limit: 10)
        async let mkSongs = MusicTrendsService.shared.fetchMusicKitCatalogCharts(limit: 8)
        async let ytSongs = YouTubeManager.shared.fetchTrendingMusic(genre: arguments.genre, maxResults: 8)

        let (rss, mk, yt) = await (rssSongs, mkSongs, ytSongs)
        let merged = (mk + rss + yt).prefix(15)
        if merged.isEmpty {
            return "No live chart tracks returned; use genre knowledge."
        }
        return merged.map { "\($0.artist) - \($0.song) (\($0.badge ?? "Trending"))" }.joined(separator: "\n")
    }
}

/// Apple Intelligence Tool that searches iTunes & Apple Music for new releases and genre/subgenre songs.
struct FetchNewReleasesTool: Tool {
    let name = "fetchNewReleasesByGenre"
    let description = "Fetches newly released and popular tracks matching a specific music genre, subgenre, and mood from the internet."

    @Generable
    struct Arguments: Sendable {
        @Guide(description: "Search query combining subgenre, genre, and mood, e.g. 'Synthwave Electronic Euphoric'")
        var query: String
    }

    func call(arguments: Arguments) async throws -> String {
        let tracks = await MusicTrendsService.shared.fetchiTunesGenreTracks(query: arguments.query, limit: 15)
        if tracks.isEmpty {
            return "No recent tracks found for \(arguments.query)."
        }
        return tracks.map { "\($0.artist) - \($0.song) [Album: \($0.album ?? "Single")] (\($0.badge ?? "New Release"))" }.joined(separator: "\n")
    }
}

final class AppleIntelligenceService: GenerativeAIService, @unchecked Sendable {

    private static let systemInstructions = """
    You are PLAIList Studio, an expert Apple Music & YouTube DJ curator powered by on-device Apple Intelligence.
    Your job is to curate a cohesive 15-song playlist that strictly honors the user's selected Mood, Genre, Subgenre, Tempo (BPM), Rhythm style, Lyrics theme, and Discovery Variance level.
    Use the fetchTrendingCharts and fetchNewReleasesByGenre tools when helpful to incorporate fresh releases, top charts, and trending songs alongside iconic or underground tracks.
    Never include duplicate songs by the same artist and title.
    """

    var isOnDeviceModelAvailable: Bool {
        SystemLanguageModel.default.isAvailable
    }

    var availabilityStatusLabel: String {
        switch SystemLanguageModel.default.availability {
        case .available:
            return "Apple Intelligence Ready"
        case .unavailable(.appleIntelligenceNotEnabled):
            return "Live Trends + Neural Studio"
        case .unavailable(.modelNotReady):
            return "Preparing Neural Engine"
        case .unavailable(.deviceNotEligible):
            return "Live Trends Studio"
        @unknown default:
            return "Studio Ready"
        }
    }

    init() {}

    func generatePlaylist(for criteria: PlaylistCriteria) async throws -> GenerativePlaylistModel {
        let liveTrends = await MusicTrendsService.shared.fetchCombinedTrends(for: criteria, limit: 18)
        let seedStrings = liveTrends.map { "\($0.artist) - \($0.song) [\($0.badge ?? "Trending")]" }
        let synthesizedPrompt = PlaylistPromptBuilder.buildPrompt(from: criteria, trendingSeeds: seedStrings)
        let badges = PlaylistPromptBuilder.buildBadges(from: criteria)

        if SystemLanguageModel.default.isAvailable {
            do {
                let session = LanguageModelSession(
                    model: .default,
                    tools: [FetchTrendingChartsTool(), FetchNewReleasesTool()],
                    instructions: Self.systemInstructions
                )
                let temp = min(1.0, max(0.3, 0.55 + criteria.variance * 0.4))
                let options = GenerationOptions(temperature: temp)
                let response = try await session.respond(
                    to: synthesizedPrompt,
                    generating: GeneratedPlaylistSchema.self,
                    options: options
                )

                var items = response.content.playlist.map { entry in
                    PlaylistItem(
                        artist: entry.artist,
                        song: entry.song,
                        album: entry.album,
                        badge: entry.badge.isEmpty ? "AI Pick" : entry.badge
                    )
                }
                items = deduplicateAndFill(primary: items, fallback: liveTrends, targetCount: 15)

                guard !items.isEmpty else {
                    throw GenerativeAIServiceError.responseEmpty
                }

                let title = response.content.title.trimmingCharacters(in: .whitespacesAndNewlines)
                return GenerativePlaylistModel(
                    title: title.isEmpty ? Self.buildEditorialTitle(for: criteria) : title,
                    playlist: items,
                    prompt: PlaylistPromptBuilder.buildSummaryLine(from: criteria),
                    badges: badges
                )
            } catch {
                print("FoundationModels session fallback triggered: \(error.localizedDescription)")
            }
        }

        // Deterministic live-trends + curated studio synthesis when running in Simulator or without Apple Intelligence enabled
        let fallbackItems = deduplicateAndFill(primary: liveTrends, fallback: [], targetCount: 15)
        guard !fallbackItems.isEmpty else {
            throw GenerativeAIServiceError.responseEmpty
        }

        return GenerativePlaylistModel(
            title: Self.buildEditorialTitle(for: criteria),
            playlist: fallbackItems,
            prompt: PlaylistPromptBuilder.buildSummaryLine(from: criteria),
            badges: badges
        )
    }

    func generateContent(text: String) async throws -> GenerativePlaylistModel {
        var criteria = PlaylistCriteria()
        let lower = text.lowercased()
        for genre in PlaylistGenre.allCases where lower.contains(genre.rawValue.lowercased()) {
            criteria.genres = [genre]
            criteria.subgenres = Set(genre.subgenres.prefix(2))
        }
        for mood in PlaylistMood.allCases where lower.contains(mood.rawValue.lowercased()) {
            criteria.moods = [mood]
        }
        return try await generatePlaylist(for: criteria)
    }

    private func deduplicateAndFill(primary: [PlaylistItem], fallback: [PlaylistItem], targetCount: Int) -> [PlaylistItem] {
        var seen = Set<String>()
        var result: [PlaylistItem] = []

        for item in (primary + fallback) {
            guard !item.artist.isEmpty, !item.song.isEmpty else { continue }
            if !seen.contains(item.id) {
                seen.insert(item.id)
                result.append(item)
                if result.count >= targetCount {
                    break
                }
            }
        }
        return result
    }

    static func buildEditorialTitle(for criteria: PlaylistCriteria) -> String {
        let primaryMood = PlaylistMood.allCases.first { criteria.moods.contains($0) }?.rawValue ?? "Midnight"
        if let firstSubgenre = criteria.subgenres.sorted().first {
            return "\(primaryMood) \(firstSubgenre)"
        }
        let primaryGenre = PlaylistGenre.allCases.first { criteria.genres.contains($0) }?.rawValue ?? "Pulse"
        return "\(primaryMood) \(primaryGenre) Sessions"
    }
}
