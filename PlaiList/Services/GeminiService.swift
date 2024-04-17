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

protocol GenerativeAIService {
    func sendQuery(text: String) async throws -> GenerativePlaylistModel
}

class GeminiService: GenerativeAIService {

    var model: GenerativeModel
    private var chatHistory: [ModelContent] = []
    private var chat: Chat

    init() {
        let config = GenerationConfig(
            temperature: 0.9,
            topP: 1,
            topK: 1,
            maxOutputTokens: 2048
        )
        // Don't check your API key into source control!

        guard let apiKey = Bundle.main.infoDictionary?["GEMINI_API_KEY"] as? String else {
            fatalError("Add `GEMINI_API_KEY` as an Environment Variable in your app's scheme.")
        }

        model = GenerativeModel(
            name: "gemini-1.0-pro",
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
        let query = """
        Generate playlist in plain json output format which contains title for playlist and playlist field with array of list items contains artist, song, genre, year. We can define tracks with these words " \(text) ". Title for playlist will have 'title' key. All the json field keys should be lower case. Playlist size should be between 15 to 20 tracks. Songs should be available on Apple Music and Spotify streaming services. 
        """ //  rhythm, vocals, list of topics, list of themes and list of symbols.

        let response = try await chat.sendMessage(query)
        let responseText: String = response.text ?? ""
        /*var responseText: String = response.text?.replacingOccurrences(of: "\\\"", with: "\"")
         .replacingOccurrences(of: "\n", with: "")
         .replacingOccurrences(of: "`", with: "") ?? ""
         if let range = responseText.range(of: "json") {
         responseText = String(responseText[range.upperBound..<responseText.endIndex])
         }*/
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
            chatHistory.append(ModelContent(role: "user", parts: text))
            chatHistory.append(ModelContent(role: "model", parts: responseText))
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
