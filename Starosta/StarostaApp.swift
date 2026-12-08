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

    var body: some Scene {
        WindowGroup {
            NavigationStack {
                ContentView()
            }
        }
    }
}
