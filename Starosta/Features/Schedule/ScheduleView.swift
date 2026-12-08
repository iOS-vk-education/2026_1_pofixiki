//
//  ScheduleView.swift
//  Starosta
//
//  Экран 07 «Расписание» (Figma 118:28).
//  Лента дней недели, баннер дня рождения и пары выбранного дня.
//  Нажатие на карточку открывает шит пары (экран 08).
//

import SwiftUI

struct ScheduleView: View {
    @Environment(\.services) private var services
    @Environment(AppSession.self) private var session

    /// Все пары недели. Пары выбранного дня берём из этого списка.
    @State private var weekLessons: [Lesson] = []
    /// Статус текущего пользователя на каждой паре: [id пары: статус].
    @State private var statuses: [String: AttendanceStatus] = [:]
    /// id пар, у которых есть заметка.
    @State private var lessonsWithNotes: Set<String> = []
    /// У кого из группы сегодня день рождения.
    @State private var birthdayStudents: [Student] = []
    /// Пара, у которой открыт шит. nil — шит закрыт.
    @State private var openedLesson: Lesson?
    /// Выбранный в ленте день (начало суток).
    @State private var selectedDay: Date = Calendar.current.startOfDay(for: MockData.now)

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: Spacing.xl) {
                WeekStripView(
                    days: weekDays,
                    today: session.now,
                    parity: MockData.weekParity,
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
            // Свой подзаголовок под крупным заголовком (iOS 26). Системный .navigationSubtitle
            // слишком мелкий и сливается с заголовком.
            ToolbarItem(placement: .largeSubtitle) {
                ScreenSubtitle(text: "Доброе утро, \(session.currentStudent.firstName)")
            }
            ToolbarItem(placement: .topBarTrailing) {
                Button("Уведомления", systemImage: "bell") {
                    // Тут откроется экран 27 «Уведомления».
                }
            }
        }
        // Шит пары (экран 08): открывается, когда openedLesson становится не nil.
        .sheet(item: $openedLesson) { lesson in
            LessonSheetView(lesson: lesson, status: statuses[lesson.id]) { newStatus in
                statuses[lesson.id] = newStatus
            }
                .presentationDetents([.medium, .large])
                .presentationDragIndicator(.visible)
        }
        .task {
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

    /// «Пары на сегодня» или «Пары на 9 декабря».
    private var sectionTitle: String {
        if Calendar.current.isDate(selectedDay, inSameDayAs: session.now) {
            return "Пары на сегодня"
        }
        return "Пары на \(selectedDay.formatted(.dateTime.day().month(.wide)))"
    }

    // MARK: - Неделя

    /// 7 дней недели, начиная с понедельника.
    private var weekDays: [Date] {
        (0..<7).compactMap { Calendar.current.date(byAdding: .day, value: $0, to: MockData.weekStart) }
    }

    /// Сколько пар в каждый день недели — для точек в ленте.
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
        guard let weekEnd = Calendar.current.date(byAdding: .day, value: 7, to: MockData.weekStart) else { return }

        do {
            weekLessons = try await services.schedule.lessons(
                groupID: session.group.id, from: MockData.weekStart, to: weekEnd)

            for lesson in weekLessons {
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

            let students = try await services.group.students(groupID: session.group.id)
            birthdayStudents = students.filter { student in
                guard let birthday = student.birthday else { return false }
                let calendar = Calendar.current
                return calendar.component(.day, from: birthday) == calendar.component(.day, from: session.now)
                    && calendar.component(.month, from: birthday) == calendar.component(.month, from: session.now)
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
