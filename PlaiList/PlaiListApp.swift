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
        let appearance = UINavigationBarAppearance()
        appearance.configureWithOpaqueBackground()
        appearance.backgroundColor = UIColor.background
        appearance.titleTextAttributes = [.foregroundColor: UIColor.text] // Set title color to red
        appearance.largeTitleTextAttributes = [.foregroundColor: UIColor.text] // Set large title color to red

        // Apply the appearance
        UINavigationBar.appearance().standardAppearance = appearance
        UINavigationBar.appearance().compactAppearance = appearance
        UINavigationBar.appearance().scrollEdgeAppearance = appearance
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

    func application(_ application: UIApplication, configurationForConnecting connectingSceneSession: UISceneSession,
      options: UIScene.ConnectionOptions) -> UISceneConfiguration {
      let sceneConfig = UISceneConfiguration(name: nil, sessionRole: connectingSceneSession.role)
      sceneConfig.delegateClass = SceneDelegate.self
      return sceneConfig
    }
}

class SceneDelegate: UIResponder, UIWindowSceneDelegate {
    static let AppStateNotification = Notification.Name("AppStateNotification")
    var window: UIWindow?

    func scene(_ scene: UIScene, openURLContexts URLContexts: Set<UIOpenURLContext>) {
        guard let url = URLContexts.first?.url else {
            return
        }
        SpotifyManager.shared.load(url: url)
    }

    func scene(_ scene: UIScene, willConnectTo session: UISceneSession, options connectionOptions: UIScene.ConnectionOptions) {
        guard (scene as? UIWindowScene) != nil else { return }
    }

    func scene(_ scene: UIScene, continue userActivity: NSUserActivity) {
        if (userActivity.activityType == NSUserActivityTypeBrowsingWeb) {
            guard let _ = userActivity.webpageURL else { return }
        }
    }

    func sceneDidDisconnect(_ scene: UIScene) {}
    func sceneDidBecomeActive(_ scene: UIScene) {}
    func sceneWillEnterForeground(_ scene: UIScene) {
        NotificationCenter.default.post(name: SceneDelegate.AppStateNotification, object: "foreground")
    }
    func sceneDidEnterBackground(_ scene: UIScene) {
        NotificationCenter.default.post(name: SceneDelegate.AppStateNotification, object: "background")
    }
    func sceneWillResignActive(_ scene: UIScene) {
        if SpotifyManager.shared.appRemote.isConnected {
            SpotifyManager.shared.appRemote.disconnect()
        }
    }
}
