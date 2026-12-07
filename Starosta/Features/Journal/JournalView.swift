//
//  JournalView.swift
//  Starosta
//
//  Экран 13 «Журнал» старосты. Пока черновик: только карточка идущей пары.
//  Поиск и раздел «Функции» добавим следующими шагами.
//

import SwiftUI

struct JournalView: View {
    @Environment(\.services) private var services
    @Environment(AppSession.self) private var session

    @State private var currentLesson: Lesson?
    @State private var presentCount = 0
    @State private var studentCount = 0

    var body: some View {
        ScrollView {
            VStack(spacing: Spacing.xl) {
                if let currentLesson {
                    CurrentLessonCard(
                        lesson: currentLesson,
                        markedCount: presentCount,
                        totalCount: studentCount,
                        onMark: {
                            // Тут откроется экран 14 «Отметка на паре».
                        }
                    )
                } else {
                    Text("Сейчас пары нет")
                        .foregroundStyle(.secondary)
                }
            }
            .padding(Spacing.l)
        }
        .background(Color(.systemGroupedBackground))
        .navigationTitle("Журнал")
        .navigationSubtitle("Группа \(session.group.name)")
        .task {
            await loadCurrentLesson()
        }
    }

    private func loadCurrentLesson() async {
        let dayStart = Calendar.current.startOfDay(for: session.now)
        guard let dayEnd = Calendar.current.date(byAdding: .day, value: 1, to: dayStart) else { return }

        do {
            let lessons = try await services.schedule.lessons(groupID: session.group.id, from: dayStart, to: dayEnd)
            currentLesson = lessons.first { $0.isNow(at: session.now) }
            studentCount = try await services.group.students(groupID: session.group.id).count

            if let currentLesson {
                let records = try await services.attendance.records(lessonID: currentLesson.id)
                presentCount = records.filter { $0.status == .present }.count
            }
        } catch {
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
