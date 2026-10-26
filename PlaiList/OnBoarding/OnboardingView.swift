//
//  OnboardingView.swift
//  PlaiList
//
//  Created by Bekir AKIN on 21.03.2024.
//

import SwiftUI
import UserNotifications

struct ReverseLabelStyle: LabelStyle {
    func makeBody(configuration: Configuration) -> some View {
        HStack {
            configuration.title
            configuration.icon
        }
    }
}

enum TabScreen: Int, CaseIterable {
    case screen1 = 1
    case screen2, screen3, screen4
    case screen5

    var image: String {
        "Screen \(rawValue)"
    }

    var title: String {
        switch self {
        case .screen1:
            return "Welcome to PlaiList Studio"
        case .screen2:
            return "On-Device Apple Intelligence"
        case .screen3:
            return "Grounded in Live Trends"
        case .screen4:
            return "Play on Apple Music & YouTube"
        case .screen5:
            return "Stay Tuned for Fresh Beats!"
        }
    }

    var text: String {
        switch self {
        case .screen1:
            return "No typing required. Dial in your Mood, Genre, Subgenre, Tempo, Rhythm, Lyrics Theme, and Discovery Variance on our tactile DJ Studio mixer."
        case .screen2:
            return "Powered privately by on-device Apple Intelligence. Your musical parameters are synthesized into a tailored 15-track sequence right on your iPhone."
        case .screen3:
            return "Every mix is grounded in real-time Apple Music charts, iTunes new releases, and YouTube Trending Music so you discover fresh hits alongside timeless cuts."
        case .screen4:
            return "Convert any generated mix into a playable Apple Music or YouTube playlist with one tap, and save your favorite mixes to your personal library."
        case .screen5:
            return "Enable push notifications to get alerts about new preset vibes and trending music drops tailored just for you."
        }
    }
}

struct OnboardingView: View {
    static let CompletedNotification = Notification.Name("OnboardingCompleted")
    @Binding var show: Bool
    @State private var selectedTab: TabScreen = .screen1
    @State private var index = 0
    @State private var requestedNotificationPermission = false
    private let screens: [TabScreen] = TabScreen.allCases

    var isLastScreen: Bool {
        index == 4
    }

    var body: some View {
        GeometryReader { proxy in
            ZStack(alignment: .center) {
                VStack {
                    Image("logo")
                        .resizable()
                        .scaledToFill()
                        .clipped()
                        .padding(0)
                        .blendMode(.darken)
                        .blur(radius: 10)
                        .frame(width: proxy.size.width + 40, height: proxy.size.height + 40)
                }
                .frame(width: proxy.size.width, height: proxy.size.height)

                ZStack(alignment: .topTrailing) {
                    TabView(selection: $selectedTab) {
                        ForEach(screens, id: \.hashValue) { screen in
                            OnboardingScreenView(onboarding: screen)
                                .tag(screen)
                        }
                    }
                    .tabViewStyle(.page)
                    .padding(0)
                    .ignoresSafeArea()

                    VStack(alignment: .trailing) {
                        Spacer()
                        Button {
                            if isLastScreen {
                                gotoHome()
                            } else {
                                selectedTab = screens[index + 1]
                            }
                        } label: {
                            Text(isLastScreen ? "Done".localized : "Next".localized)
                                .font(.callout)
                                .fontWeight(.semibold)
                                .foregroundStyle(.white)
                                .padding(.horizontal, 18)
                                .padding(.vertical, 10)
                                .background(
                                    Capsule(style: .circular)
                                        .fill(Color(red: 0.98, green: 0.141, blue: 0.235))
                                )
                        }
                        .padding(.horizontal, 0)
                    }
                    .onChange(of: selectedTab) { _ in
                        guard let current = screens.firstIndex(of: selectedTab) else { return }
                        index = current
                    }
                    .padding(36)
                }
            }
        }
        .padding(0)
        .ignoresSafeArea()
        .onDisappear {
            NotificationCenter.default.post(name: Self.CompletedNotification, object: nil)
        }
    }

    func gotoHome() {
        if requestedNotificationPermission {
            UserDefaults.standard.set(true, forKey: "DidShowOnboarding")
            UserDefaults.standard.synchronize()
            show = false
        } else {
            Task {
                let authOptions: UNAuthorizationOptions = [.alert, .badge, .sound]
                do {
                    let _ = try await UNUserNotificationCenter.current().requestAuthorization(options: authOptions)
                } catch {
                    print(error)
                }
                UserDefaults.standard.set(true, forKey: "DidShowOnboarding")
                UserDefaults.standard.synchronize()
                self.show = false
            }
        }
    }
}

#Preview {
    OnboardingView(show: .constant(true))
}
