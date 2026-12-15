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
    @UIApplicationDelegateAdaptor(AppDelegate.self) private var appDelegate

    @State private var session = AppSession()

    var body: some Scene {
        WindowGroup {
            MainTabView()
                .environment(session)
                // TODO: заменить на .firebase, когда появятся реализации сервисов на Firestore.
                .environment(\.services, .mock)
        }
    }
}
