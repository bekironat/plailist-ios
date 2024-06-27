//
//  PlaiListApp.swift
//  PlaiList
//
//  Created by Bekir AKIN on 15.02.2024.
//

import SwiftUI
import FirebaseCore
import FirebaseMessaging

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
        appearance.titleTextAttributes = [.foregroundColor: UIColor.appText] // Set title color to red
        appearance.largeTitleTextAttributes = [.foregroundColor: UIColor.appText] // Set large title color to red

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

    let gcmMessageIDKey = "gcm.message_id"

  func application(_ application: UIApplication,
                   didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey : Any]? = nil) -> Bool {
      FirebaseApp.configure()
      Messaging.messaging().delegate = self
      UNUserNotificationCenter.current().delegate = self
      application.registerForRemoteNotifications()
    return true
  }

    func application(_ application: UIApplication, configurationForConnecting connectingSceneSession: UISceneSession,
      options: UIScene.ConnectionOptions) -> UISceneConfiguration {
      let sceneConfig = UISceneConfiguration(name: nil, sessionRole: connectingSceneSession.role)
      sceneConfig.delegateClass = SceneDelegate.self
      return sceneConfig
    }

    func application(_ application: UIApplication,
                       didReceiveRemoteNotification userInfo: [AnyHashable: Any]) {
        if let messageID = userInfo[gcmMessageIDKey] {
          print("Message ID: \(messageID)")
        }

        print(userInfo)
      }

      func application(_ application: UIApplication,
                       didReceiveRemoteNotification userInfo: [AnyHashable: Any]) async
        -> UIBackgroundFetchResult {
        if let messageID = userInfo[gcmMessageIDKey] {
          print("Message ID: \(messageID)")
        }
        print(userInfo)
        return UIBackgroundFetchResult.newData
      }

      func application(_ application: UIApplication,
                       didFailToRegisterForRemoteNotificationsWithError error: Error) {
        print("Unable to register for remote notifications: \(error.localizedDescription)")
      }

      func application(_ application: UIApplication,
                       didRegisterForRemoteNotificationsWithDeviceToken deviceToken: Data) {
        print("APNs token retrieved: \(deviceToken)")
      }
}

extension AppDelegate: MessagingDelegate, UNUserNotificationCenterDelegate {
    func messaging(_ messaging: Messaging, didReceiveRegistrationToken fcmToken: String?) {
      print("Firebase registration token: \(String(describing: fcmToken))")

      let dataDict: [String: String] = ["token": fcmToken ?? ""]
      NotificationCenter.default.post(
        name: Notification.Name("FCMToken"),
        object: nil,
        userInfo: dataDict
      )
    }
    func userNotificationCenter(_ center: UNUserNotificationCenter,
                                willPresent notification: UNNotification) async
      -> UNNotificationPresentationOptions {
          let userInfo = notification.request.content.userInfo
          if let messageID = userInfo[gcmMessageIDKey] {
              print("Message ID: \(messageID)")
          }
          print(userInfo)
          return [[.badge, .sound, .list]]
    }

    func userNotificationCenter(_ center: UNUserNotificationCenter,
                                didReceive response: UNNotificationResponse) async {
      let userInfo = response.notification.request.content.userInfo
      if let messageID = userInfo[gcmMessageIDKey] {
        print("Message ID: \(messageID)")
      }
      print(userInfo)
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
    func sceneWillResignActive(_ scene: UIScene) {}
}


