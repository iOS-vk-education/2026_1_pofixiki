//
//  ProfileView.swift
//  Starosta
//
//  Экран 10 «Профиль». Макета пока нет (карта экранов 110:71).
//

import SwiftUI

struct ProfileView: View {
    @Environment(\.services) private var services
    @Environment(AppSession.self) private var session

    var body: some View {
        List {
            Section {
                HStack {
                    StudentRow(student: session.currentStudent, subtitle: session.group.university)
                    TagLabel(text: session.group.name)
                }
            }

            Section {
                LabeledContent("Роль", value: session.role.title)
            }

            Section {
                Button("Выйти") {
                    Task {
                        try? await services.auth.signOut()
                        session.stage = .signedOut
                    }
                }
            }
        }
        .listStyle(.insetGrouped)
        .navigationTitle("Профиль")
    }
}

#Preview {
    NavigationStack {
        ProfileView()
    }
    .environment(AppSession())
}
