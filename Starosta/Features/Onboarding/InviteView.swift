//
//  InviteView.swift
//  Starosta
//
//  Экран 06 «Приглашение». Макета нет, собран по спеке (раздел 8).
//  Открывается после создания группы и по плюсу на экране «Группа».
//

import SwiftUI
import UIKit

struct InviteView: View {
    let group: StudyGroup
    let onDone: () -> Void

    @State private var isCopied = false

    private var inviteText: String {
        "Вступай в группу \(group.name) в приложении «Староста». Код группы: \(group.inviteCode)"
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: Spacing.xl) {
                OnboardingHeader(
                    title: "Пригласите одногруппников",
                    description: "Отправьте код в чат группы. Студенты введут его в приложении, а вы примете заявки в «Журнале»."
                )

                VStack(spacing: Spacing.s) {
                    Text("Код группы \(group.name)")
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                    Text(group.inviteCode)
                        .font(.largeTitle.monospaced().bold())
                        .textSelection(.enabled)
                }
                .frame(maxWidth: .infinity)
                .padding(Spacing.xl)
                .cardBackground()

                VStack(spacing: Spacing.xl) {
                    ShareLink(item: inviteText) {
                        Label("Поделиться в чат", systemImage: "square.and.arrow.up")
                            .frame(maxWidth: .infinity)
                    }
                    .buttonStyle(.bordered)
                    .buttonBorderShape(.capsule)
                    .controlSize(.large)
                    .font(.headline)

                    // TODO: копировать ссылку-приглашение, когда приложение научится их открывать.
                    Button(isCopied ? "Код скопирован" : "Скопировать код") {
                        UIPasteboard.general.string = group.inviteCode
                        isCopied = true
                    }
                    .font(.headline)
                }
            }
            .padding(Spacing.l)
        }
        .background(Color(.systemGroupedBackground))
        .navigationTitle("Приглашение")
        .navigationBarTitleDisplayMode(.inline)
        .safeAreaInset(edge: .bottom) {
            BottomActionButton(title: "Готово", action: onDone)
        }
    }
}

#Preview {
    NavigationStack {
        InviteView(group: MockData.group) {}
    }
}
