//
//  GroupView.swift
//  Starosta
//
//  Экран 15 «Группа» (Figma 129:2018). Открывается из журнала строкой «Список группы».
//  Заявки на вступление (принять / отклонить) и список студентов с пропусками.
//

import SwiftUI

struct GroupView: View {
    @Environment(\.services) private var services
    @Environment(AppSession.self) private var session

    @State private var students: [Student] = []
    @State private var requests: [JoinRequest] = []
    /// Пропуски каждого студента: [id студента: количество].
    @State private var absenceCounts: [String: Int] = [:]
    @State private var searchText = ""

    /// Студенты, подходящие под поиск. Если поиск пустой — все.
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
                    // Тут откроется экран 06 «Приглашение».
                }
                .buttonStyle(.glassProminent)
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

/// Заголовок секции списка: слева чёрный заголовок, справа серое значение.
/// «Заявки на вступление · 2 новые», «Студенты · 25», «Функции».
struct SectionHeader: View {
    let title: String
    var value: String? = nil

    var body: some View {
        HStack {
            Text(title)
                .font(.headline)
                // Color.primary, а не .primary: шапка секции сама серая.
                .foregroundStyle(Color.primary)
            Spacer()
            if let value {
                Text(value)
                    .font(.footnote)
                    .foregroundStyle(.secondary)
            }
        }
        // В шапке секции List по умолчанию пишет всё капсом — отключаем.
        .textCase(nil)
        // List сдвигает шапку внутрь на 16; в макете она начинается от края карточки.
        .padding(.horizontal, -Spacing.l)
    }
}

#Preview {
    NavigationStack {
        GroupView()
    }
    .environment(AppSession())
}
