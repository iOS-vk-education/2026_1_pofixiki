//
//  LessonCard.swift
//  Starosta
//
//  Карточка пары в расписании. Figma: «Карточка пары» 80:73.
//

import SwiftUI

struct LessonCard: View {
    let lesson: Lesson
    /// nil — пара ещё не прошла, статуса нет.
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
        .cardBackground()
        .overlay {
            if isNow {
                RoundedRectangle(cornerRadius: Radius.lg)
                    .strokeBorder(Color.accentColor, lineWidth: 2)
            }
        }
        .accessibilityElement(children: .combine)
    }

    private var timeColumn: some View {
        VStack(alignment: .leading, spacing: 0) {
            Text(TextFormatting.time(lesson.start))
                .font(.subheadline)
                .foregroundStyle(isNow ? Color.accentColor : Color.primary)
            Text(TextFormatting.time(lesson.end))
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
