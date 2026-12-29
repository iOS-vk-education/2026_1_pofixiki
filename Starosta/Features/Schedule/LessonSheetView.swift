//
//  LessonSheetView.swift
//  Starosta
//
//  Экран 08 «Шит пары» (Figma 126:1042).
//

import SwiftUI

struct LessonSheetView: View {
    let lesson: Lesson
    /// nil — пара ещё не прошла, статуса нет.
    let status: AttendanceStatus?
    var onStatusChanged: (AttendanceStatus) -> Void = { _ in }

    @Environment(\.services) private var services
    @Environment(AppSession.self) private var session
    @Environment(\.dismiss) private var dismiss

    @State private var note: Note?
    @State private var markedAt: Date?
    /// Копия `status`, которая меняется после отправки жалобы.
    @State private var shownStatus: AttendanceStatus?
    @State private var decision: AppealStatus?
    @State private var reason: String?
    @State private var checkedAppeal = false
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
            // Над заголовком системная полоска шита, под ней в макете отступ 16.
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
            // Без .plain кнопка в шите красится в цвет акцента.
            .buttonStyle(.plain)
            .accessibilityLabel("Закрыть")
        }
    }

    private var infoSection: some View {
        VStack(spacing: 0) {
            infoRow("Время", value: TextFormatting.timeRange(from: lesson.start, to: lesson.end))
            Divider().padding(.leading, Spacing.l)
            infoRow("Аудитория", value: lesson.room)
            Divider().padding(.leading, Spacing.l)
            infoRow("Преподаватель", value: TextFormatting.shortPersonName(lesson.teacher))
        }
        .cardBackground()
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
            .cardBackground()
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

                // Обжаловать можно только «Не был» (спека, раздел 10).
                if decision == .rejected {
                    Text("Жалоба отклонена").foregroundStyle(.secondary)
                    if let reason { Text(reason) }
                } else if decision == .accepted {
                    Text("Жалоба принята").foregroundStyle(.secondary)
                } else if status == .absent && checkedAppeal && decision == nil {
                    Button {
                        isAppealing = true
                    } label: {
                        Text("Обжаловать отметку")
                            .frame(maxWidth: .infinity)
                    }
                    .buttonStyle(.bordered)
                    .buttonBorderShape(.capsule)
                    .controlSize(.large)
                    .font(.headline)
                }
            }
            .padding(.horizontal, Spacing.l)
            .padding(.vertical, Spacing.m)
            .cardBackground()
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
            let studentID = session.currentStudent.id
            if let record = records.first(where: { $0.studentID == studentID }) {
                markedAt = record.markedAt
                if shownStatus != record.status {
                    shownStatus = record.status
                    onStatusChanged(record.status)
                }
                if record.status == .absent || record.status == .present {
                    let appeals = try await services.attendance.appeals(groupID: lesson.groupID)
                    let appeal = appeals.first { $0.lessonID == lesson.id && $0.studentID == studentID }
                    decision = appeal?.status
                    reason = appeal?.rejectionReason
                    checkedAppeal = true
                }
            }
        } catch {
            // TODO: показать пользователю ошибку загрузки.
            print("Не удалось загрузить пару: \(error)")
        }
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
