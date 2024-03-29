//
//  ContentView.swift
//  PlaiList
//
//  Created by Bekir AKIN on 23.02.2024.
//

import SwiftUI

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
            VStack(spacing: 0) {
                NavigationStack(path: $path) {
                    HomeView()
                        .background(Color.background)
                        .ignoresSafeArea()
                        .padding(0)
                }
                if viewModel.showMiniPlayer {
                    miniPlayer
                        .padding(.top, 16)
                        .frame(height: 48)
                }
            }
            .environmentObject(viewModel)
            .navigationBarTitleDisplayMode(.inline)
            .fullScreenCover(isPresented: $showOnboarding, content: {
                OnboardingView(show: $showOnboarding)
            })
            .sheet(isPresented: $viewModel.showPlayer, content: {
                if let song = viewModel.listenItem, let playlist = viewModel.playlist {
                    router.route(to: .player(list: playlist, playing: song))
                        .environmentObject(viewModel)
                }
            })
            .onAppear {
                showOnboarding = false
                viewModel.showMiniPlayer = false
            }
    }
}

#Preview {
    ContentView()
}
