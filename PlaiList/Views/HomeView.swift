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

    @State var demoMode: Bool = false
    @State var showPromptTooltip: Bool = false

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
            .lineLimit(10)
            .disabled( demoMode || viewModel.loading)
            .padding()
            .overlay(content: {
                if showPromptTooltip {
                    ToolTipView(message: "Enter your playlist description as detailed as possible for more precision",
                                 tipDirection: .bottom){
                                showPromptTooltip = false
                        }
                        .frame(width:280, height: 120)
                        .offset(y: -180)
                }
            })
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
                        .foregroundStyle(Color.appText)
                        .padding(16)
                        .background(RoundedRectangle(cornerSize: CGSize(width: 10, height: 10))
                            .fill(Color.error))
                        .tag(message.id)
                }
            case .text:
                ChatContainerView(direction: message.origin == .system ? .left : .right) {
                        Text(message.text)
                            .font(.system(size: 13,weight: .semibold))
                            .foregroundStyle(Color.appText)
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

    fileprivate func stopDemo() {
        if demoMode {
            demoMode = false
            promptText = ""
            chat.removeAll()
            UserDefaults.standard.set(true,forKey: "DemoModeDone")
            UserDefaults.standard.synchronize()
        }
    }
    
    var body: some View {
        ZStack {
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
                if demoMode {
                    Button {
                        stopDemo()
                    }
                    label: {
                        Label("Demo Mode".localized, systemImage: "xmark")
                            .font(.headline)
                            .foregroundStyle(Color.appText)
                            .fontWeight(.bold)
                            .padding()
                            .background(Color.appPrimary)
                            .labelStyle(ReverseLabelStyle())
                    }
                }
                ScrollViewReader { proxy in
                    ScrollView {
                        VStack {
                            Spacer(minLength: 200)
                            ChatContainerView(direction: .left) {
                                Text("Tell us what do you want to listen?".localized)
                                    .font(.headline)
                                    .foregroundStyle(Color.appText)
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
        .onAppear(perform: onViewAppear)
        .onDisappear(perform: {
            stopDemo()
        })
        .navigationDestination(isPresented: $showList) {
            if let model = viewModel.playlist {
                router.route(to: .playlist(list: model))
            }
        }
        .onReceive(NotificationCenter.default.publisher(for: SpotifyManager.SpotifyConnectionNotification)) { spotifyNotification in
            check(notification: spotifyNotification)
        }
        .onReceive(NotificationCenter.default.publisher(for: OnboardingView.CompletedNotification)) { _ in

            demoMode = !UserDefaults.standard.bool(forKey: "DemoModeDone")
            if demoMode {
                startDemo()
            }
        }
        .alert(item: $alertMessage) { item in
            Alert(title: Text(item.name), message: Text(item.message), dismissButton: .cancel(Text("OK")))
        }
        .toolbar {
            ToolbarItem(placement: .navigationBarTrailing) {
                Button(action: {
                    demoMode = true
                    startDemo()
                    
                }, label: { Label("Help".localized, systemImage: "questionmark.circle") })
            }
        }
    }
}

extension HomeView {

    func onViewAppear() {
        viewModel.stopPlaying()
        let onBoardingCompleted = UserDefaults.standard.bool(forKey:"DidShowOnboarding")
        if onBoardingCompleted {
            demoMode = !UserDefaults.standard.bool(forKey: "DemoModeDone")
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
        if demoMode {
            startDemo()
        }
    }

    func check(notification: Notification) {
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

    func startDemo() {
        Task {
            showPromptTooltip = true
            try? await Task.sleep(nanoseconds: 1_000_000_000)
            let entryText = """
         I'm putting together a playlist for a summer road trip with friends. We want a mix of upbeat songs with good vibes to sing along to, but also some chill tunes for scenic drives. We're big fans of pop and classic rock, but open to some new discoveries too!
        """
            for char in entryText {
                if demoMode {
                    promptText += String(char)
                    try? await Task.sleep(nanoseconds: 35_000_000)
                }
            }
            try? await Task.sleep(nanoseconds: 3_000_000_000)
            showPromptTooltip = false
            if demoMode {
                demoRequest()
                promptText = ""
                try? await Task.sleep(nanoseconds: 15_000_000_000)
                stopDemo()
            }
        }
    }

    func demoRequest() {
        isFocused = false
        chat.append(ChatMessage(origin: .user, type: .text, text: promptText))
        viewModel.loading = true
        Task {
            let json = """
        {
            "title": "Summer Road Trip Tunes",
            "playlist": [
                {
                    "song": "Sweet Caroline",
                    "album": "Neil Diamond's Greatest Hits",
                    "artist": "Neil Diamond"
                },
                {
                    "song": "Livin' on a Prayer",
                    "album": "Slippery When Wet",
                    "artist": "Bon Jovi"
                },
                {
                    "song": "Take On Me",
                    "album": "Hunting High and Low",
                    "artist": "a-ha"
                },
                {
                    "song": "Walking on Sunshine",
                    "album": "Walking on Sunshine",
                    "artist": "Katrina & The Waves"
                },
                {
                    "song": "California Dreamin'",
                    "album": "Evergreen",
                    "artist": "The Mamas & the Papas"
                },
                {
                    "song": "Can't Stop the Feeling!",
                    "album": "Trolls",
                    "artist": "Justin Timberlake"
                },
                {
                    "song": "Happy",
                    "album": "Despicable Me 2",
                    "artist": "Pharrell Williams"
                },
                {
                    "song": "Don't Stop Me Now",
                    "album": "Jazz",
                    "artist": "Queen"
                },
                {
                    "song": "Good Riddance (Time of Your Life)",
                    "album": "Dookie",
                    "artist": "Green Day"
                },
                {
                    "song": "The Scientist",
                    "album": "A Rush of Blood to the Head",
                    "artist": "Coldplay"
                },
                {
                    "song": "Roar",
                    "album": "Prism",
                    "artist": "Katy Perry"
                }
            ]
        }
        """
            guard let data = json.data(using: .utf8) else { throw GenerativeAIServiceError.responseEmpty }
            do {
                let results = try JSONDecoder().decode(GenerativePlaylistModel.self, from: data)
                try await Task.sleep(nanoseconds: 2_500_000_000)
                if demoMode {
                    viewModel.generativeResult = results
                    chat.append(ChatMessage(origin: .system, type: .result, result: results))
                }
                viewModel.loading = false
            }
            catch {
                viewModel.loading = false
            }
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
                    case .promptBlocked(_):
                        errorText = "AI thinks that The playlist you asked for has harmful content.".localized
                    case .unsupportedUserLocation:
                        errorText = "Your location is not available for AI services.".localized
                    case .internalError(_):
                        errorText = "AI Service is no available at the moment.".localized
                    case .invalidAPIKey:
                        errorText = "AI Service is no longer available.".localized
                    case .responseStoppedEarly(_, _):
                        errorText = "AI Service stopped for safety reasons.".localized
                    case .promptImageContentError(_):
                        errorText = "AI Service stopped for image content error".localized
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

