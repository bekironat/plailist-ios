//
//  GeminiService.swift
//  PlaiList
//
//  Created by Bekir AKIN on 22.02.2024.
//

import GoogleGenerativeAI
import FirebaseDatabase

enum GenerativeAIServiceError : Error {
    case notValidData(response: String)
    case responseEmpty
}

struct GenerativeAIPrompt {
    let input: String
    let output: String

    var promptInput: String {
        "input: \(input)"
    }

    var promptOutput: String {
        "output: \(output)"
    }
}

protocol GenerativeAIService {
    func sendQuery(text: String) async throws -> GenerativePlaylistModel
}

class GeminiService: GenerativeAIService {

    private static let inputExample = """
    You are a music expert that can find and recommend songs for users who are seaching for good quality music.
    Generate playlist which we can define it with these words "Best heavy metal songs", playlist size must be between 20 or 35 songs. Songs should be available on Apple Music and Spotify streaming services. Playlist should not contain dublicate songs with same name and artist. Json output fields' names should have same example output fields' name.
    If output json fields are missing set them as null. Try to maximize the variation of songs and artist.
    """

    private static let outputExample = """
    "{
    "title": "Best Heavy Metal songs of all times",
    "playlist": [
        {
            "song": "Trooper",
            "album": "Two minutes to midnight",
            "artist": "Iron Maiden"
        },
        {
            "song": "Fade to black",
            "album": "Master of puppets",
            "artist": "Metallica"
        },
        {
            "song": "Holy Diver",
            "album": "Holy Diver",
            "artist": "Dio"
        },
        {
            "song": "Crazy Train",
            "album": "Blizzard of Ozz",
            "artist": "Ozzy Osbourne"
        },
        {
            "song": "Black Wind, Fire and Steel",
            "album": "Fighting the World",
            "artist": "Manowar"
        },
        {
            "song": "Neon Knights",
            "album": "Heaven & Hell",
            "artist": "Black Sabbath"
        },
        {
            "song": "Peace Sells",
            "album": "Peace Sells... But Who's Buying?",
            "artist": "Megadeth"
        },
        {
            "song": "I Wanna Be Somebody",
            "album": "W.A.S.P.",
            "artist": "W.A.S.P."
        },
        {
            "song": "Eternal Rains Will Come",
            "album": "Pale Communion",
            "artist": "Opeth"
        },
        {
            "song": "Painkiller",
            "album": "Painkiller",
            "artist": "Judas Priest"
        },
        {
            "song": "Got the Time",
            "album": "Persistence of Time",
            "artist": "Anthrax"
        },
        {
            "song": "Pull Me Under",
            "album": "Images and Words",
            "artist": "Dream Theater"
        },
        {
            "song": "Aerials",
            "album": "Toxicity",
            "artist": "System Of A Down"
        },
        {
            "song": "Schism",
            "album": "Lateralus",
            "artist": "TOOL"
        },
        {
            "song": "Tornado Of Souls",
            "album": "Rust In Peace",
            "artist": "Megadeth"
        },
        {
            "song": "Nothing Else Matters",
            "album": "Black Album",
            "artist": "Metallica"
        },
        {
            "song": "Tears of the Dragon",
            "album": "Balls to Picasso",
            "artist": "Bruce Dickinson"
        },
        {
            "song": "Fear of the Dark",
            "album": "Fear of the Dark",
            "artist": "Iron Maiden"
        },
        {
            "song": "Meet Your Maker",
            "album": "Foregone",
            "artist": "In Flames"
        },
        {
            "song": "Alma Mater",
            "album": "Wolfheart",
            "artist": "Moonspell"
        },
        {
            "song": "The Shadow Of The Abattoir",
            "album": "In The Court Of The Dragon",
            "artist": "Trivium"
        },
        {
            "song": "Raining Blood",
            "album": "Reign In Blood",
            "artist": "Slayer"
        },
        {
            "song": "Ich will",
            "album": "Mutter",
            "artist": "Rammstein"
        },
        {
            "song": "Sultan's Curse",
            "album": "Emperor of Sand",
            "artist": "Mastodon"
        },
        {
            "song": "Square Hammer",
            "album": "Meliora",
            "artist": "Ghost"
        },
        {
            "song": "Numb",
            "album": "Meteora",
            "artist": "LINKIN PARK"
        },
        {
            "song": "Everytime I Die",
            "album": "Follow the Reaper",
            "artist": "Children of Bodom"
        },
        {
            "song": "Forward Momentum",
            "album": "Atoma",
            "artist": "Dark Tranquillity"
        },
        {
            "song": "Halo",
            "album": "The Blackening",
            "artist": "Machine Head"
        },
        {
            "song": "End of All Hope",
            "album": "Century Child",
            "artist": "Nightwish"
        },
        {
            "song": "The Bard's Song",
            "album": "Somewhere Far Beyond",
            "artist": "Blind Guardian"
        },
        {
            "song": "Perfect Gentleman",
            "album": "Master of the Rings",
            "artist": "Helloween"
        },
        {
            "song": "And the Bands Played on",
            "album": "Denim and Leather",
            "artist": "Saxon"
        },
        {
            "song": "Badlands",
            "album": "Blessing In Disguise",
            "artist": "Metal Church"
        }
    ]
    }"
    """




    var model: GenerativeModel
    private var chatHistory: [ModelContent] = []
    private var chat: Chat

    init() {
        let config = GenerationConfig(
            temperature: 0.85,
            topP: 0.75,
            topK: 24,
            maxOutputTokens: 6144
        )

        guard let apiKey = Bundle.main.infoDictionary?["GEMINI_API_KEY"] as? String else {
            fatalError("Add `GEMINI_API_KEY` as an Environment Variable in your app's scheme.")
        }

        model = GenerativeModel(
            name: "gemini-1.0-pro-001",
            apiKey: apiKey,
            generationConfig: config,
            safetySettings: [
                SafetySetting(harmCategory: .harassment, threshold: .blockMediumAndAbove),
                SafetySetting(harmCategory: .hateSpeech, threshold: .blockMediumAndAbove),
                SafetySetting(harmCategory: .sexuallyExplicit, threshold: .blockMediumAndAbove),
                SafetySetting(harmCategory: .dangerousContent, threshold: .blockMediumAndAbove)
            ]
        )
        chat = model.startChat(history: chatHistory)
    }

    func sendQuery(text: String) async throws -> GenerativePlaylistModel {
        let spotify = SpotifyManager.shared.isSpotifyAvalaible ? " and Spotify" : ""
        let query = """
        You are a music expert that can find and recommend songs for users who are seaching for good quality music.
        Generate playlist in plain json output format which contains title for playlist and playlist field with array of list items contains artist, song, genre, year. We can define tracks with these words " \(text) ". Title for playlist will have 'title' key. All the json field keys should be lower case. Playlist size should be between 15 to 20 tracks. Songs should be available on Apple Music\(spotify) streaming services. Try to maximize the variation of songs and artist.
        """ //  rhythm, vocals, list of topics, list of themes and list of symbols.

        let response = try await chat.sendMessage(query)
        let responseText: String = response.text ?? ""
        var responseJson = ""
        if let text = extractJSONString(from: responseText) {
            responseJson = text.replacingOccurrences(of: "\\\"", with: "\"")
                .replacingOccurrences(of: "\n", with: "")
                .replacingOccurrences(of: "`", with: "'")
                .replacingOccurrences(of:"'", with: "'")
        }
        print("Gemini response: \(responseText)")

        guard let data = responseJson.data(using: .utf8), !responseJson.isEmpty else { throw GenerativeAIServiceError.responseEmpty }
        do {
            var model = try JSONDecoder().decode(GenerativePlaylistModel.self, from: data)
            //chatHistory.append(ModelContent(role: "user", parts: text))
            //chatHistory.append(ModelContent(role: "model", parts: responseText))
            model.prompt = text
            return model
        } catch {
            print("Error desc: \(error)")
            throw GenerativeAIServiceError.notValidData(response: responseText)
        }
    }

    func generateContent(text: String) async throws -> GenerativePlaylistModel {
        let spotify = SpotifyManager.shared.isSpotifyAvalaible ? " and Spotify" : ""
        let input = """
         Generate playlist which we can define it with these words " \(text) ", playlist size must be between 20 or 35 songs. Songs should be available on Apple Music\(spotify) streaming services. Json output fields' names should have same example output fields' name. Try to maximize the variation of songs and artist. Playlist should not contain dublicate songs with same name and artist.
         """

        let example = GenerativeAIPrompt(input: Self.inputExample,
                                         output: Self.outputExample)
        let query = GenerativeAIPrompt(input:  input,
                                       output: "")

        let response = try await model.generateContent( example.promptInput,
                                                        example.promptOutput,
                                                        query.promptInput,
                                                        query.promptOutput)
        let json = extractJSONString(from: response.text ) ?? ""
        let responseJson = json.replacingOccurrences(of: "\\\"", with: "\"")
            .replacingOccurrences(of: "\n", with: "")
            .replacingOccurrences(of: "`", with: "")
            .replacingOccurrences(of: "\'", with: "'")
        print("Gemini response frrmatted: \(responseJson)")
        guard let data = responseJson.data(using: .utf8), !responseJson.isEmpty else { throw GenerativeAIServiceError.responseEmpty }
        do {
            let playlistModel = try JSONDecoder().decode(GenerativePlaylistModel.self, from: data)
            let filtered: [PlaylistItem] = removeDuplicates(from:  playlistModel.playlist)
            let model = GenerativePlaylistModel(playlist: filtered, title: playlistModel.title, prompt: text)
            return model
        } catch {
            print("Error desc: \(error)")
            throw GenerativeAIServiceError.notValidData(response: response.text ?? "")
        }
    }

    private func removeDuplicates(from playlist: [PlaylistItem]) -> [PlaylistItem] {
        var uniqueSongs = Set<String>()
        var result = [PlaylistItem]()

        for item in playlist {
            if !uniqueSongs.contains(item.id) {
                uniqueSongs.insert(item.id)
                result.append(item)
            }
        }
        return result
    }

    private func extractJSONString(from text: String?) -> String? {
        guard let text else { return nil }
        var jsonString: String?
        let pattern = #"\{[^{}]*(?:\{[^{}]*\}[^{}]*)*\}"#
        do {
            let regex = try NSRegularExpression(pattern: pattern, options: [])
            let nsRange = NSRange(text.startIndex..<text.endIndex, in: text)
            let matches = regex.matches(in: text, options: [], range: nsRange)
            if let match = matches.first, let range = Range(match.range, in: text) {
                jsonString = String(text[range])
            }
        } catch {
            print("Regex error: \(error)")
        }

        return jsonString
    }

}
