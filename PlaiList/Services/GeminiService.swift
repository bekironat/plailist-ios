//
//  GeminiService.swift
//  PlaiList
//
//  Created by Bekir AKIN on 22.02.2024.
//

import GoogleGenerativeAI
import FirebaseDatabase

enum GenerativeAIServiceError : Error {
    case notValidData(response: String, parseError: Error )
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
        let query = "Generate playlist in plain json output format which contains title for playlist and  playlist field with array of list items contains artist, song, genre, year, rhythm, vocals, list of topics, list of themes and list of symbols. Playlist will be about \(text)."

        let response = try await chat.sendMessage(query)
        var responseText: String = response.text?.replacingOccurrences(of: "\\\"", with: "\"")
            .replacingOccurrences(of: "\n", with: "")
            .replacingOccurrences(of: "`", with: "") ?? ""
        if let range = responseText.range(of: "json") {
            responseText = String(responseText[range.upperBound..<responseText.endIndex])
        }
        print("Gemini response: \(responseText)")

        guard let data = responseText.data(using: .utf8), !responseText.isEmpty else { throw GenerativeAIServiceError.responseEmpty }
        do {
            let model = try JSONDecoder().decode(GenerativePlaylistModel.self, from: data)
            chatHistory.append(ModelContent(role: "user", parts: text))
            chatHistory.append(ModelContent(role: "model", parts: responseText))
            return model
        } catch {
            throw GenerativeAIServiceError.notValidData(response: responseText, parseError: error)
        }

    }

}
