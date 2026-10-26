//
//  PlaylistCriteria.swift
//  PlaiList
//
//  Created for PlaiList v2 Studio Mixer.
//

import Foundation
import SwiftUI

enum PlaylistMood: String, CaseIterable, Codable, Hashable, Identifiable {
    case euphoric = "Euphoric"
    case chill = "Chill"
    case energetic = "Energetic"
    case melancholic = "Melancholic"
    case focus = "Focus"
    case romantic = "Romantic"
    case dark = "Dark"
    case nostalgic = "Nostalgic"
    case workout = "Workout"
    case feelGood = "Feel-Good"

    var id: String { rawValue }

    var icon: String {
        switch self {
        case .euphoric: return "sparkles"
        case .chill: return "wind"
        case .energetic: return "bolt.fill"
        case .melancholic: return "cloud.rain.fill"
        case .focus: return "scope"
        case .romantic: return "heart.fill"
        case .dark: return "moon.stars.fill"
        case .nostalgic: return "opticaldisc.fill"
        case .workout: return "flame.fill"
        case .feelGood: return "sun.max.fill"
        }
    }
}

enum PlaylistGenre: String, CaseIterable, Codable, Hashable, Identifiable {
    case pop = "Pop"
    case rock = "Rock"
    case electronic = "Electronic"
    case hipHop = "Hip-Hop"
    case rnb = "R&B"
    case indie = "Indie"
    case metal = "Metal"
    case jazz = "Jazz"
    case latin = "Latin"
    case kpop = "K-Pop"
    case classical = "Classical"
    case country = "Country"

    var id: String { rawValue }

    var icon: String {
        switch self {
        case .pop: return "star.fill"
        case .rock: return "guitars.fill"
        case .electronic: return "waveform.path.ecg"
        case .hipHop: return "mic.fill"
        case .rnb: return "music.quarternote.3"
        case .indie: return "leaf.fill"
        case .metal: return "bolt.horizontal.fill"
        case .jazz: return "pianokeys"
        case .latin: return "flame"
        case .kpop: return "sparkle"
        case .classical: return "music.note.list"
        case .country: return "sun.haze.fill"
        }
    }

    var subgenres: [String] {
        switch self {
        case .pop:
            return ["Synth-Pop", "Dance-Pop", "Electropop", "Hyperpop", "Disco Pop", "Acoustic Pop"]
        case .rock:
            return ["Classic Rock", "Alt-Rock", "Post-Punk", "Garage Rock", "Prog Rock", "Hard Rock"]
        case .electronic:
            return ["Synthwave", "French House", "Melodic Techno", "Drum & Bass", "Chillwave", "Ambient"]
        case .hipHop:
            return ["Boom Bap", "Melodic Trap", "Jazz Rap", "Conscious Hip-Hop", "UK Drill", "Cloud Rap"]
        case .rnb:
            return ["Neo-Soul", "Alternative R&B", "90s R&B", "Funk & Soul", "Quiet Storm", "Contemporary R&B"]
        case .indie:
            return ["Dream Pop", "Shoegaze", "Indie Folk", "Bedroom Pop", "Indie Rock", "Lo-Fi Indie"]
        case .metal:
            return ["Heavy Metal", "Thrash Metal", "Power Metal", "Progressive Metal", "Metalcore", "Symphonic Metal"]
        case .jazz:
            return ["Cool Jazz", "Nu-Jazz", "Bebop", "Smooth Jazz", "Jazz Fusion", "Bossa Nova"]
        case .latin:
            return ["Reggaeton", "Latin Pop", "Salsa", "Bachata", "Latin Trap", "Bossa & Samba"]
        case .kpop:
            return ["K-Pop Idol Hits", "K-R&B", "K-Indie", "K-Hip-Hop", "City Pop Korea", "Girl Crush"]
        case .classical:
            return ["Neo-Classical", "Cinematic Score", "Solo Piano", "Chamber Strings", "Baroque", "Romantic Era"]
        case .country:
            return ["Americana", "Outlaw Country", "Country Pop", "Bluegrass", "Folk Country", "Southern Rock"]
        }
    }
}

enum TempoRange: String, CaseIterable, Codable, Hashable, Identifiable {
    case downtempo = "Downtempo"
    case midTempo = "Mid-Tempo"
    case upbeat = "Upbeat"
    case highOctane = "Octane"

    var id: String { rawValue }

    var bpmLabel: String {
        switch self {
        case .downtempo: return "60-90"
        case .midTempo: return "90-115"
        case .upbeat: return "115-135"
        case .highOctane: return "135+"
        }
    }

    var defaultBPM: Double {
        switch self {
        case .downtempo: return 78
        case .midTempo: return 104
        case .upbeat: return 122
        case .highOctane: return 145
        }
    }

    var minBPM: Double {
        switch self {
        case .downtempo: return 60
        case .midTempo: return 90
        case .upbeat: return 115
        case .highOctane: return 135
        }
    }

    var maxBPM: Double {
        switch self {
        case .downtempo: return 90
        case .midTempo: return 115
        case .upbeat: return 135
        case .highOctane: return 175
        }
    }

    static func from(bpm: Double) -> TempoRange {
        switch bpm {
        case ..<90: return .downtempo
        case 90..<115: return .midTempo
        case 115..<135: return .upbeat
        default: return .highOctane
        }
    }
}

enum RhythmStyle: String, CaseIterable, Codable, Hashable, Identifiable {
    case fourOnTheFloor = "Four-on-the-Floor"
    case syncopatedFunky = "Syncopated Funky"
    case acousticOrganic = "Acoustic"
    case drivingPulse = "Driving Pulse"
    case breakbeat = "Breakbeat"
    case loFi = "Lo-Fi"
    case polyrhythmic = "Polyrhythmic"

    var id: String { rawValue }
}

enum LyricsTheme: String, CaseIterable, Codable, Hashable, Identifiable {
    case love = "Love"
    case heartbreak = "Heartbreak"
    case hustle = "Hustle"
    case nightlife = "Nightlife"
    case storytelling = "Storytelling"
    case wanderlust = "Wanderlust"
    case empowerment = "Empowerment"
    case instrumental = "Instrumental / No Vocals"

    var id: String { rawValue }

    var icon: String {
        switch self {
        case .love: return "heart"
        case .heartbreak: return "heart.slash"
        case .hustle: return "bolt.shield"
        case .nightlife: return "wineglass.fill"
        case .storytelling: return "book.closed.fill"
        case .wanderlust: return "airplane"
        case .empowerment: return "Hands.sparkles.fill".lowercased() == "hands.sparkles.fill" ? "sparkles" : "star"
        case .instrumental: return "waveform"
        }
    }
}

enum VarianceTier: String, Codable, Hashable {
    case chartHits = "Chart Hits & Favs"
    case balanced = "Balanced"
    case deepCuts = "Deep Cuts & Rare"

    var description: String {
        switch self {
        case .chartHits:
            return "Prioritize well-known chart hits, top streaming tracks, and crowd favorites."
        case .balanced:
            return "Blend trending songs and recognizable hits with curated album gems and rising tracks."
        case .deepCuts:
            return "Maximize artist diversity, underground deep cuts, B-sides, and fresh discoveries."
        }
    }
}

struct PlaylistPreset: Identifiable, Hashable {
    let id: String
    let title: String
    let subtitle: String
    let icon: String
    let bpm: Int
    let gradientColors: [Color]
    let criteria: PlaylistCriteria

    static let allPresets: [PlaylistPreset] = [
        PlaylistPreset(
            id: "late_night_drive",
            title: "Late Night Drive",
            subtitle: "Synthwave · Electro Noir",
            icon: "car.fill",
            bpm: 122,
            gradientColors: [Color(red: 0.18, green: 0.08, blue: 0.35), Color(red: 0.35, green: 0.06, blue: 0.22)],
            criteria: PlaylistCriteria(
                moods: [.euphoric, .chill],
                genres: [.electronic, .indie],
                subgenres: ["Synthwave", "Dream Pop"],
                tempoRange: .upbeat,
                targetBPM: 122,
                rhythm: .fourOnTheFloor,
                lyricsTheme: .nightlife,
                variance: 0.50
            )
        ),
        PlaylistPreset(
            id: "cardio_rush",
            title: "Cardio Rush",
            subtitle: "EDM · Peak Bass · Power",
            icon: "figure.run",
            bpm: 142,
            gradientColors: [Color(red: 0.55, green: 0.08, blue: 0.15), Color(red: 0.22, green: 0.05, blue: 0.10)],
            criteria: PlaylistCriteria(
                moods: [.energetic, .workout],
                genres: [.electronic, .hipHop],
                subgenres: ["Drum & Bass", "Melodic Techno", "Melodic Trap"],
                tempoRange: .highOctane,
                targetBPM: 142,
                rhythm: .drivingPulse,
                lyricsTheme: .hustle,
                variance: 0.30
            )
        ),
        PlaylistPreset(
            id: "sunday_espresso",
            title: "Sunday Espresso",
            subtitle: "Neo-Soul · Acoustic Warmth",
            icon: "cup.and.saucer.fill",
            bpm: 84,
            gradientColors: [Color(red: 0.38, green: 0.22, blue: 0.10), Color(red: 0.16, green: 0.10, blue: 0.08)],
            criteria: PlaylistCriteria(
                moods: [.chill, .feelGood],
                genres: [.rnb, .jazz],
                subgenres: ["Neo-Soul", "Bossa Nova", "Smooth Jazz"],
                tempoRange: .downtempo,
                targetBPM: 84,
                rhythm: .loFi,
                lyricsTheme: .love,
                variance: 0.55
            )
        ),
        PlaylistPreset(
            id: "golden_hour_indie",
            title: "Golden Hour Indie",
            subtitle: "Dream Pop · Sunset Road",
            icon: "sun.horizon.fill",
            bpm: 108,
            gradientColors: [Color(red: 0.48, green: 0.20, blue: 0.18), Color(red: 0.20, green: 0.10, blue: 0.26)],
            criteria: PlaylistCriteria(
                moods: [.nostalgic, .feelGood],
                genres: [.indie, .rock],
                subgenres: ["Dream Pop", "Indie Rock", "Bedroom Pop"],
                tempoRange: .midTempo,
                targetBPM: 108,
                rhythm: .acousticOrganic,
                lyricsTheme: .wanderlust,
                variance: 0.60
            )
        ),
        PlaylistPreset(
            id: "deep_focus_flow",
            title: "Neural Deep Focus",
            subtitle: "Ambient · Neo-Classical",
            icon: "brain.head.profile",
            bpm: 76,
            gradientColors: [Color(red: 0.08, green: 0.24, blue: 0.32), Color(red: 0.08, green: 0.12, blue: 0.22)],
            criteria: PlaylistCriteria(
                moods: [.focus, .chill],
                genres: [.electronic, .classical],
                subgenres: ["Ambient", "Neo-Classical", "Chillwave"],
                tempoRange: .downtempo,
                targetBPM: 76,
                rhythm: .loFi,
                lyricsTheme: .instrumental,
                variance: 0.75
            )
        )
    ]
}

struct PlaylistCriteria: Codable, Hashable {
    var moods: Set<PlaylistMood> = [.euphoric, .chill]
    var genres: Set<PlaylistGenre> = [.electronic, .indie]
    var subgenres: Set<String> = ["Synthwave", "Dream Pop"]
    var tempoRange: TempoRange = .upbeat
    var targetBPM: Double = 122
    var rhythm: RhythmStyle = .fourOnTheFloor
    var lyricsTheme: LyricsTheme = .nightlife
    var variance: Double = 0.50 // 0.0 (Chart Hits) -> 0.5 (Balanced) -> 1.0 (Deep Cuts)

    var varianceTier: VarianceTier {
        switch variance {
        case ..<0.34: return .chartHits
        case 0.34..<0.67: return .balanced
        default: return .deepCuts
        }
    }

    var availableSubgenres: [String] {
        let orderedGenres = PlaylistGenre.allCases.filter { genres.contains($0) }
        let targetGenres = orderedGenres.isEmpty ? [.pop] : orderedGenres
        var seen = Set<String>()
        var result: [String] = []
        for genre in targetGenres {
            for sub in genre.subgenres where !seen.contains(sub) {
                seen.insert(sub)
                result.append(sub)
            }
        }
        return result
    }

    mutating func toggleMood(_ mood: PlaylistMood) {
        if moods.contains(mood) {
            if moods.count > 1 {
                moods.remove(mood)
            }
        } else {
            moods.insert(mood)
        }
    }

    mutating func toggleGenre(_ genre: PlaylistGenre) {
        if genres.contains(genre) {
            if genres.count > 1 {
                genres.remove(genre)
                let validSubs = Set(availableSubgenres)
                subgenres = subgenres.intersection(validSubs)
            }
        } else {
            genres.insert(genre)
            if subgenres.isEmpty, let firstSub = genre.subgenres.first {
                subgenres.insert(firstSub)
            }
        }
    }

    mutating func toggleSubgenre(_ subgenre: String) {
        if subgenres.contains(subgenre) {
            subgenres.remove(subgenre)
        } else {
            subgenres.insert(subgenre)
        }
    }

    mutating func selectTempoRange(_ range: TempoRange) {
        tempoRange = range
        targetBPM = range.defaultBPM
    }
}

enum PlaylistPromptBuilder {
    static func buildSummaryLine(from criteria: PlaylistCriteria) -> String {
        let genreText = PlaylistGenre.allCases
            .filter { criteria.genres.contains($0) }
            .map(\.rawValue)
            .joined(separator: " & ")
        let subText = criteria.subgenres.sorted().prefix(2).joined(separator: ", ")
        let tempoText = "\(criteria.tempoRange.rawValue) (\(Int(criteria.targetBPM)) BPM)"
        let parts = [
            genreText.isEmpty ? "Pop" : genreText,
            subText.isEmpty ? nil : subText,
            tempoText,
            criteria.lyricsTheme.rawValue,
            criteria.varianceTier.rawValue
        ].compactMap { $0 }
        return parts.joined(separator: " · ")
    }

    static func buildBadges(from criteria: PlaylistCriteria) -> [String] {
        var badges: [String] = []
        for mood in PlaylistMood.allCases where criteria.moods.contains(mood) {
            badges.append(mood.rawValue)
        }
        let genreStr = PlaylistGenre.allCases
            .filter { criteria.genres.contains($0) }
            .map(\.rawValue)
            .joined(separator: " / ")
        let subStr = criteria.subgenres.sorted().prefix(2).joined(separator: " · ")
        if !subStr.isEmpty {
            badges.append("\(genreStr) · \(subStr)")
        } else if !genreStr.isEmpty {
            badges.append(genreStr)
        }
        badges.append("\(Int(criteria.targetBPM)) BPM \(criteria.tempoRange.rawValue)")
        badges.append(criteria.rhythm.rawValue)
        badges.append(criteria.lyricsTheme.rawValue)
        badges.append(criteria.varianceTier.rawValue)
        return badges
    }

    static func buildPrompt(from criteria: PlaylistCriteria, trendingSeeds: [String] = []) -> String {
        let moodList = PlaylistMood.allCases
            .filter { criteria.moods.contains($0) }
            .map(\.rawValue)
            .joined(separator: ", ")
        let genreList = PlaylistGenre.allCases
            .filter { criteria.genres.contains($0) }
            .map(\.rawValue)
            .joined(separator: ", ")
        let subgenreList = criteria.subgenres.sorted().joined(separator: ", ")

        var prompt = """
        Curate a 15-song playlist tailored to these exact DJ Studio parameters:
        - Mood & Atmosphere: \(moodList.isEmpty ? "Energetic" : moodList)
        - Primary Genres: \(genreList.isEmpty ? "Pop" : genreList)
        - Subgenres: \(subgenreList.isEmpty ? "Contemporary" : subgenreList)
        - Tempo: \(criteria.tempoRange.rawValue) (\(criteria.tempoRange.bpmLabel) BPM, target ~\(Int(criteria.targetBPM)) BPM)
        - Rhythm & Groove: \(criteria.rhythm.rawValue)
        - Lyrical Theme: \(criteria.lyricsTheme.rawValue)
        - Discovery Variance (\(Int(criteria.variance * 100))%): \(criteria.varianceTier.rawValue) — \(criteria.varianceTier.description)
        """

        if !trendingSeeds.isEmpty {
            let formattedSeeds = trendingSeeds.prefix(12).joined(separator: "; ")
            prompt += "\n- Live Trending & Chart Reference Candidates (include relevant songs that fit the vibe/genre): \(formattedSeeds)"
        }

        return prompt
    }
}
