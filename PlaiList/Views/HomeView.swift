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
    @EnvironmentObject var viewModel: ViewModel
    @State var loading: Bool = false
    @State var errorText: String?
    @FocusState var isFocused: Bool
    var body: some View {

        ZStack {
            Color.background.ignoresSafeArea()
            VStack {
                Text("PLAIList")
                    .font(/*@START_MENU_TOKEN@*/.title/*@END_MENU_TOKEN@*/)
                    .fontWeight(.bold)
                    .foregroundStyle(.appPrimary)
                    .padding(.top,48)
                ZStack {
                    Image("logo")
                        .resizable()
                        .frame(width: 200, height: 200)
                        .clipShape(RoundedRectangle(cornerRadius: 20))
                        .blur(radius: 8)
                    Color.background
                        .frame(width: 180, height: 180)
                        .clipShape(RoundedRectangle(cornerRadius: 20))
                        .opacity(0.6)
                        .blur(radius: 8)
                    Image("logo")
                        .resizable()
                        .frame(width: 160, height: 160)
                        .clipShape(RoundedRectangle(cornerRadius: 20))
                        .opacity(0.6)
                }
                .padding(.top, 16)

                Text("Tell us what do you want to listen?".localized)
                    .font(.headline)
                    .foregroundStyle(.text)
                    .fontWeight(.bold)
                    .padding(.top, 16)
                HStack {
                    TextField("", text: $promptText,
                              prompt: Text("Write something like \"Road trip rock songs\"".localized)
                                            .foregroundColor(.icon),
                              axis: .vertical)
                    .focused($isFocused)
                    .font(.callout)
                    .foregroundStyle(.appPrimary)
                    .multilineTextAlignment(.leading)
                    .lineLimit(6)
                    .disabled(loading)
                    .padding()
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
                    .padding( 8)
                }
                .background {
                    RoundedRectangle(cornerSize: CGSize(width: 20, height: 30))
                        .fill(Color.promptBackground)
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
            .padding()
            if loading {
                LoadingView()
            }
        }
        .navigationDestination(isPresented: $showList, destination: {
            if let results {
                router.route(to: .preview(results: results))
            }
        })
        .onAppear(perform: {
            viewModel.stopPlaying()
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
                        errorText = "AI Service response is not valid. \(response)".localized
                    case .responseEmpty:
                        errorText = "Service did not return anything in timely manner.".localized
                    }
                }
                if let err = error as? GenerateContentError {
                    switch err {
                    case .promptBlocked(let response):
                        errorText = "AI thinks that The playlist you asked for has harmful content.".localized
                    case .unsupportedUserLocation:
                        errorText = "Your location is not available for AI services.".localized
                    case .internalError(let underlyingError):
                        errorText = "AI Service is no available at the moment.".localized
                    case .invalidAPIKey:
                        errorText = "AI Service is no longer available.".localized
                    case .responseStoppedEarly(let reason, let response):
                        errorText = "AI Service stopped for safety reasons.".localized
                    }
                }
                print(error)
            }
        }
    }

}

#Preview {
    HomeView()
        .environmentObject(ViewModel())
}

