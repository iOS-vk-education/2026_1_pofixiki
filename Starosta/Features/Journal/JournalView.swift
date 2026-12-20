//
//  JournalView.swift
//  Starosta
//
//  Экран 13 «Журнал» старосты (Figma 118:297).
//

import SwiftUI

struct JournalView: View {
    @Environment(\.services) private var services
    @Environment(AppSession.self) private var session

    @State private var currentLesson: Lesson?
    @State private var presentCount = 0
    @State private var students: [Student] = []
    @State private var requestCount = 0
    @State private var appealCount = 0
    @State private var searchText = ""
    @State private var isMarking = false

    private var foundStudents: [Student] {
        students.filter { $0.fullName.localizedCaseInsensitiveContains(searchText) }
    }

    var body: some View {
        List {
            if searchText.isEmpty {
                mainContent
            } else {
                searchResults
            }
        }
        .listStyle(.insetGrouped)
        .navigationTitle("Журнал")
        .toolbar {
            ToolbarItem(placement: .largeSubtitle) {
                ScreenSubtitle(text: "Группа \(session.group.name)")
            }
        }
        .searchable(text: $searchText, prompt: "Поиск по ФИО")
        .navigationDestination(isPresented: $isMarking) {
            if let currentLesson {
                AttendanceMarkingView(lesson: currentLesson)
            }
        }
        .task {
            await load()
        }
        .onChange(of: isMarking) {
            if !isMarking {
                Task { await load() }
            }
        }
    }

    // MARK: - Части экрана

    @ViewBuilder
    private var mainContent: some View {
        Section {
            if let currentLesson {
                CurrentLessonCard(
                    lesson: currentLesson,
                    markedCount: presentCount,
                    totalCount: students.count,
                    onMark: { isMarking = true }
                )
                .listRowInsets(EdgeInsets())
                .listRowBackground(Color.clear)
            } else {
                Text("Сейчас пары нет")
                    .foregroundStyle(.secondary)
                    .listRowBackground(Color.clear)
            }
        }

        Section {
            NavigationLink {
                GroupView()
            } label: {
                LabeledContent("Список группы") {
                    HStack(spacing: Spacing.s) {
                        Text("\(students.count)")
                        if requestCount > 0 {
                            CounterBadge(count: requestCount)
                        }
                    }
                }
            }

            NavigationLink {
                // TODO: экран 18 «Жалобы».
                NotReadyView(title: "Жалобы")
            } label: {
                LabeledContent("Жалобы") {
                    if appealCount > 0 {
                        CounterBadge(count: appealCount)
                    }
                }
            }

            NavigationLink("Права в группе") {
                // TODO: экран 20 «Права в группе».
                NotReadyView(title: "Права в группе")
            }

            NavigationLink("Выгрузка посещаемости") {
                // TODO: экран 21 «Выгрузка посещаемости».
                NotReadyView(title: "Выгрузка посещаемости")
            }
        } header: {
            SectionHeader(title: "Функции")
        }
    }

    private var searchResults: some View {
        Section {
            ForEach(foundStudents) { student in
                StudentRow(student: student)
            }
        } header: {
            SectionHeader(title: "Студенты", value: "\(foundStudents.count)")
        }
    }

    // MARK: - Загрузка

    private func load() async {
        let dayStart = Calendar.current.startOfDay(for: session.now)
        guard let dayEnd = Calendar.current.date(byAdding: .day, value: 1, to: dayStart) else { return }

        do {
            let lessons = try await services.schedule.lessons(groupID: session.group.id, from: dayStart, to: dayEnd)
            currentLesson = lessons.first { $0.isNow(at: session.now) }
            students = try await services.group.students(groupID: session.group.id)
            requestCount = try await services.group.joinRequests(groupID: session.group.id).count

            // Отметки и жалобы считаем только у студентов из списка, иначе счётчики
            // не сходятся с группой (например, если отметки пришли из моков).
            let studentIDs = Set(students.map { $0.id })
            appealCount = try await services.attendance.appeals(groupID: session.group.id)
                .filter { $0.status == .pending && studentIDs.contains($0.studentID) }
                .count

            if let currentLesson {
                let records = try await services.attendance.records(lessonID: currentLesson.id)
                presentCount = records
                    .filter { $0.status == .present && studentIDs.contains($0.studentID) }
                    .count
            }
        } catch {
            // TODO: показать пользователю ошибку загрузки.
            print("Не удалось загрузить журнал: \(error)")
        }
    }
}

#Preview {
    NavigationStack {
        JournalView()
    }
    .environment(AppSession())
}
