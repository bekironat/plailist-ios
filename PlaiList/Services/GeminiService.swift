//
//  GeminiService.swift
//  PlaiList
//
//  Created by Bekir AKIN on 22.02.2024.
//
import Foundation
import FirebaseAILogic

enum GenerativeAIServiceError : Error {
    case notValidData(response: String)
    case responseEmpty
    case backendConfiguration(message: String)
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
    I'm putting together a playlist for user who described it as Best heavy metal songs.
    Songs should be available on Apple Music and Spotify streaming services.
    JSON output fields' names should have same example output fields' name.
    If output JSON fields are missing set them as null. Try to maximize the variation of songs and artist.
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
            "song": "I Wanna Be Somebody",
            "album": "W.A.S.P.",
            "artist": "W.A.S.P."
        },
        {
            "song": "Painkiller",
            "album": "Painkiller",
            "artist": "Judas Priest"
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

    private static let systemInstructions = """
        You are a music DJ that can find and recommend songs for users who wants playlist for their needs and choices.
        Playlist size should be around 15 songs.
        Playlist should not contain dublicate songs with same name and artist.
    """

    var model: GenerativeModel
    private var chatHistory: [ModelContent] = []
    private var chat: Chat

    init() {

        let config = GenerationConfig(
            temperature: 2,
            topP: 0.95,
            topK: 64,
            maxOutputTokens: 8192,
           responseMIMEType: "application/json"
         )

        let ai = FirebaseAI.firebaseAI(backend: .vertexAI())
        model = ai.generativeModel(
            modelName: "gemini-2.5-flash",
            generationConfig: config,
            safetySettings: [
                SafetySetting(harmCategory: .harassment, threshold: .blockNone),
                SafetySetting(harmCategory: .hateSpeech, threshold: .blockMediumAndAbove),
                SafetySetting(harmCategory: .sexuallyExplicit, threshold: .blockMediumAndAbove),
                SafetySetting(harmCategory: .dangerousContent, threshold: .blockMediumAndAbove)
            ],
            systemInstruction: ModelContent(role: "system", parts: Self.systemInstructions)
        )
        chat = model.startChat(history: chatHistory)
    }

    func sendQuery(text: String) async throws -> GenerativePlaylistModel {
        let query = """
            I'm putting together a playlist for \(text).
            Songs should be available on Apple Music streaming services.
            JSON output fields' names should have same example output fields' name.
            If output JSON fields are missing set them as null. Try to maximize the variation of songs and artist.
        """ //  rhythm, vocals, list of topics, list of themes and list of symbols.

        let response: GenerateContentResponse
        do {
            response = try await chat.sendMessage(query)
        } catch {
            throw mapServiceError(error)
        }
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
            model.prompt = text
            return model
        } catch {
            print("Error desc: \(error)")
            throw GenerativeAIServiceError.notValidData(response: responseText)
        }
    }

    func generateContent(text: String) async throws -> GenerativePlaylistModel {

        let input = """
            I'm putting together a playlist for user who described it as \(text).
            Songs should be available on Apple Music streaming services.
            JSON output fields' names should have same example output fields' name.
            If output JSON fields are missing set them as null. Try to maximize the variation of songs and artist.
        """

        let example = GenerativeAIPrompt(input: Self.inputExample,
                                         output: Self.outputExample)
        let query = GenerativeAIPrompt(input:  input,
                                       output: "")

        let response: GenerateContentResponse
        do {
            response = try await model.generateContent(example.promptInput,
                                                       example.promptOutput,
                                                       query.promptInput,
                                                       query.promptOutput)
        } catch {
            throw mapServiceError(error)
        }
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
            let model = GenerativePlaylistModel(
                title: playlistModel.title,
                playlist: filtered,
                prompt: text
            )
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

    private func mapServiceError(_ error: Error) -> Error {
        let nsError = error as NSError
        let message = nsError.localizedDescription

        if nsError.code == 403,
           message.contains("firebasevertexai.googleapis.com"),
           message.localizedCaseInsensitiveContains("blocked") {
            return GenerativeAIServiceError.backendConfiguration(
                message: "Firebase AI Logic is not enabled for this Firebase project or API key. In Firebase console, open Firebase AI Logic, complete Get started, and ensure firebasevertexai.googleapis.com is allowed for the app's API key."
            )
        }

        return error
    }

}
