//
//  StarostaApp.swift
//  Starosta
//
//  Created by Федор Давыдов on 24.11.2026.
//

import SwiftUI
import FirebaseCore

final class AppDelegate: NSObject, UIApplicationDelegate {
    func application(
        _ application: UIApplication,
        didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]? = nil
    ) -> Bool {
        FirebaseApp.configure()
        return true
    }
}

@main
struct StarostaApp: App {
    // SwiftUI создаёт AppDelegate и передаёт ему колбэки UIKit (нужно для FirebaseApp.configure()).
    @UIApplicationDelegateAdaptor(AppDelegate.self) private var appDelegate

    @State private var session = AppSession()

    var body: some Scene {
        WindowGroup {
            MainTabView()
                .environment(session)
                // Единственное место, где выбираем, откуда берутся данные.
                // Когда появятся сервисы на Firestore, поменяем .mock на .firebase.
                .environment(\.services, .mock)
        }
    }
}
