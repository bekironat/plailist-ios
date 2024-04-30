//
//  ContentView.swift
//  PlaiList
//
//  Created by Bekir AKIN on 15.02.2024.
//

import SwiftUI
import GoogleGenerativeAI
import AppTrackingTransparency

struct HomeView: View {
    @State var promptText: String = ""
    @State var showList = false

    @Environment(\.router) var router
    @Environment(\.geminiService) var gemini
    @EnvironmentObject var viewModel: ViewModel
    @FocusState var isFocused: Bool
    @State var alertMessage: AlertMessage?

    @State var chat: [ChatMessage] = []

    fileprivate func chatPrompt() -> some View {
        return HStack {
            TextField("",
                      text: $promptText,
                      prompt: Text("Write something like \"Road trip rock songs\"".localized).foregroundColor(.appSecondary),
                      axis: .vertical)
            .focused($isFocused)
            .font(.callout)
            .foregroundStyle(.appPrimary)
            .multilineTextAlignment(.leading)
            .lineLimit(6)
            .disabled(viewModel.loading)
            .padding()
            .onSubmit {
                requestPlaylist()
            }
            Spacer()
            Button(action: {
                requestPlaylist()
            }, label: {
                ZStack {
                    Image(systemName: "paperplane.fill")
                        .tint(.white)
                        .frame(width: 30, height: 30)
                    if viewModel.loading {
                        ProgressView()
                            .tint(.white)
                            .padding(4)
                    }
                }
            })
            .padding(4)
            .disabled(viewModel.loading)
            .background(Circle().fill(Color.appPrimary))
            .padding(8)
        }
        .background {
            RoundedRectangle(cornerSize: CGSize(width: 20, height: 30))
                .fill(Color.promptBackground)
        }
        .padding()
    }

    @ViewBuilder fileprivate func chatScreen() -> some View {
        ForEach(chat, id: \.id) { message in
            switch(message.type) {
            case .error:
                ChatContainerView(direction: .left) {
                    Text(message.text)
                        .font(.system(size: 13,weight: .semibold))
                        .foregroundStyle(.white)
                        .padding(16)
                        .background(RoundedRectangle(cornerSize: CGSize(width: 10, height: 10))
                            .fill(Color.error))
                        .tag(message.id)
                }
            case .text:
                ChatContainerView(direction: message.origin == .system ? .left : .right) {
                        Text(message.text)
                            .font(.system(size: 13,weight: .semibold))
                            .foregroundStyle(.white)
                            .padding()
                            .tag(message.id)
                }
            case .result:
                if let playlist = message.result {
                    ChatContainerView(direction: .left) {
                        PlaylistPreviewView(result: playlist, showPlaylist: $showList)
                            .tag(message.id)
                    }
                }
            }
        }
    }

    var body: some View {
        ZStack {
            Color.background.ignoresSafeArea()
            VStack(spacing: 0) {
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
                .padding()
                Spacer()
            }

            VStack {
                ScrollViewReader { proxy in
                    ScrollView {
                        VStack {
                            Spacer(minLength: 200)
                            ChatContainerView(direction: .left) {
                                Text("Tell us what do you want to listen?".localized)
                                    .font(.headline)
                                    .foregroundStyle(.text)
                                    .fontWeight(.bold)
                                    .padding()
                            }
                            chatScreen()
                        }
                        .padding(.horizontal, 16)
                    }
                    .scrollDismissesKeyboard(.immediately)
                    .onChange(of: chat.last) { message in
                        guard let message else { return }
                        proxy.scrollTo(message.id)
                    }
                }
                chatPrompt()
            }
        }
        .onAppear(perform: {
            viewModel.stopPlaying()
            Task {
                let status = ATTrackingManager.trackingAuthorizationStatus
                if status == .notDetermined {
                    let _ = await ATTrackingManager.requestTrackingAuthorization()
                }
            }
            Task {
                let center = UNUserNotificationCenter.current()
                let status = await center.notificationSettings().authorizationStatus
                if ATTrackingManager.trackingAuthorizationStatus != .notDetermined && status == .notDetermined {
                    let authOptions: UNAuthorizationOptions = [.alert, .badge, .sound]
                    do {
                        let _ = try await center.requestAuthorization(options: authOptions)
                    } catch {
                        print(error)
                    }
                }
            }
        })
        .navigationDestination(isPresented: $showList) {
            if let model = viewModel.playlist {
                router.route(to: .playlist(list: model))
            }
        }
        .onReceive(NotificationCenter.default.publisher(for: SpotifyManager.SpotifyConnectionNotification)) { notification in
            guard let state = notification.object as? SpotifyConnectionStatus else { return }
            switch state {
            case .connected:
                if let results = viewModel.generativeResult, !self.showList {
                    Task {
                        await viewModel.searchAndGenerateList(provider: .spotify, result: results)
                        showList = true
                    }
                }
            case .disconnected(let errorMessage):
                alertMessage = AlertMessage(name: "Spotify Connection Error", message: errorMessage ?? "Spotify app connection can not be verified")
            }
        }
        .alert(item: $alertMessage) { item in
            Alert(title: Text(item.name), message: Text(item.message), dismissButton: .cancel(Text("OK")))
        }
    }

    func requestPlaylist() {
        isFocused = false
        chat.append(ChatMessage(origin: .user, type: .text, text: promptText))
        Task {
            do {
                viewModel.loading = true
                let results = try await gemini.generateContent(text: promptText)
                viewModel.generativeResult = results
                chat.append(ChatMessage(origin: .system, type: .result, result: results))
                FirebaseAnalytics.sendGenerative(result: results)
                viewModel.loading = false
            } catch {
                viewModel.loading = false
                var errorText = ""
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
                FirebaseAnalytics.sendError(text: errorText, for: promptText)
                chat.append(ChatMessage(origin: .system, type: .error, text: errorText))
                print(error)
            }
        }
    }

}

#Preview {
    HomeView()
        .environmentObject(ViewModel())
}

