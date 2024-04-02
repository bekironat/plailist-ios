//
//  OnboardingView.swift
//  PlaiList
//
//  Created by Bekir AKIN on 21.03.2024.
//

import SwiftUI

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

    var image: String {
        "Screen \(rawValue)"
    }

    var title: String {
        switch self {
        case .screen1:
            return "Spark Your Inspiration"
        case .screen2:
            return "Powered by Gemini"
        case .screen3:
            return "Seamless Music Experience"
        case .screen4:
           return "Save Your Favorites"
        }

    }

    var text: String {
        switch self {
        case .screen1:
            return "Stuck in a musical rut? Get inspired! Tell us what you're feeling, and we'll craft the perfect playlist to match your mood."
        case .screen2:
            return "Our AI engine, Gemini, analyzes your prompts to find the ideal songs. Whether it's a chill coffee shop vibe or a high-energy workout mix, Gemini's got you covered."
        case .screen3:
            return "Love the playlist? Play it directly on Spotify or Apple Music! We seamlessly convert your Gemini-generated playlist to your preferred platform."
        case .screen4:
           return "Found the perfect song? Save it straight to your Spotify or Apple Music library! Never lose track of your musical gems again."
        }
    }
}

struct OnboardingView: View {
    @Binding var show: Bool
    @State private var selectedTab: TabScreen = .screen1
    @State private var index = 0
    private let screens: [TabScreen] = TabScreen.allCases

    var body: some View {
        GeometryReader { proxy in
            ZStack(alignment: .center){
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
                    TabView(selection: $selectedTab){
                        ForEach(screens, id: \.hashValue) { screen in
                            OnboardingScreenView(onboarding: screen)
                                .tag(screen)
                        }
                    }
                    .tabViewStyle(.page)
                    .padding(0)
                    .ignoresSafeArea()

                    VStack(alignment: .trailing) {
                        Button {
                            gotoHome()
                        } label: {
                            Text("Skip".localized)
                                .foregroundStyle(.white)
                                .font(.callout)
                                .fontWeight(.semibold)
                                .padding(8)
                                .background(Capsule(style: .circular))
                        }
                        .padding(.vertical, 8)
                        .padding(.horizontal, 0)
                        Spacer()
                        if selectedTab != .screen4 {
                            Button {
                                if index == screens.endIndex {
                                    gotoHome()
                                } else {
                                    selectedTab = screens[index + 1]
                                }
                            } label: {
                                Label("Next".localized, systemImage: "chevron.forward.2")
                                    .font(.callout)
                                    .fontWeight(.semibold)
                                    .foregroundStyle(.white)
                                    .padding(8)
                                    .background(Capsule(style: .circular))
                                    .labelStyle(ReverseLabelStyle())
                            }
                            .padding(.horizontal, 0)
                        }
                    }
                    .onChange(of: selectedTab, perform: { _ in
                        guard let current = screens.firstIndex(of: selectedTab) else { return }
                        index = current
                    })
                    .padding(36)
                }
            }
        }
        .padding(0)
        .ignoresSafeArea()
    }

    func gotoHome() {
        show = false
    }
}

#Preview {
    OnboardingView(show: .constant(true))
}
