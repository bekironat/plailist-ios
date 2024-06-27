//
//  ContentView.swift
//  PlaiList
//
//  Created by Bekir AKIN on 23.02.2024.
//

import SwiftUI
import AppTrackingTransparency

struct ContentView: View {
    @State var path = NavigationPath()
    @State var showOnboarding = false
    @Environment(\.router) var router

    @StateObject var viewModel = ViewModel()

    @ViewBuilder private var miniPlayer: some View {
        MiniPlayer()
            .environmentObject(viewModel)
    }

    var body: some View {
        ZStack(alignment: .bottom) {
            TabView {
                NavigationStack(path: $path) {
                    HomeView()
                        .navigationTitle("PLAIList")
                        .navigationBarTitleDisplayMode(.inline)
                        .background(Color.background)
                        .toolbar {
                            ToolbarItem(placement: .principal) {
                                VStack {
                                    Text("PLAIList")
                                        .font(/*@START_MENU_TOKEN@*/.title/*@END_MENU_TOKEN@*/)
                                        .fontWeight(.bold)
                                        .foregroundStyle(.appPrimary)
                                }
                            }
                        }
                        .onAppear {
                            viewModel.stopPlaying()
                        }
                }
                .background(Color.background)
                .environmentObject(viewModel)
                .navigationBarTitleDisplayMode(.inline)
                .tabItem {
                    Label("Home", systemImage: "house")
                }
                .tag("Home")
                .toolbarBackground(Color.background, for: .tabBar)

                NavigationStack {
                    SavedPromptsView()
                        .navigationTitle("Saved Prompts")
                        .navigationBarTitleDisplayMode(.inline)
                        .background(Color.background)
                        .toolbar {
                            ToolbarItem(placement: .principal) {
                                VStack {
                                    Text("Saved Prompts")
                                        .font(/*@START_MENU_TOKEN@*/.title/*@END_MENU_TOKEN@*/)
                                        .fontWeight(.bold)
                                        .foregroundStyle(.appPrimary)
                                }
                            }
                        }
                }
                .background(Color.background)
                .environmentObject(viewModel)
                .navigationBarTitleDisplayMode(.inline)
                .tabItem {
                    Label("Saved", systemImage: "music.note.list")
                }
                .tag("Saved")
                .toolbarBackground(Color.background, for: .tabBar)
            }

            if viewModel.showMiniPlayer {
                miniPlayer
                    .frame(height: 48)
                    .padding(.vertical, 16)
            }
        }
                .fullScreenCover(isPresented: $showOnboarding, content: {
                    OnboardingView(show: $showOnboarding)
                })
                .sheet(isPresented: $viewModel.showPlayer, content: {
                    if let song = viewModel.selected, let playlist = viewModel.playlist {
                        router.route(to: .player(list: playlist, playing: song))
                            .environmentObject(viewModel)
                    }
                })
                .onAppear {
                    showOnboarding = !UserDefaults.standard.bool(forKey: "DidShowOnboarding")
                    viewModel.showMiniPlayer = false
                    requestTrackingPermission()
                }
        }
        @MainActor
        func requestTrackingPermission() {
            DispatchQueue.main.asyncAfter(deadline: .now() + 1.0, execute: {
                ATTrackingManager.requestTrackingAuthorization(completionHandler: { status in
                })
            })
        }
    }

    #Preview {
        ContentView()
    }
