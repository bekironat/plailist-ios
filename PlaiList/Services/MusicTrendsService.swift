//
//  MusicTrendsService.swift
//  PlaiList
//
//  Created for PlaiList v2 Live Internet Music Trends & Charts.
//

import Foundation
import MusicKit

actor MusicTrendsService {
    static let shared = MusicTrendsService()

    private struct AppleRSSRoot: Codable {
        let feed: AppleRSSFeed
    }

    private struct AppleRSSFeed: Codable {
        let results: [AppleRSSSong]
    }

    private struct AppleRSSSong: Codable {
        let artistName: String
        let name: String
    }

    private struct iTunesSearchResponse: Codable {
        let results: [iTunesTrack]
    }

    private struct iTunesTrack: Codable {
        let artistName: String?
        let trackName: String?
        let collectionName: String?
        let primaryGenreName: String?
        let releaseDate: String?
    }

    /// Fetches Apple Music public RSS Top Songs chart (no MusicKit auth required).
    func fetchAppleMusicRSSTopSongs(countryCode: String = "us", limit: Int = 20) async -> [PlaylistItem] {
        let safeLimit = max(5, min(limit, 50))
        guard let url = URL(string: "https://rss.applemarketingtools.com/api/v2/\(countryCode)/music/most-played/\(safeLimit)/songs.json") else {
            return []
        }

        do {
            let (data, response) = try await URLSession.shared.data(from: url)
            guard let http = response as? HTTPURLResponse, (200...299).contains(http.statusCode) else {
                return []
            }
            let decoded = try JSONDecoder().decode(AppleRSSRoot.self, from: data)
            return decoded.feed.results.map { item in
                PlaylistItem(
                    artist: item.artistName,
                    song: item.name,
                    album: "Apple Music Top Chart",
                    badge: "Top Chart"
                )
            }
        } catch {
            return []
        }
    }

    /// Queries iTunes Search API for genre, subgenre, or mood tracks and new releases.
    func fetchiTunesGenreTracks(query: String, limit: Int = 20) async -> [PlaylistItem] {
        guard var components = URLComponents(string: "https://itunes.apple.com/search") else {
            return []
        }
        components.queryItems = [
            URLQueryItem(name: "term", value: query),
            URLQueryItem(name: "media", value: "music"),
            URLQueryItem(name: "entity", value: "song"),
            URLQueryItem(name: "limit", value: "\(max(5, min(limit, 50)))")
        ]
        guard let url = components.url else { return [] }

        do {
            let (data, response) = try await URLSession.shared.data(from: url)
            guard let http = response as? HTTPURLResponse, (200...299).contains(http.statusCode) else {
                return []
            }
            let decoded = try JSONDecoder().decode(iTunesSearchResponse.self, from: data)
            return decoded.results.compactMap { track in
                guard let artist = track.artistName, !artist.isEmpty,
                      let song = track.trackName, !song.isEmpty else {
                    return nil
                }
                let isRecent = (track.releaseDate ?? "").hasPrefix("2025") || (track.releaseDate ?? "").hasPrefix("2026")
                return PlaylistItem(
                    artist: artist,
                    song: song,
                    album: track.collectionName,
                    badge: isRecent ? "New Release" : "Trending"
                )
            }
        } catch {
            return []
        }
    }

    /// Fetches official MusicKit Catalog Charts when Apple Music authorization is granted.
    func fetchMusicKitCatalogCharts(limit: Int = 15) async -> [PlaylistItem] {
        guard MusicAuthorization.currentStatus == .authorized else {
            return []
        }
        do {
            var request = MusicCatalogChartsRequest(
                genre: nil,
                kinds: [.mostPlayed],
                types: [Song.self]
            )
            request.limit = max(5, min(limit, 25))
            let response = try await request.response()
            guard let songsChart = response.songCharts.first else { return [] }
            return songsChart.items.map { song in
                PlaylistItem(
                    artist: song.artistName,
                    song: song.title,
                    album: song.albumTitle,
                    badge: "Top Chart"
                )
            }
        } catch {
            return []
        }
    }

    /// Combines Apple Music RSS, iTunes genre/subgenre search, MusicKit Catalog Charts, and YouTube Trending Music.
    func fetchCombinedTrends(for criteria: PlaylistCriteria, limit: Int = 20) async -> [PlaylistItem] {
        let primaryGenre = PlaylistGenre.allCases.first { criteria.genres.contains($0) } ?? .pop
        let subgenreTerm = criteria.subgenres.sorted().first ?? primaryGenre.rawValue
        let moodTerm = PlaylistMood.allCases.first { criteria.moods.contains($0) }?.rawValue ?? ""
        let searchQuery = "\(subgenreTerm) \(primaryGenre.rawValue) \(moodTerm)".trimmingCharacters(in: .whitespaces)

        async let itunesSubgenre = fetchiTunesGenreTracks(query: searchQuery, limit: 15)
        async let itunesGenre = fetchiTunesGenreTracks(query: primaryGenre.rawValue, limit: 12)
        async let rssTop = fetchAppleMusicRSSTopSongs(limit: 12)
        async let musicKitTop = fetchMusicKitCatalogCharts(limit: 10)
        async let youtubeTrending = YouTubeManager.shared.fetchTrendingMusic(genre: primaryGenre.rawValue, maxResults: 8)

        let (subTracks, genreTracks, rssTracks, mkTracks, ytTracks) = await (
            itunesSubgenre,
            itunesGenre,
            rssTop,
            musicKitTop,
            youtubeTrending
        )

        var combined: [PlaylistItem] = []
        switch criteria.varianceTier {
        case .chartHits:
            combined.append(contentsOf: mkTracks)
            combined.append(contentsOf: rssTracks)
            combined.append(contentsOf: ytTracks)
            combined.append(contentsOf: genreTracks)
            combined.append(contentsOf: subTracks)
        case .balanced:
            combined.append(contentsOf: subTracks)
            combined.append(contentsOf: genreTracks)
            combined.append(contentsOf: mkTracks.prefix(5))
            combined.append(contentsOf: rssTracks.prefix(5))
            combined.append(contentsOf: ytTracks.prefix(4))
        case .deepCuts:
            combined.append(contentsOf: subTracks)
            combined.append(contentsOf: genreTracks)
            combined.append(contentsOf: ytTracks.prefix(3))
        }

        if combined.count < 15 {
            combined.append(contentsOf: Self.curatedFallbackSeeds(for: primaryGenre))
        }

        var seen = Set<String>()
        var unique: [PlaylistItem] = []
        for item in combined where !seen.contains(item.id) {
            seen.insert(item.id)
            unique.append(item)
            if unique.count >= limit {
                break
            }
        }
        return unique
    }

    static func curatedFallbackSeeds(for genre: PlaylistGenre) -> [PlaylistItem] {
        switch genre {
        case .electronic:
            return [
                PlaylistItem(artist: "M83", song: "Midnight City", album: "Hurry Up, We're Dreaming", badge: "Top Chart"),
                PlaylistItem(artist: "Kavinsky", song: "Nightcall", album: "OutRun", badge: "Trending"),
                PlaylistItem(artist: "The Midnight", song: "Sunset", album: "Endless Summer", badge: "AI Pick"),
                PlaylistItem(artist: "RÜFÜS DU SOL", song: "Innerbloom", album: "Bloom", badge: "Deep Cut"),
                PlaylistItem(artist: "Fred again..", song: "Delilah (pull me out of this)", album: "Actual Life 3", badge: "Trending"),
                PlaylistItem(artist: "Disclosure", song: "Latch", album: "Settle", badge: "Top Chart"),
                PlaylistItem(artist: "Daft Punk", song: "Instant Crush", album: "Random Access Memories", badge: "AI Pick"),
                PlaylistItem(artist: "ODESZA", song: "The Last Goodbye", album: "The Last Goodbye", badge: "New Release"),
                PlaylistItem(artist: "Bicep", song: "Glue", album: "Bicep", badge: "Deep Cut"),
                PlaylistItem(artist: "Justice", song: "Neverender", album: "Hyperdrama", badge: "New Release"),
                PlaylistItem(artist: "Peggy Gou", song: "(It Goes Like) Nanana", album: "I Hear You", badge: "Trending"),
                PlaylistItem(artist: "Lane 8", song: "Road", album: "Brightest Lights", badge: "Deep Cut"),
                PlaylistItem(artist: "Empire of the Sun", song: "Walking On A Dream", album: "Walking On A Dream", badge: "Top Chart"),
                PlaylistItem(artist: "gesaffelstein", song: "Pursuit", album: "Aleph", badge: "Deep Cut"),
                PlaylistItem(artist: "Bonobo", song: "Rosewood", album: "Fragments", badge: "AI Pick")
            ]
        case .indie:
            return [
                PlaylistItem(artist: "Tame Impala", song: "The Less I Know The Better", album: "Currents", badge: "Top Chart"),
                PlaylistItem(artist: "Beach House", song: "Space Song", album: "Depression Cherry", badge: "Trending"),
                PlaylistItem(artist: "Alvvays", song: "Archie, Marry Me", album: "Alvvays", badge: "AI Pick"),
                PlaylistItem(artist: "Fontaines D.C.", song: "Starburster", album: "Romance", badge: "New Release"),
                PlaylistItem(artist: "Phoebe Bridgers", song: "Kyoto", album: "Punisher", badge: "AI Pick"),
                PlaylistItem(artist: "The 1975", song: "About You", album: "Being Funny in a Foreign Language", badge: "Trending"),
                PlaylistItem(artist: "Men I Trust", song: "Show Me How", album: "Show Me How", badge: "Deep Cut"),
                PlaylistItem(artist: "Slowdive", song: "kisses", album: "everything is alive", badge: "New Release"),
                PlaylistItem(artist: "Japanese Breakfast", song: "Be Sweet", album: "Jubilee", badge: "AI Pick"),
                PlaylistItem(artist: "Clairo", song: "Sexy to Someone", album: "Charm", badge: "New Release"),
                PlaylistItem(artist: "Cigarettes After Sex", song: "Apocalypse", album: "Cigarettes After Sex", badge: "Top Chart"),
                PlaylistItem(artist: "Cannons", song: "Fire for You", album: "Shadows", badge: "Trending"),
                PlaylistItem(artist: "Boygenius", song: "Not Strong Enough", album: "the record", badge: "Top Chart"),
                PlaylistItem(artist: "Dayglow", song: "Can I Call You Tonight?", album: "Fuzzybrain", badge: "AI Pick"),
                PlaylistItem(artist: "Wallows", song: "Are You Bored Yet?", album: "Nothing Happens", badge: "Trending")
            ]
        case .rock:
            return [
                PlaylistItem(artist: "Fleetwood Mac", song: "The Chain", album: "Rumours", badge: "Top Chart"),
                PlaylistItem(artist: "Arctic Monkeys", song: "Do I Wanna Know?", album: "AM", badge: "Top Chart"),
                PlaylistItem(artist: "The Killers", song: "Mr. Brightside", album: "Hot Fuss", badge: "Top Chart"),
                PlaylistItem(artist: "Radiohead", song: "Weird Fishes/Arpeggi", album: "In Rainbows", badge: "Deep Cut"),
                PlaylistItem(artist: "The Strokes", song: "The Adults Are Talking", album: "The New Abnormal", badge: "Trending"),
                PlaylistItem(artist: "Queens of the Stone Age", song: "No One Knows", album: "Songs for the Deaf", badge: "AI Pick"),
                PlaylistItem(artist: "Muse", song: "Starlight", album: "Black Holes and Revelations", badge: "Top Chart"),
                PlaylistItem(artist: "Foo Fighters", song: "Everlong", album: "The Colour and the Shape", badge: "Top Chart"),
                PlaylistItem(artist: "Turnstile", song: "MYSTERY", album: "GLOW ON", badge: "Trending"),
                PlaylistItem(artist: "Sam Fender", song: "Seventeen Going Under", album: "Seventeen Going Under", badge: "AI Pick"),
                PlaylistItem(artist: "Linkin Park", song: "The Emptiness Machine", album: "From Zero", badge: "New Release"),
                PlaylistItem(artist: "Paramore", song: "This Is Why", album: "This Is Why", badge: "Trending"),
                PlaylistItem(artist: "Deftones", song: "Change (In the House of Flies)", album: "White Pony", badge: "AI Pick"),
                PlaylistItem(artist: "Interpol", song: "Evil", album: "Antics", badge: "Deep Cut"),
                PlaylistItem(artist: "Royal Blood", song: "Figure It Out", album: "Royal Blood", badge: "AI Pick")
            ]
        case .metal:
            return [
                PlaylistItem(artist: "Iron Maiden", song: "The Trooper", album: "Piece of Mind", badge: "Top Chart"),
                PlaylistItem(artist: "Metallica", song: "Master of Puppets", album: "Master of Puppets", badge: "Top Chart"),
                PlaylistItem(artist: "Gojira", song: "Stranded", album: "Magma", badge: "AI Pick"),
                PlaylistItem(artist: "Spiritbox", song: "Circle With Me", album: "Eternal Blue", badge: "Trending"),
                PlaylistItem(artist: "Sleep Token", song: "The Summoning", album: "Take Me Back To Eden", badge: "Trending"),
                PlaylistItem(artist: "Judas Priest", song: "Painkiller", album: "Painkiller", badge: "Top Chart"),
                PlaylistItem(artist: "Megadeth", song: "Tornado of Souls", album: "Rust in Peace", badge: "AI Pick"),
                PlaylistItem(artist: "Ghost", song: "Square Hammer", album: "Popestar", badge: "Trending"),
                PlaylistItem(artist: "Bring Me The Horizon", song: "Kool-Aid", album: "POST HUMAN: NeX GEn", badge: "New Release"),
                PlaylistItem(artist: "Mastodon", song: "Teardrinker", album: "Hushed and Grim", badge: "Deep Cut"),
                PlaylistItem(artist: "Architects", song: "Animals", album: "For Those That Wish to Exist", badge: "Trending"),
                PlaylistItem(artist: "Opeth", song: "Ghost of Perdition", album: "Ghost Reveries", badge: "Deep Cut"),
                PlaylistItem(artist: "Trivium", song: "In the Court of the Dragon", album: "In the Court of the Dragon", badge: "AI Pick"),
                PlaylistItem(artist: "Black Sabbath", song: "Heaven and Hell", album: "Heaven and Hell", badge: "Top Chart"),
                PlaylistItem(artist: "Dio", song: "Holy Diver", album: "Holy Diver", badge: "Top Chart")
            ]
        default:
            return [
                PlaylistItem(artist: "The Weeknd", song: "Blinding Lights", album: "After Hours", badge: "Top Chart"),
                PlaylistItem(artist: "Dua Lipa", song: "Houdini", album: "Radical Optimism", badge: "New Release"),
                PlaylistItem(artist: "Billie Eilish", song: "BIRDS OF A FEATHER", album: "HIT ME HARD AND SOFT", badge: "Top Chart"),
                PlaylistItem(artist: "Sabrina Carpenter", song: "Espresso", album: "Short n' Sweet", badge: "Top Chart"),
                PlaylistItem(artist: "Charli xcx", song: "360", album: "BRAT", badge: "Trending"),
                PlaylistItem(artist: "Kendrick Lamar", song: "luther", album: "GNX", badge: "New Release"),
                PlaylistItem(artist: "SZA", song: "Kill Bill", album: "SOS", badge: "Top Chart"),
                PlaylistItem(artist: "Chappell Roan", song: "Good Luck, Babe!", album: "Good Luck, Babe!", badge: "Trending"),
                PlaylistItem(artist: "Tyler, The Creator", song: "St. Chroma", album: "CHROMAKOPIA", badge: "New Release"),
                PlaylistItem(artist: "Daft Punk", song: "Get Lucky", album: "Random Access Memories", badge: "Top Chart"),
                PlaylistItem(artist: "Kaytranada", song: "10%", album: "BUBBA", badge: "AI Pick"),
                PlaylistItem(artist: "Anderson .Paak", song: "Come Down", album: "Malibu", badge: "AI Pick"),
                PlaylistItem(artist: "Khruangbin", song: "Time (You and I)", album: "Mordechai", badge: "Deep Cut"),
                PlaylistItem(artist: "ROSALÍA", song: "DESPECHÁ", album: "MOTOMAMI +", badge: "Trending"),
                PlaylistItem(artist: "Jungle", song: "Back On 74", album: "Volcano", badge: "Trending")
            ]
        }
    }
}
