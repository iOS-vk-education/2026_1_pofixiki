//
//  RootView.swift
//  Starosta
//

import SwiftUI

struct RootView: View {
    @Environment(\.services) private var services
    @Environment(AppSession.self) private var session

    var body: some View {
        content
            .task {
                await restoreSession()
            }
    }

    @ViewBuilder
    private var content: some View {
        switch session.stage {
        case .launching:
            ProgressView()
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

    private func restoreSession() async {
        guard session.stage == .launching else {
            return
        }
        do {
            if let student = try await services.auth.currentStudent() {
                try await session.enter(as: student, services: services)
            } else {
                session.stage = .signedOut
            }
        } catch {
            print("Не удалось восстановить вход: \(error)")
            session.stage = .signedOut
        }
    }
}

#Preview {
    RootView()
        .environment(AppSession())
}
