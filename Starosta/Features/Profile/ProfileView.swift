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
        @Bindable var session = session

        List {
            Section {
                HStack {
                    StudentRow(student: session.currentStudent, subtitle: session.group.university)
                    TagLabel(text: session.group.name)
                }
            }

            // TODO: убрать переключатель роли, когда роль будет приходить из базы.
            Section {
                Picker("Роль", selection: $session.role) {
                    ForEach(Role.allCases, id: \.self) { role in
                        Text(role.title)
                    }
                }
            } header: {
                Text("Для демо")
            } footer: {
                Text("У студента нет вкладки «Журнал».")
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
