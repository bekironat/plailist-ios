//
//  PlaiListApp.swift
//  PlaiList
//
//  Created by Bekir AKIN on 15.02.2024.
//

import SwiftUI
import FirebaseCore

@main
struct PlaiListApp: App {
    @UIApplicationDelegateAdaptor(AppDelegate.self) var delegate
    private var geminiService = GeminiService()
    private var deviceMetrics = DeviceMetrics()
    private var router = NavigationRouter()

    init() {
        URLCache.shared.memoryCapacity = 100_000_000 // ~100 MB memory space
        URLCache.shared.diskCapacity = 500_000_000 // ~500MB disk cache space
    }

    var body: some Scene {
        WindowGroup {
            ContentView()
                .environment(\.geminiService, geminiService)
                .environment(\.metrics, deviceMetrics)
                .environment(\.router, router)
        }
    }
}

class AppDelegate: NSObject, UIApplicationDelegate {
  func application(_ application: UIApplication,
                   didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey : Any]? = nil) -> Bool {
    FirebaseApp.configure()
    return true
  }
}
