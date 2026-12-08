//
//  CurrentLessonCard.swift
//  Starosta
//
//  Карточка идущей пары в журнале старосты. Figma: «Текущая пара (староста)» 103:226.
//

import SwiftUI

struct CurrentLessonCard: View {
    let lesson: Lesson
    let markedCount: Int
    let totalCount: Int
    /// Что сделать по кнопке «Отметить присутствующих».
    let onMark: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: Spacing.xs) {
            Text("Идёт сейчас, \(lesson.timeRange)")
                .font(.footnote)
                .foregroundStyle(.secondary)
            Text(lesson.subject)
                .font(.headline)
            HStack(spacing: Spacing.s) {
                Text(lesson.room)
                    .font(.caption)
                    .foregroundStyle(.secondary)
                LessonTypeTag(type: lesson.type)
            }

            HStack {
                Text("Отмечено")
                Spacer()
                Text("\(markedCount) из \(totalCount)")
            }
            .font(.footnote)
            .foregroundStyle(.secondary)
            .padding(.top, Spacing.s)

            ProgressView(value: Double(markedCount), total: Double(max(totalCount, 1)))

            Button(action: onMark) {
                Text("Отметить присутствующих")
                    .frame(maxWidth: .infinity)
            }
            .buttonStyle(.borderedProminent)
            .buttonBorderShape(.capsule)
            .controlSize(.large)
            .font(.headline)  // в макете текст кнопок — Headline
            .padding(.top, Spacing.l)
        }
        .padding(Spacing.l)
        .background(Color(.secondarySystemGroupedBackground),
                    in: RoundedRectangle(cornerRadius: Radius.lg))
    }
}

#Preview {
    CurrentLessonCard(lesson: MockData.lessons[1], markedCount: 18, totalCount: 25, onMark: {})
        .padding(Spacing.l)
        .background(Color(.systemGroupedBackground))
}
