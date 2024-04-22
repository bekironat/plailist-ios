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
    Generate playlist which we can define it with these words "Best heavy metal songs", playlist size must be between 20 or 35 songs. Songs should be available on Apple Music and Spotify streaming services. Playlist should not contain dublicate songs with same name and artist. Json output fields' names should have same example output fields' name.
    If output json fields are missing set them as null.
    """

    private static let outputExample = """
    "{
    "title": "Best Heavy Metal songs of all times",
    "playlist": [
        {
            "song": "Trooper",
            "album": "Two minutes to midnight",
            "artist": "Iron Maiden",
            "genre": "New wave of British Metal",
            "year": 1981
        },
        {
            "song": "Fade to black",
            "album": "Master of puppets",
            "artist": "Metallica",
            "genre": "Trash Metal",
            "year": 1985
        },
        {
            "song": "Holy Diver",
            "album": "Holy Diver",
            "artist": "Dio",
            "genre": "Heavy Metal",
            "year": 1983
        },
        {
            "song": "Crazy Train",
            "album": "Blizzard of Ozz",
            "artist": "Ozzy Osbourne",
            "genre": "Heavy Metal",
            "year": 1980
        },
        {
            "song": "Black Wind, Fire and Steel",
            "album": "Fighting the World",
            "artist": "Manowar",
            "genre": "Heavy Metal",
            "year": 1987
        },
        {
            "song": "Neon Knights",
            "album": "Heaven & Hell",
            "artist": "Black Sabbath",
            "genre": "Heavy Metal",
            "year": 1980
        },
        {
            "song": "Peace Sells",
            "album": "Peace Sells... But Who's Buying?",
            "artist": "Megadeth",
            "genre": "Trash Metal",
            "year": 1986
        },
        {
            "song": "I Wanna Be Somebody",
            "album": "W.A.S.P.",
            "artist": "W.A.S.P.",
            "genre": "Heavy Metal",
            "year": 1984
        },
        {
            "song": "Eternal Rains Will Come",
            "album": "Pale Communion",
            "artist": "Opeth",
            "genre": "Heavy Metal",
            "year": 2010
        },
        {
            "song": "Painkiller",
            "album": "Painkiller",
            "artist": "Judas Priest",
            "genre": "Heavy Metal",
            "year": 1990
        },
        {
            "song": "Got the Time",
            "album": "Persistence of Time",
            "artist": "Anthrax",
            "genre": "Trash Metal",
            "year": 1992
        },
        {
            "song": "Pull Me Under",
            "album": "Images and Words",
            "artist": "Dream Theater",
            "genre": "Progressiwe Metal",
            "year": 1992
        },
        {
            "song": "Aerials",
            "album": "Toxicity",
            "artist": "System Of A Down",
            "genre": "Trash Metal",
            "year": 2001
        },
        {
            "song": "Schism",
            "album": "Lateralus",
            "artist": "TOOL",
            "genre": "Progressiwe Rock",
            "year": 2001
        },
        {
            "song": "Tornado Of Souls",
            "album": "Rust In Peace",
            "artist": "Megadeth",
            "genre": "Trash Metal",
            "year": 1990
        },
        {
            "song": "Nothing Else Matters",
            "album": "Black Album",
            "artist": "Metallica",
            "genre": "Heavy Metal",
            "year": 1991
        },
        {
            "song": "Tears of the Dragon",
            "album": "Balls to Picasso",
            "artist": "Bruce Dickinson",
            "genre": "Heavy Metal",
            "year": 1994
        },
        {
            "song": "Fear of the Dark",
            "album": "Fear of the Dark",
            "artist": "Iron Maiden",
            "genre": "NWOBHM",
            "year": 1992
        },
        {
            "song": "Meet Your Maker",
            "album": "Foregone",
            "artist": "In Flames",
            "genre": "Trash Metal",
            "year": 2023
        },
        {
            "song": "Alma Mater",
            "album": "Wolfheart",
            "artist": "Moonspell",
            "genre": "Death Rock",
            "year": 2001
        },
        {
            "song": "The Shadow Of The Abattoir",
            "album": "In The Court Of The Dragon",
            "artist": "Trivium",
            "genre": "Trash Metal",
            "year": 2022
        },
        {
            "song": "Raining Blood",
            "album": "Reign In Blood",
            "artist": "Slayer",
            "genre": "Trash Metal",
            "year": 1986
        },
        {
            "song": "Ich will",
            "album": "Mutter",
            "artist": "Rammstein",
            "genre": "Heavy Metal",
            "year": 2001
        },
        {
            "song": "Sultan's Curse",
            "album": "Emperor of Sand",
            "artist": "Mastodon",
            "genre": "Heavy Metal",
            "year": 2012
        },
        {
            "song": "Square Hammer",
            "album": "Meliora",
            "artist": "Ghost",
            "genre": "Heavy Metal",
            "year": 2010
        },
        {
            "song": "Numb",
            "album": "Meteora",
            "artist": "LINKIN PARK",
            "genre": "Death Rock",
            "year": 2001
        },
        {
            "song": "Everytime I Die",
            "album": "Follow the Reaper",
            "artist": "Children of Bodom",
            "genre": "Death Metal",
            "year": 2000
        },
        {
            "song": "Forward Momentum",
            "album": "Atoma",
            "artist": "Dark Tranquillity",
            "genre": "Heavy Metal",
            "year": 2016
        },
        {
            "song": "Halo",
            "album": "The Blackening",
            "artist": "Machine Head",
            "genre": "Trash Metal",
            "year": 2009
        },
        {
            "song": "End of All Hope",
            "album": "Century Child",
            "artist": "Nightwish",
            "genre": "Power Metal",
            "year": 1998
        },
        {
            "song": "The Bard's Song",
            "album": "Somewhere Far Beyond",
            "artist": "Blind Guardian",
            "genre": "Power Metal",
            "year": 1998
        },
        {
            "song": "Perfect Gentleman",
            "album": "Master of the Rings",
            "artist": "Helloween",
            "genre": "Power Metal",
            "year": 1994
        },
        {
            "song": "And the Bands Played on",
            "album": "Denim and Leather",
            "artist": "Saxon",
            "genre": "Power Metal",
            "year": 1989
        },
        {
            "song": "Badlands",
            "album": "Blessing In Disguise",
            "artist": "Metal Church",
            "genre": "Trash Metal",
            "year": 1989
        }
    ]
    }"
    """




    var model: GenerativeModel
    private var chatHistory: [ModelContent] = []
    private var chat: Chat

    init() {
        let config = GenerationConfig(
            temperature: 0.9,
            topP: 1,
            topK: 1,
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
        Generate playlist in plain json output format which contains title for playlist and playlist field with array of list items contains artist, song, genre, year. We can define tracks with these words " \(text) ". Title for playlist will have 'title' key. All the json field keys should be lower case. Playlist size should be between 15 to 20 tracks. Songs should be available on Apple Music\(spotify) streaming services.
        """ //  rhythm, vocals, list of topics, list of themes and list of symbols.

        let response = try await chat.sendMessage(query)
        let responseText: String = response.text ?? ""
        var responseJson = ""
        if let text = extractJSONString(from: responseText) {
            responseJson = text.replacingOccurrences(of: "\\\"", with: "\"")
                .replacingOccurrences(of: "\n", with: "")
                .replacingOccurrences(of: "`", with: "")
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
         Generate playlist which we can define it with these words " \(text) ", playlist size must be between 20 or 35 songs. Songs should be available on Apple Music\(spotify) streaming services. Playlist should not contain dublicate songs. Json output fields' names should have same example output fields' name.
         """
        let example = GenerativeAIPrompt(input: Self.inputExample,
                                         output: Self.outputExample)
        let query = GenerativeAIPrompt(input:  input,
                                       output: "")

        let response = try await model.generateContent( example.promptInput,
                                                        example.promptOutput,
                                                        query.promptInput,
                                                        query.promptOutput)
        let responseText: String = response.text ?? ""
        var responseJson = ""
        if let text = extractJSONString(from: responseText) {
            responseJson = text.replacingOccurrences(of: "\\\"", with: "\"")
                .replacingOccurrences(of: "\n", with: "")
                .replacingOccurrences(of: "`", with: "")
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

    private func extractJSONString(from text: String) -> String? {
        var jsonString: String?
        // This pattern attempts to match simple JSON objects and arrays.
        // Note: This is a very basic approach and might not work for all JSON structures, especially nested ones.
        //let pattern = #"(\{[^{}]*\}|\[[^\[\]]*\])"#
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
