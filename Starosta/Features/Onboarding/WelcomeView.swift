//
//  WelcomeView.swift
//  Starosta
//
//  Экран 02 «Начало работы» (Figma 128:1792).
//

import SwiftUI

struct WelcomeView: View {
    @Environment(AppSession.self) private var session

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: Spacing.xl) {
                OnboardingHeader(
                    title: "Добро пожаловать",
                    description: "\(session.currentStudent.firstName), чтобы видеть расписание и свои отметки, вступите в группу. Если вы староста, создайте её.",
                    isLarge: true
                )

                VStack(alignment: .leading, spacing: Spacing.m) {
                    NavigationLink {
                        GroupCodeView()
                    } label: {
                        ChoiceCard(systemImage: "person.2", title: "Вступить в группу",
                                   description: "Код или ссылку даёт староста")
                    }

                    NavigationLink {
                        // TODO: экран 05 «Создание группы».
                        NotReadyView(title: "Создание группы")
                    } label: {
                        ChoiceCard(systemImage: "plus", title: "Создать группу",
                                   description: "Если вы староста: код и ссылка появятся сразу")
                    }

                    Text("Ссылка-приглашение из чата группы сразу откроет нужную группу.")
                        .font(.footnote)
                        .foregroundStyle(.secondary)
                }
                .buttonStyle(.plain)
            }
            .padding(.horizontal, Spacing.l)
            .padding(.top, Spacing.xxxl)
        }
        .background(Color(.systemGroupedBackground))
        .toolbarVisibility(.hidden, for: .navigationBar)
    }
}

#Preview {
    NavigationStack {
        WelcomeView()
    }
    .environment(AppSession())
}
