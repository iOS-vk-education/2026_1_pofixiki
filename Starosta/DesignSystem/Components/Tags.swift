//
//  Tags.swift
//  Starosta
//
//  Figma: «Метка» 100:225, «Тег типа занятия» 93:249, «Тег недели» 97:248,
//  «Индикатор заметки» 96:412.
//

import SwiftUI

struct TagLabel: View {
    let text: String

    var body: some View {
        Text(text)
            .font(.caption.weight(.semibold))
            .foregroundStyle(.secondary)
            .padding(.horizontal, Spacing.s)
            .padding(.vertical, Spacing.xs)
            .background(Color(.tertiarySystemFill), in: Capsule())
    }
}

struct LessonTypeTag: View {
    let type: LessonType

    var body: some View {
        HStack(spacing: Spacing.xs) {
            Circle()
                .fill(type.color)
                .frame(width: 6, height: 6)
            Text(type.title)
                .font(.caption.weight(.semibold))
                .foregroundStyle(.secondary)
        }
        .padding(.horizontal, Spacing.s)
        .padding(.vertical, Spacing.xs)
        .background(Color(.tertiarySystemFill), in: Capsule())
    }
}

struct WeekParityTag: View {
    let parity: WeekParity

    var body: some View {
        TagLabel(text: parity.title)
    }
}

struct NoteIndicator: View {
    var body: some View {
        Image(systemName: "doc.text")
            .font(.caption)
            .foregroundStyle(.secondary)
            .frame(width: 24, height: 24)
            .background(Color(.tertiarySystemFill), in: Capsule())
            .accessibilityLabel("Есть заметка")
    }
}

extension LessonType {
    var color: Color {
        switch self {
        case .lecture: .lessonLecture
        case .seminar: .lessonSeminar
        case .lab: .lessonLab
        }
    }
}

#Preview {
    VStack(alignment: .leading, spacing: Spacing.m) {
        TagLabel(text: "ИУ1-73")
        HStack {
            LessonTypeTag(type: .lecture)
            LessonTypeTag(type: .seminar)
            LessonTypeTag(type: .lab)
        }
        HStack {
            WeekParityTag(parity: .odd)
            WeekParityTag(parity: .even)
            NoteIndicator()
        }
    }
    .padding()
}
