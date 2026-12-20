//
//  WaitingForApprovalView.swift
//  Starosta
//
//  Заявка отправлена, ждём старосту. Отдельного макета нет (в спеке «ожидание»).
//

import SwiftUI

struct WaitingForApprovalView: View {
    @Environment(\.services) private var services
    @Environment(AppSession.self) private var session

    @State private var isChecking = false

    var body: some View {
        ContentUnavailableView {
            Label("Заявка отправлена", systemImage: "hourglass")
        } description: {
            Text("Староста группы \(session.group.name) подтвердит, что вы из группы. После этого откроется расписание.")
        } actions: {
            Button("Проверить заявку") {
                Task { await checkRequest() }
            }
            .buttonStyle(.borderedProminent)
            .buttonBorderShape(.capsule)
            .disabled(isChecking)

            Button("Выйти") {
                Task {
                    try? await services.auth.signOut()
                    session.stage = .signedOut
                }
            }
        }
        .background(Color(.systemGroupedBackground))
    }

    /// Если староста принял заявку, откроются вкладки, если отклонил — выбор группы.
    private func checkRequest() async {
        isChecking = true
        do {
            if let student = try await services.auth.currentStudent() {
                try await session.enter(as: student, services: services)
            }
        } catch {
            // TODO: показать пользователю ошибку загрузки.
            print("Не удалось проверить заявку: \(error)")
        }
        isChecking = false
    }
}

#Preview {
    WaitingForApprovalView()
        .environment(AppSession())
}
