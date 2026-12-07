//
//  ScheduleView.swift
//  Starosta
//
//  Экран 07 «Расписание». Пока черновик: только список пар на сегодня.
//  Ленту дней, баннер дня рождения и шит пары добавим следующими шагами.
//

import SwiftUI

struct ScheduleView: View {
    @Environment(\.services) private var services
    @Environment(AppSession.self) private var session

    @State private var lessons: [Lesson] = []
    /// Статус текущего пользователя на каждой паре: [id пары: статус].
    @State private var statuses: [String: AttendanceStatus] = [:]
    /// id пар, у которых есть заметка.
    @State private var lessonsWithNotes: Set<String> = []

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: Spacing.s) {
                // Подзаголовок первой строкой контента, а не .navigationSubtitle:
                // системный подзаголовок слишком мелкий и прилипает к заголовку.
                ScreenSubtitle(text: "Доброе утро, \(session.currentStudent.firstName)")
                    .padding(.bottom, Spacing.s)  // 8 + 8 = 16 до контента, как в макете

                HStack {
                    Text("Пары на сегодня")
                        .font(.headline)
                    Spacer()
                    Text(lessonsCountText(lessons.count))
                        .font(.footnote)
                        .foregroundStyle(.secondary)
                }

                VStack(spacing: Spacing.m) {
                    ForEach(lessons) { lesson in
                        LessonCard(
                            lesson: lesson,
                            status: statuses[lesson.id],
                            hasNote: lessonsWithNotes.contains(lesson.id),
                            isNow: lesson.isNow(at: session.now)
                        )
                    }
                }
            }
            .padding(.horizontal, Spacing.l)
        }
        .background(Color(.systemGroupedBackground))
        .navigationTitle("Расписание")
        .task {
            await loadLessons()
        }
    }

    /// «1 пара», «3 пары», «5 пар».
    private func lessonsCountText(_ count: Int) -> String {
        let lastTwo = count % 100
        let last = count % 10
        if lastTwo >= 11 && lastTwo <= 14 { return "\(count) пар" }
        if last == 1 { return "\(count) пара" }
        if last >= 2 && last <= 4 { return "\(count) пары" }
        return "\(count) пар"
    }

    private func loadLessons() async {
        let calendar = Calendar.current
        let dayStart = calendar.startOfDay(for: session.now)
        guard let dayEnd = calendar.date(byAdding: .day, value: 1, to: dayStart) else { return }

        do {
            lessons = try await services.schedule.lessons(groupID: session.group.id, from: dayStart, to: dayEnd)

            for lesson in lessons {
                let records = try await services.attendance.records(lessonID: lesson.id)
                let myRecord = records.first { $0.studentID == session.currentStudent.id }
                if let myRecord {
                    statuses[lesson.id] = myRecord.status
                } else if lesson.start <= session.now {
                    // Пара уже началась, а отметки нет — «Не отмечен».
                    statuses[lesson.id] = .notMarked
                }
                // Если пара ещё не началась, статуса нет совсем.

                if try await services.schedule.note(lessonID: lesson.id) != nil {
                    lessonsWithNotes.insert(lesson.id)
                }
            }
        } catch {
            print("Не удалось загрузить расписание: \(error)")
        }
    }
}

#Preview {
    NavigationStack {
        ScheduleView()
    }
    .environment(AppSession())
}
