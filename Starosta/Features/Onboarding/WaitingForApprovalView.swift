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

    var body: some View {
        ContentUnavailableView {
            Label("Заявка отправлена", systemImage: "hourglass")
        } description: {
            Text("Староста группы \(session.group.name) подтвердит, что вы из группы. После этого откроется расписание.")
        } actions: {
            Button("Выйти") {
                Task {
                    try? await services.auth.signOut()
                    session.stage = .signedOut
                }
            }
        }
        .background(Color(.systemGroupedBackground))
    }
}

#Preview {
    WaitingForApprovalView()
        .environment(AppSession())
}
