//
//  ProfileView.swift
//  Starosta
//
//  Экран 10 «Профиль». Пока черновик: имя, группа и переключатель роли для демо.
//

import SwiftUI

struct ProfileView: View {
    @Environment(\.services) private var services
    @Environment(AppSession.self) private var session

    var body: some View {
        // @Bindable нужен, чтобы сделать $session.role для Picker.
        @Bindable var session = session

        List {
            Section {
                HStack {
                    StudentRow(student: session.currentStudent, subtitle: session.group.university)
                    TagLabel(text: session.group.name)
                }
            }

            Section {
                Picker("Роль", selection: $session.role) {
                    ForEach(Role.allCases, id: \.self) { role in
                        Text(role.title)
                    }
                }
            } header: {
                Text("Для демо")
            } footer: {
                Text("Пока нет входа, роль можно переключить здесь. У студента пропадёт вкладка «Журнал».")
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
