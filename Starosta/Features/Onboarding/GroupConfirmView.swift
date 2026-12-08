//
//  GroupConfirmView.swift
//  Starosta
//
//  Экран 04 «Подтверждение группы» (Figma 128:1884). Студент проверяет, что нашёл
//  свою группу, и отправляет заявку старосте. Дальше ждёт, пока староста её примет.
//

import SwiftUI

struct GroupConfirmView: View {
    let group: StudyGroup

    @Environment(\.services) private var services
    @Environment(AppSession.self) private var session

    @State private var headmanName = ""
    @State private var studentCount = 0
    @State private var isSending = false

    var body: some View {
        ScrollView {
            VStack(spacing: Spacing.l) {
                VStack(spacing: Spacing.xs) {
                    Text(String(group.name.prefix(2)))
                        .font(.title2.weight(.semibold))
                        .foregroundStyle(.secondary)
                        .frame(width: 72, height: 72)
                        .background(Color(.secondarySystemFill), in: Circle())
                        .padding(.bottom, Spacing.s)
                    Text(group.name)
                        .font(.title2.bold())
                    Text(group.university)
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                }

                VStack(alignment: .leading, spacing: Spacing.s) {
                    VStack(spacing: 0) {
                        infoRow("Староста", value: headmanName)
                        RowDivider()
                        infoRow("Студентов", value: "\(studentCount)")
                        RowDivider()
                        infoRow("Неделя", value: session.weekParity == .odd ? "Нечётная" : "Чётная")
                    }
                    .cardBackground()

                    Text("Староста увидит заявку и подтвердит, что вы из группы. После этого откроется расписание.")
                        .font(.footnote)
                        .foregroundStyle(.secondary)
                        .padding(.horizontal, Spacing.l)
                }
            }
            .padding(Spacing.l)
        }
        .background(Color(.systemGroupedBackground))
        .navigationTitle("Группа")
        .navigationBarTitleDisplayMode(.inline)
        .safeAreaInset(edge: .bottom) {
            BottomActionButton(title: "Отправить заявку", isEnabled: !isSending) {
                Task { await sendRequest() }
            }
        }
        .task {
            await load()
        }
    }

    private func infoRow(_ title: String, value: String) -> some View {
        LabeledContent(title, value: value)
            .font(.body)
            .padding(.horizontal, Spacing.l)
            .padding(.vertical, Spacing.m)
    }

    private func load() async {
        do {
            let students = try await services.group.students(groupID: group.id)
            studentCount = students.count
            if let headman = students.first(where: { $0.id == group.headmanID }) {
                headmanName = headman.displayName
            }
        } catch {
            print("Не удалось загрузить группу: \(error)")
        }
    }

    private func sendRequest() async {
        isSending = true
        do {
            try await services.group.sendJoinRequest(groupID: group.id, student: session.currentStudent, at: session.now)
            session.group = group
            session.stage = .waitingForApproval
        } catch {
            print("Не удалось отправить заявку: \(error)")
        }
        isSending = false
    }
}

#Preview {
    NavigationStack {
        GroupConfirmView(group: MockData.group)
    }
    .environment(AppSession())
}
