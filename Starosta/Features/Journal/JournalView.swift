//
//  JournalView.swift
//  Starosta
//
//  Экран 13 «Журнал» старосты (Figma 118:297).
//  Поиск по ФИО, карточка идущей пары и раздел «Функции».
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
    /// Открыт ли экран 14 «Отметка на паре».
    @State private var isMarking = false

    /// Студенты, подходящие под поиск.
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
            // Свой подзаголовок под крупным заголовком (iOS 26): над поиском, как в макете.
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
            // Вернулись с экрана отметки — обновляем «Отмечено N из 25».
            if !isMarking {
                Task { await load() }
            }
        }
    }

    // MARK: - Части экрана

    @ViewBuilder
    private var mainContent: some View {
        // Подзаголовок и карточка пары — без белого фона строки List.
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
        .listRowSeparator(.hidden)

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
                NotReadyView(title: "Жалобы")
            } label: {
                LabeledContent("Жалобы") {
                    if appealCount > 0 {
                        CounterBadge(count: appealCount)
                    }
                }
            }

            NavigationLink("Права в группе") {
                NotReadyView(title: "Права в группе")
            }

            NavigationLink("Выгрузка посещаемости") {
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
            appealCount = try await services.attendance.appeals(groupID: session.group.id)
                .filter { $0.status == .pending }
                .count

            if let currentLesson {
                let records = try await services.attendance.records(lessonID: currentLesson.id)
                presentCount = records.filter { $0.status == .present }.count
            }
        } catch {
            print("Не удалось загрузить журнал: \(error)")
        }
    }
}

/// Заглушка для экранов, которых ещё нет в макетах.
struct NotReadyView: View {
    let title: String

    var body: some View {
        ContentUnavailableView(title, systemImage: "hammer",
                               description: Text("Экран появится в следующих версиях"))
            .navigationTitle(title)
            .navigationBarTitleDisplayMode(.inline)
    }
}

#Preview {
    NavigationStack {
        JournalView()
    }
    .environment(AppSession())
}
