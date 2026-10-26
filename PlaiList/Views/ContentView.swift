//
//  ContentView.swift
//  PlaiList
//
//  Created by Bekir AKIN on 23.02.2024.
//

import AppTrackingTransparency
import SwiftUI

struct ContentView: View {
    @State var path = NavigationPath()
    @State var showOnboarding = false
    @Environment(\.router) var router

    @StateObject var viewModel = ViewModel()

    private let accentCrimson = Color(red: 0.98, green: 0.141, blue: 0.235)
    private let obsidianBg = Color(red: 0.075, green: 0.075, blue: 0.082)

    @ViewBuilder private var miniPlayer: some View {
        MiniPlayer()
            .environmentObject(viewModel)
    }

    var body: some View {
        ZStack(alignment: .bottom) {
            TabView {
                NavigationStack(path: $path) {
                    HomeView()
                        .navigationBarTitleDisplayMode(.inline)
                        .onAppear {
                            viewModel.stopPlaying()
                        }
                }
                .environmentObject(viewModel)
                .tabItem {
                    Label("Studio", systemImage: "slider.horizontal.3")
                }
                .tag("Studio")
                .toolbarBackground(obsidianBg, for: .tabBar)

                NavigationStack {
                    SavedPromptsView()
                        .navigationTitle("Saved Mixes")
                        .navigationBarTitleDisplayMode(.large)
                }
                .environmentObject(viewModel)
                .tabItem {
                    Label("Library", systemImage: "music.note.list")
                }
                .tag("Library")
                .toolbarBackground(obsidianBg, for: .tabBar)
            }
            .tint(accentCrimson)
            .preferredColorScheme(.dark)

            if viewModel.showMiniPlayer {
                miniPlayer
                    .frame(height: 56)
                    .padding(.bottom, 52)
            }
        }
        .fullScreenCover(
            isPresented: $showOnboarding,
            content: {
                OnboardingView(show: $showOnboarding)
            }
        )
        .sheet(
            isPresented: $viewModel.showPlayer,
            content: {
                if let song = viewModel.selected, let playlist = viewModel.playlist {
                    router.route(to: .player(list: playlist, playing: song))
                        .environmentObject(viewModel)
                }
            }
        )
        .onAppear {
            showOnboarding = !UserDefaults.standard.bool(forKey: "DidShowOnboardingV2")
            viewModel.showMiniPlayer = false
            requestTrackingPermission()
        }
    }

    @MainActor
    func requestTrackingPermission() {
        DispatchQueue.main.asyncAfter(
            deadline: .now() + 1.0,
            execute: {
                ATTrackingManager.requestTrackingAuthorization(completionHandler: { _ in
                })
            })
    }
}

#Preview {
    ContentView()
}
