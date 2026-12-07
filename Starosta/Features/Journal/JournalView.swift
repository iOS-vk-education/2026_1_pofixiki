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
    /// Открыт ли экран 14 «Отметка на паре».
    @State private var isMarking = false

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: Spacing.xl) {
                ScreenSubtitle(text: "Группа \(session.group.name)")
                    .padding(.bottom, -Spacing.s)  // 24 − 8 = 16 до контента, как в макете

                if let currentLesson {
                    CurrentLessonCard(
                        lesson: currentLesson,
                        markedCount: presentCount,
                        totalCount: studentCount,
                        onMark: {
                            isMarking = true
                        }
                    )
                } else {
                    Text("Сейчас пары нет")
                        .foregroundStyle(.secondary)
                }
            }
            .padding(.horizontal, Spacing.l)
        }
        .background(Color(.systemGroupedBackground))
        .navigationTitle("Журнал")
        .navigationDestination(isPresented: $isMarking) {
            if let currentLesson {
                AttendanceMarkingView(lesson: currentLesson)
            }
        }
        .task {
            await loadCurrentLesson()
        }
        .onChange(of: isMarking) {
            // Вернулись с экрана отметки — обновляем «Отмечено N из 25».
            if !isMarking {
                Task { await loadCurrentLesson() }
            }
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
