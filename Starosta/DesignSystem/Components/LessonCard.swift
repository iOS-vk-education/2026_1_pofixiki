//
//  LessonCard.swift
//  Starosta
//
//  Карточка пары в расписании. Figma: «Карточка пары» 80:73.
//  Слева время, в центре предмет, преподаватель и теги, справа статус посещения.
//  Идущая сейчас пара обведена синей рамкой, время начала синее.
//

import SwiftUI

struct LessonCard: View {
    let lesson: Lesson
    /// nil — статуса нет (пара ещё не прошла).
    let status: AttendanceStatus?
    let hasNote: Bool
    let isNow: Bool

    var body: some View {
        HStack(spacing: Spacing.m) {
            timeColumn

            VStack(alignment: .leading, spacing: Spacing.xs) {
                Text(lesson.subject)
                    .font(.headline)
                Text(lesson.teacher)
                    .font(.subheadline)
                    .foregroundStyle(.secondary)

                HStack(spacing: Spacing.s) {
                    Text(lesson.room)
                        .font(.caption)
                        .foregroundStyle(.secondary)
                    LessonTypeTag(type: lesson.type)
                    if hasNote {
                        NoteIndicator()
                    }
                }
                .padding(.top, Spacing.xs)
            }
            .frame(maxWidth: .infinity, alignment: .leading)

            if let status {
                AttendanceStatusView(status: status)
            }
        }
        .padding(Spacing.l)
        .background(Color(.secondarySystemGroupedBackground),
                    in: RoundedRectangle(cornerRadius: Radius.lg))
        .overlay {
            if isNow {
                RoundedRectangle(cornerRadius: Radius.lg)
                    .stroke(Color.accentColor, lineWidth: 2)
            }
        }
        // VoiceOver читает карточку целиком, а не каждый текст по отдельности.
        .accessibilityElement(children: .combine)
    }

    private var timeColumn: some View {
        VStack(alignment: .leading, spacing: Spacing.xs) {
            Text(lesson.start, format: .dateTime.hour().minute())
                .font(.subheadline)
                .foregroundStyle(isNow ? Color.accentColor : Color.primary)
            Text(lesson.end, format: .dateTime.hour().minute())
                .font(.footnote)
                .foregroundStyle(.secondary)
        }
        .frame(minWidth: 48, alignment: .leading)
    }
}

#Preview {
    ScrollView {
        VStack(spacing: Spacing.m) {
            LessonCard(lesson: MockData.lessons[0], status: .absent, hasNote: true, isNow: false)
            LessonCard(lesson: MockData.lessons[1], status: .notMarked, hasNote: true, isNow: true)
            LessonCard(lesson: MockData.lessons[2], status: nil, hasNote: false, isNow: false)
        }
        .padding(Spacing.l)
    }
    .background(Color(.systemGroupedBackground))
}
