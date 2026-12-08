//
//  LessonSheetView.swift
//  Starosta
//
//  Экран 08 «Шит пары» (Figma 126:1042). Открывается нажатием на карточку пары.
//  Время, аудитория, преподаватель, заметка старосты и статус посещения.
//  При статусе «Не был» можно обжаловать отметку (экран 09).
//

import SwiftUI

struct LessonSheetView: View {
    let lesson: Lesson
    /// Статус текущего пользователя на паре. nil — пара ещё не прошла.
    let status: AttendanceStatus?
    /// Вызывается, когда статус поменялся (например, после жалобы), чтобы обновить расписание.
    var onStatusChanged: (AttendanceStatus) -> Void = { _ in }

    @Environment(\.services) private var services
    @Environment(AppSession.self) private var session
    @Environment(\.dismiss) private var dismiss

    @State private var note: Note?
    @State private var markedAt: Date?
    /// Статус, который показываем. Сначала берём из `status`, после жалобы меняем на «Обжалована».
    @State private var shownStatus: AttendanceStatus?
    /// Открыт ли экран 09 «Обжалование».
    @State private var isAppealing = false

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: Spacing.l) {
                header
                infoSection
                if let note {
                    noteSection(note)
                }
                if let shownStatus {
                    attendanceSection(shownStatus)
                }
            }
            .padding(.horizontal, Spacing.l)
            // Сверху больше: над заголовком висит полоска шита (как в макете, 16 под ней).
            .padding(.top, Spacing.xl)
            .padding(.bottom, Spacing.l)
        }
        .background(Color(.systemGroupedBackground))
        .sheet(isPresented: $isAppealing) {
            AppealView(lesson: lesson) {
                shownStatus = .appealed
                onStatusChanged(.appealed)
            }
        }
        .task {
            shownStatus = status
            await load()
        }
    }

    // MARK: - Части экрана

    /// Предмет, тип занятия, дата и кнопка закрытия.
    private var header: some View {
        HStack(alignment: .top, spacing: Spacing.m) {
            VStack(alignment: .leading, spacing: Spacing.s) {
                Text(lesson.subject)
                    .font(.title2.bold())
                HStack(spacing: Spacing.s) {
                    LessonTypeTag(type: lesson.type)
                    Text(TextFormatting.weekdayAndDate(lesson.start))
                        .font(.footnote)
                        .foregroundStyle(.secondary)
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)

            Button {
                dismiss()
            } label: {
                Image(systemName: "xmark")
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(.secondary)
                    .frame(width: 32, height: 32)
                    .background(Color(.tertiarySystemFill), in: Circle())
            }
            // .plain — иначе кнопка в шите красится в синий.
            .buttonStyle(.plain)
            .accessibilityLabel("Закрыть")
        }
    }

    /// Время, аудитория и преподаватель — как строки списка Inset Grouped.
    private var infoSection: some View {
        VStack(spacing: 0) {
            infoRow("Время", value: lesson.timeRange)
            Divider().padding(.leading, Spacing.l)
            infoRow("Аудитория", value: lesson.room)
            Divider().padding(.leading, Spacing.l)
            infoRow("Преподаватель", value: TextFormatting.shortPersonName(lesson.teacher))
        }
        .background(Color(.secondarySystemGroupedBackground),
                    in: RoundedRectangle(cornerRadius: Radius.lg))
    }

    private func infoRow(_ title: String, value: String) -> some View {
        LabeledContent(title, value: value)
            .font(.body)
            .padding(.horizontal, Spacing.l)
            .padding(.vertical, Spacing.m)
    }

    private func noteSection(_ note: Note) -> some View {
        VStack(alignment: .leading, spacing: Spacing.s) {
            SectionTitle(text: "Заметка старосты")
            VStack(alignment: .leading, spacing: Spacing.xs) {
                Text(note.text)
                    .font(.body)
                Text("\(note.authorName), \(TextFormatting.dayAndTime(note.updatedAt, now: session.now))")
                    .font(.footnote)
                    .foregroundStyle(.secondary)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(.horizontal, Spacing.l)
            .padding(.vertical, Spacing.m)
            .background(Color(.secondarySystemGroupedBackground),
                        in: RoundedRectangle(cornerRadius: Radius.lg))
        }
    }

    private func attendanceSection(_ status: AttendanceStatus) -> some View {
        VStack(alignment: .leading, spacing: Spacing.s) {
            SectionTitle(text: "Посещение")
            VStack(spacing: Spacing.m) {
                HStack(spacing: Spacing.m) {
                    AttendanceStatusView(status: status)
                    VStack(alignment: .leading, spacing: 0) {
                        Text(statusText(status))
                            .font(.body)
                        if let markedAt {
                            Text("Отметил староста в \(TextFormatting.time(markedAt))")
                                .font(.footnote)
                                .foregroundStyle(.secondary)
                        }
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                }

                // Обжаловать можно только отметку «Не был» (спека, раздел 10).
                if status == .absent {
                    Button {
                        isAppealing = true
                    } label: {
                        Text("Обжаловать отметку")
                            .frame(maxWidth: .infinity)
                    }
                    .buttonStyle(.bordered)
                    .buttonBorderShape(.capsule)
                    .controlSize(.large)
                    .font(.headline)  // в макете текст кнопок — Headline
                }
            }
            .padding(.horizontal, Spacing.l)
            .padding(.vertical, Spacing.m)
            .background(Color(.secondarySystemGroupedBackground),
                        in: RoundedRectangle(cornerRadius: Radius.lg))
        }
    }

    private func statusText(_ status: AttendanceStatus) -> String {
        switch status {
        case .present: "Был на паре"
        case .absent: "Не был на паре"
        case .appealed: "Отметка обжалована"
        case .notMarked: "Ещё не отмечен"
        }
    }

    // MARK: - Загрузка

    private func load() async {
        do {
            note = try await services.schedule.note(lessonID: lesson.id)
            let records = try await services.attendance.records(lessonID: lesson.id)
            markedAt = records.first { $0.studentID == session.currentStudent.id }?.markedAt
        } catch {
            print("Не удалось загрузить пару: \(error)")
        }
    }
}

/// Серый заголовок группы над карточкой: «Заметка старосты», «Посещение».
struct SectionTitle: View {
    let text: String

    var body: some View {
        Text(text)
            .font(.footnote)
            .foregroundStyle(.secondary)
            .padding(.leading, Spacing.l)
    }
}

#Preview {
    Color.clear
        .sheet(isPresented: .constant(true)) {
            LessonSheetView(lesson: MockData.lessons[0], status: .absent)
                .presentationDetents([.medium, .large])
                .presentationDragIndicator(.visible)
        }
        .environment(AppSession())
}
