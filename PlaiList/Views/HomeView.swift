//
//  ContentView.swift
//  PlaiList
//
//  Created by Bekir AKIN on 15.02.2024.
//

import SwiftUI
import GoogleGenerativeAI

struct HomeView: View {
    @State var promptText: String = ""
    @State var results: GenerativePlaylistModel?
    @State var showList = false
    @Environment(\.router) var router
    @Environment(\.geminiService) var gemini
    @State var loading: Bool = false
    @State var errorText: String?
    @FocusState var isFocused: Bool
    var body: some View {

        ZStack {
            VStack {
                ZStack {
                    Image("logo")
                        .resizable()
                        .frame(width: 220, height: 220)
                        .clipShape(RoundedRectangle(cornerRadius: 20))
                        .blur(radius: 8)
                    Color.logoBackground
                        .frame(width: 200, height: 200)
                        .clipShape(RoundedRectangle(cornerRadius: 20))
                        .opacity(0.6)
                        .blur(radius: 8)
                    Image("logo")
                        .resizable()
                        .frame(width: 160, height: 160)
                        .clipShape(RoundedRectangle(cornerRadius: 20))
                        .opacity(0.6)
                }
                .padding(.top, 64)
                Text("Welcome to Plailist")
                    .font(.title)
                    .foregroundStyle(.text)
                    .fontWeight(.bold)
                    .padding(.top, 16)
                Text("What do you want to listen?")
                    .font(.headline)
                    .foregroundStyle(.text)
                HStack {
                    TextField("", text: $promptText,
                              prompt: Text("Write something like \"Road trip rock songs\"")
                                            .foregroundColor(.icon),
                              axis: .vertical)
                    .focused($isFocused)
                    .font(.callout)
                    .foregroundStyle(.appPrimary)
                    .multilineTextAlignment(.leading)
                    .lineLimit(6)
                    .disabled(loading)
                    .padding()
                    .background {
                        RoundedRectangle(cornerSize: CGSize(width: 20, height: 30))
                            .fill(Color.promptBackground)
                    }
                    .onSubmit {
                        requestPlaylist()
                    }
                    Spacer()
                    Button(action: {
                        requestPlaylist()
                    }, label: {
                        Image(systemName: "paperplane.fill")
                            .tint(.white)
                            .frame(width: 30, height: 30)
                    })
                    .padding(4)
                    .disabled(loading)
                    .background(Circle().fill(Color.appPrimary))
                }
                .padding()
                if errorText != nil {
                    ScrollView{
                        Text(errorText ?? "")
                            .font(.system(size: 13,weight: .semibold))
                            .foregroundStyle(.white)
                            .padding(16)
                            .background(RoundedRectangle(cornerSize: CGSize(width: 10, height: 10))
                                .fill(Color.error))
                    }
                }
                Spacer()
            }
            if loading {
                LoadingView()
            }
        }
        .ignoresSafeArea()
        .padding()
        .navigationDestination(isPresented: $showList, destination: {
            if let results {
                router.route(to: .preview(results: results))
            }
        })
    }
    
    func requestPlaylist() {
        isFocused = false
        errorText = nil
        Task {
            do {
                self.loading = true
                self.results = try await gemini.sendQuery(text: promptText)
                self.loading = false
                self.showList = true
            } catch {
                self.loading = false
                if let err = error as? GenerativeAIServiceError {
                    switch err {
                    case .notValidData(let response):
                        errorText = "AI Service response is not valid. \(response)"
                    case .responseEmpty:
                        errorText = "Service did not return anything in timely manner."
                    }
                }
                if let err = error as? GenerateContentError {
                    switch err {
                    case .promptBlocked(let response):
                        errorText = "AI thinks that The playlist you asked for has harmful content."
                    case .unsupportedUserLocation:
                        errorText = "Your location is not available for AI services."
                    case .internalError(let underlyingError):
                        errorText = "AI Service is no available at the moment."
                    case .invalidAPIKey:
                        errorText = "AI Service is no longer available."
                    case .responseStoppedEarly(let reason, let response):
                        errorText = "AI Service stopped for safety reasons."
                    }
                }
                print(error)
            }
        }
    }

}

#Preview {
    HomeView()
}

