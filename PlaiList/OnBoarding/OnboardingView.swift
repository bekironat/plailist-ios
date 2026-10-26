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
    case screen2, screen3, screen4, screen5

    var badge: String {
        switch self {
        case .screen1:
            return "STEP 1 • 7-DIMENSION DJ STUDIO"
        case .screen2:
            return "STEP 2 • TEMPO, RHYTHM & VARIANCE"
        case .screen3:
            return "STEP 3 • ON-DEVICE APPLE INTELLIGENCE"
        case .screen4:
            return "STEP 4 • LIVE CHARTS & REAL PLAYLISTS"
        case .screen5:
            return "STEP 5 • SAVED MIXES & FRESH DROPS"
        }
    }

    var icon: String {
        switch self {
        case .screen1:
            return "slider.horizontal.3"
        case .screen2:
            return "metronome.fill"
        case .screen3:
            return "sparkles"
        case .screen4:
            return "play.square.stack.fill"
        case .screen5:
            return "bell.badge.waveform.fill"
        }
    }

    var title: String {
        switch self {
        case .screen1:
            return "Dial In Your Vibe, Skip the Typing"
        case .screen2:
            return "Control BPM, Groove & Discovery Depth"
        case .screen3:
            return "Synthesized Privately by Apple Intelligence"
        case .screen4:
            return "Grounded in Live Trends, Ready to Play"
        case .screen5:
            return "Build Your Mix Library & Stay Updated"
        }
    }

    var text: String {
        switch self {
        case .screen1:
            return "No chat boxes or typing needed. Tap a Quick Vibe preset or mix your Mood, Genre, and dynamically filtered Subgenres right from the Studio dashboard."
        case .screen2:
            return "Set your Tempo range (60–180 BPM), pick a Rhythm style and Lyrics Theme, then slide Discovery Variance from Chart Hits (0%) to Deep Cuts (100%)."
        case .screen3:
            return "PlaiList automatically crafts a rich DJ prompt from your choices and runs Apple's on-device Foundation Model to curate a cohesive 15-track sequence."
        case .screen4:
            return "Our agent fetches live Apple Music charts, new releases, and YouTube Trending Music—then builds a real playable playlist on Apple Music or YouTube in one tap."
        case .screen5:
            return "Save your favorite mixes to your Library to replay or export anytime, and enable notifications to catch new preset vibes and weekly trending drops."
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

    private let obsidianBg = Color(red: 0.075, green: 0.075, blue: 0.082)
    private let cardSurface = Color(red: 0.11, green: 0.11, blue: 0.118)
    private let accentCrimson = Color(red: 0.98, green: 0.141, blue: 0.235)
    private let accentViolet = Color(red: 0.541, green: 0.310, blue: 1.0)
    private let accentCyan = Color(red: 0.0, green: 0.859, blue: 0.914)

    var isLastScreen: Bool {
        index == screens.count - 1
    }

    var body: some View {
        ZStack {
            obsidianBg.ignoresSafeArea()

            // Ambient Studio Glow
            GeometryReader { proxy in
                Circle()
                    .fill(
                        RadialGradient(
                            colors: [
                                accentCrimson.opacity(0.22),
                                accentViolet.opacity(0.08),
                                .clear,
                            ],
                            center: .center,
                            startRadius: 10,
                            endRadius: 260
                        )
                    )
                    .frame(width: 480, height: 480)
                    .offset(x: -80, y: -120)

                Circle()
                    .fill(
                        RadialGradient(
                            colors: [
                                accentCyan.opacity(0.12),
                                accentViolet.opacity(0.10),
                                .clear,
                            ],
                            center: .center,
                            startRadius: 10,
                            endRadius: 240
                        )
                    )
                    .frame(width: 420, height: 420)
                    .offset(x: proxy.size.width - 220, y: proxy.size.height - 320)
            }
            .ignoresSafeArea()

            VStack(spacing: 0) {
                // Top Header Bar
                HStack {
                    HStack(spacing: 8) {
                        Image(systemName: "waveform.badge.magnifyingglass")
                            .font(.system(size: 18, weight: .bold))
                            .foregroundStyle(accentCrimson)
                        Text("PLAIList")
                            .font(.system(size: 19, weight: .black))
                            .tracking(-0.4)
                            .foregroundStyle(.white)
                        Text("STUDIO v2")
                            .font(.system(size: 10, weight: .heavy))
                            .tracking(0.8)
                            .foregroundStyle(accentCyan)
                            .padding(.horizontal, 7)
                            .padding(.vertical, 3)
                            .background(
                                Capsule(style: .continuous)
                                    .fill(accentCyan.opacity(0.14))
                            )
                    }

                    Spacer()

                    if !isLastScreen {
                        Button {
                            gotoHome()
                        } label: {
                            Text("Skip".localized)
                                .font(.system(size: 14, weight: .semibold))
                                .foregroundStyle(.white.opacity(0.65))
                                .padding(.horizontal, 12)
                                .padding(.vertical, 6)
                                .background(
                                    Capsule(style: .continuous)
                                        .fill(Color.white.opacity(0.08))
                                )
                        }
                    }
                }
                .padding(.horizontal, 24)
                .padding(.top, 12)
                .padding(.bottom, 4)

                // Paged Interactive Feature Cards
                TabView(selection: $selectedTab) {
                    ForEach(screens, id: \.rawValue) { screen in
                        OnboardingScreenView(onboarding: screen)
                            .tag(screen)
                    }
                }
                .tabViewStyle(.page(indexDisplayMode: .never))
                .onChange(of: selectedTab) { newValue in
                    if let current = screens.firstIndex(of: newValue) {
                        withAnimation(.spring(response: 0.35, dampingFraction: 0.8)) {
                            index = current
                        }
                    }
                }

                // Bottom Controls: Animated Page Dots + Primary CTA
                VStack(spacing: 18) {
                    HStack(spacing: 8) {
                        ForEach(0..<screens.count, id: \.self) { dotIndex in
                            Capsule(style: .continuous)
                                .fill(dotIndex == index ? accentCrimson : Color.white.opacity(0.2))
                                .frame(width: dotIndex == index ? 26 : 8, height: 8)
                                .animation(.spring(response: 0.3, dampingFraction: 0.75), value: index)
                                .onTapGesture {
                                    withAnimation {
                                        selectedTab = screens[dotIndex]
                                    }
                                }
                        }
                    }

                    Button {
                        if isLastScreen {
                            gotoHome()
                        } else {
                            withAnimation(.spring(response: 0.35, dampingFraction: 0.82)) {
                                selectedTab = screens[index + 1]
                            }
                        }
                    } label: {
                        HStack(spacing: 10) {
                            Text(isLastScreen ? "Start Mixing in Studio" : "Continue")
                                .font(.system(size: 17, weight: .bold))
                                .foregroundStyle(.white)

                            Image(systemName: isLastScreen ? "sparkles" : "arrow.right")
                                .font(.system(size: 15, weight: .bold))
                                .foregroundStyle(.white)
                        }
                        .frame(maxWidth: .infinity)
                        .frame(height: 56)
                        .background(
                            RoundedRectangle(cornerRadius: 16, style: .continuous)
                                .fill(
                                    LinearGradient(
                                        colors: [
                                            accentCrimson,
                                            Color(red: 0.88, green: 0.09, blue: 0.28),
                                        ],
                                        startPoint: .topLeading,
                                        endPoint: .bottomTrailing
                                    )
                                )
                                .shadow(color: accentCrimson.opacity(0.4), radius: 16, x: 0, y: 6)
                        )
                    }
                }
                .padding(.horizontal, 24)
                .padding(.bottom, 28)
            }
        }
        .preferredColorScheme(.dark)
        .onDisappear {
            NotificationCenter.default.post(name: Self.CompletedNotification, object: nil)
        }
    }

    func gotoHome() {
        if requestedNotificationPermission {
            UserDefaults.standard.set(true, forKey: "DidShowOnboardingV2")
            UserDefaults.standard.synchronize()
            show = false
        } else {
            requestedNotificationPermission = true
            Task {
                let authOptions: UNAuthorizationOptions = [.alert, .badge, .sound]
                do {
                    let _ = try await UNUserNotificationCenter.current().requestAuthorization(
                        options: authOptions)
                } catch {
                    print(error)
                }
                UserDefaults.standard.set(true, forKey: "DidShowOnboardingV2")
                UserDefaults.standard.synchronize()
                self.show = false
            }
        }
    }
}

#Preview {
    OnboardingView(show: .constant(true))
}
