//
//  RootView.swift
//  Starosta
//
//  Корневой экран: показывает онбординг или вкладки в зависимости от этапа пользователя.
//

import SwiftUI

struct RootView: View {
    @Environment(AppSession.self) private var session

    var body: some View {
        switch session.stage {
        case .signedOut:
            NavigationStack {
                LoginView()
            }
        case .needsGroup:
            NavigationStack {
                WelcomeView()
            }
        case .waitingForApproval:
            WaitingForApprovalView()
        case .ready:
            MainTabView()
        }
    }
}

#Preview {
    RootView()
        .environment(AppSession())
}
