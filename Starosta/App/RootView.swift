//
//  RootView.swift
//  Starosta
//

import SwiftUI

struct RootView: View {
    @Environment(\.services) private var services
    @Environment(AppSession.self) private var session

    @State private var restoreError: String?

    var body: some View {
        content
            .task {
                await restoreSession()
            }
            .alert("Не удалось восстановить вход", isPresented: Binding(
                get: { restoreError != nil },
                set: { if !$0 { restoreError = nil } }
            )) {
                Button("Повторить") {
                    Task { await restoreSession() }
                }
                Button("Ко входу") { session.stage = .signedOut }
            } message: {
                Text(restoreError ?? "")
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
            restoreError = error.localizedDescription
        }
    }
}

#Preview {
    RootView()
        .environment(AppSession())
}
