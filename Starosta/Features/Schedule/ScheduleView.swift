//
//  ScheduleView.swift
//  Starosta
//
//  Экран 07 «Расписание» (Figma 118:28).
//

import SwiftUI

struct ScheduleView: View {
    @Environment(\.services) private var services
    @Environment(AppSession.self) private var session

    @State private var weekLessons: [Lesson] = []
    /// Статус текущего пользователя по id пары.
    @State private var statuses: [String: AttendanceStatus] = [:]
    @State private var lessonsWithNotes: Set<String> = []
    @State private var birthdayStudents: [Student] = []
    @State private var openedLesson: Lesson?
    /// Выставляется на сегодняшний день в .task, до этого ничего не выбрано.
    @State private var selectedDay = Date.distantPast

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: Spacing.xl) {
                WeekStripView(
                    days: weekDays,
                    today: session.now,
                    parity: session.weekParity,
                    lessonCounts: lessonCounts,
                    selectedDay: $selectedDay
                )

                ForEach(birthdayStudents) { student in
                    InfoBanner(
                        initials: student.initials,
                        title: "День рождения: \(student.displayName)",
                        subtitle: "Поздравьте в чате группы"
                    )
                }

                lessonsSection
            }
            .padding(.horizontal, Spacing.l)
            .padding(.top, Spacing.l)
            .padding(.bottom, Spacing.xl)
        }
        .background(Color(.systemGroupedBackground))
        .navigationTitle("Расписание")
        .toolbar {
            ToolbarItem(placement: .largeSubtitle) {
                ScreenSubtitle(text: "Доброе утро, \(session.currentStudent.firstName)")
            }
            ToolbarItem(placement: .topBarTrailing) {
                Button("Уведомления", systemImage: "bell") {
                    // TODO: открыть экран 27 «Уведомления».
                }
            }
        }
        .sheet(item: $openedLesson) { lesson in
            LessonSheetView(lesson: lesson, status: statuses[lesson.id]) { newStatus in
                statuses[lesson.id] = newStatus
            }
            .presentationDetents([.medium, .large])
            .presentationDragIndicator(.visible)
        }
        .task {
            selectedDay = Calendar.current.startOfDay(for: session.now)
            await loadWeek()
        }
    }

    // MARK: - Пары выбранного дня

    private var lessonsSection: some View {
        VStack(alignment: .leading, spacing: Spacing.s) {
            HStack {
                Text(sectionTitle)
                    .font(.headline)
                Spacer()
                Text(TextFormatting.lessonsCount(selectedLessons.count))
                    .font(.footnote)
                    .foregroundStyle(.secondary)
            }

            if selectedLessons.isEmpty {
                Text("В этот день пар нет")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, Spacing.xl)
            } else {
                VStack(spacing: Spacing.m) {
                    ForEach(selectedLessons) { lesson in
                        Button {
                            openedLesson = lesson
                        } label: {
                            LessonCard(
                                lesson: lesson,
                                status: statuses[lesson.id],
                                hasNote: lessonsWithNotes.contains(lesson.id),
                                isNow: lesson.isNow(at: session.now)
                            )
                        }
                        .buttonStyle(.plain)
                    }
                }
            }
        }
    }

    private var selectedLessons: [Lesson] {
        weekLessons.filter { Calendar.current.isDate($0.start, inSameDayAs: selectedDay) }
    }

    private var sectionTitle: String {
        if Calendar.current.isDate(selectedDay, inSameDayAs: session.now) {
            return "Пары на сегодня"
        }
        return "Пары на \(selectedDay.formatted(.dateTime.day().month(.wide)))"
    }

    // MARK: - Неделя

    private var weekStart: Date {
        Calendar.current.dateInterval(of: .weekOfYear, for: session.now)?.start ?? session.now
    }

    private var weekDays: [Date] {
        (0..<7).compactMap { Calendar.current.date(byAdding: .day, value: $0, to: weekStart) }
    }

    private var lessonCounts: [Date: Int] {
        var counts: [Date: Int] = [:]
        for lesson in weekLessons {
            let day = Calendar.current.startOfDay(for: lesson.start)
            counts[day, default: 0] += 1
        }
        return counts
    }

    // MARK: - Загрузка

    private func loadWeek() async {
        guard let weekEnd = Calendar.current.date(byAdding: .day, value: 7, to: weekStart) else { return }

        do {
            weekLessons = try await services.schedule.lessons(groupID: session.group.id, from: weekStart, to: weekEnd)

            for lesson in weekLessons {
                let records = try await services.attendance.records(lessonID: lesson.id)
                if let myRecord = records.first(where: { $0.studentID == session.currentStudent.id }) {
                    statuses[lesson.id] = myRecord.status
                } else if lesson.start <= session.now {
                    statuses[lesson.id] = .notMarked
                }

                if try await services.schedule.note(lessonID: lesson.id) != nil {
                    lessonsWithNotes.insert(lesson.id)
                }
            }

            let students = try await services.group.students(groupID: session.group.id)
            birthdayStudents = students.filter { student in
                guard let birthday = student.birthday else { return false }
                let calendar = Calendar.current
                return calendar.component(.day, from: birthday) == calendar.component(.day, from: session.now)
                    && calendar.component(.month, from: birthday) == calendar.component(.month, from: session.now)
            }
        } catch {
            // TODO: показать пользователю ошибку загрузки.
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
