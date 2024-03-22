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

    var body: some View {
        NavigationStack(path: $path) {
            HomeView()
                .background(Color.background)
                .ignoresSafeArea()
                .padding(0)
        }
        .navigationBarTitleDisplayMode(.large)
        .fullScreenCover(isPresented: $showOnboarding, content: {
            OnboardingView(show: $showOnboarding)
        })
        .onAppear {
            showOnboarding = true
        }
    }
}

#Preview {
    ContentView()
}
