//
//  GroupView.swift
//  Starosta
//
//  Экран 15 «Группа» (Figma 129:2018).
//

import SwiftUI

struct GroupView: View {
    @Environment(\.services) private var services
    @Environment(AppSession.self) private var session

    @State private var students: [Student] = []
    @State private var requests: [JoinRequest] = []
    /// Пропуски по id студента.
    @State private var absenceCounts: [String: Int] = [:]
    @State private var searchText = ""
    @State private var isInviteShown = false

    private var filteredStudents: [Student] {
        if searchText.isEmpty {
            return students
        }
        return students.filter { $0.fullName.localizedCaseInsensitiveContains(searchText) }
    }

    var body: some View {
        List {
            if !requests.isEmpty && searchText.isEmpty {
                Section {
                    ForEach(requests) { request in
                        JoinRequestRow(
                            request: request,
                            now: session.now,
                            onAccept: { Task { await accept(request) } },
                            onDecline: { Task { await decline(request) } }
                        )
                    }
                } header: {
                    SectionHeader(title: "Заявки на вступление",
                                  value: TextFormatting.newCount(requests.count))
                }
            }

            Section {
                ForEach(filteredStudents) { student in
                    StudentRow(student: student,
                               subtitle: "Пропусков: \(absenceCounts[student.id] ?? 0)")
                }
            } header: {
                SectionHeader(title: "Студенты", value: "\(filteredStudents.count)")
            }
        }
        .listStyle(.insetGrouped)
        .navigationTitle("Группа")
        .navigationBarTitleDisplayMode(.inline)
        .searchable(text: $searchText, prompt: "Поиск по ФИО")
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                Button("Пригласить", systemImage: "plus") {
                    isInviteShown = true
                }
                .buttonStyle(.glassProminent)
            }
        }
        .sheet(isPresented: $isInviteShown) {
            NavigationStack {
                InviteView(group: session.group) {
                    isInviteShown = false
                }
            }
        }
        .task {
            await load()
        }
    }

    // MARK: - Логика

    private func load() async {
        do {
            students = try await services.group.students(groupID: session.group.id)
            requests = try await services.group.joinRequests(groupID: session.group.id)
            for student in students {
                absenceCounts[student.id] = try await services.attendance.absenceCount(studentID: student.id)
            }
        } catch {
            // TODO: показать пользователю ошибку загрузки.
            print("Не удалось загрузить группу: \(error)")
        }
    }

    private func accept(_ request: JoinRequest) async {
        do {
            try await services.group.accept(request)
            await load()
        } catch {
            print("Не удалось принять заявку: \(error)")
        }
    }

    private func decline(_ request: JoinRequest) async {
        do {
            try await services.group.decline(request)
            await load()
        } catch {
            print("Не удалось отклонить заявку: \(error)")
        }
    }
}

#Preview {
    NavigationStack {
        GroupView()
    }
    .environment(AppSession())
}
