//
//  StudentRows.swift
//  Starosta
//
//  Figma: «Строка студента» 102:233, «Строка отметки» 104:448, «Строка заявки» 129:1960.
//

import SwiftUI

/// Растягивается на всю ширину, справа можно поставить статус:
/// `HStack { StudentRow(student: s); AttendanceStatusView(status: .present) }`.
struct StudentRow: View {
    let student: Student
    var subtitle: String? = nil

    var body: some View {
        HStack(spacing: Spacing.m) {
            AvatarView(initials: student.initials)
            VStack(alignment: .leading, spacing: 0) {
                Text(student.fullName)
                    .font(.body)
                if let subtitle {
                    Text(subtitle)
                        .font(.footnote)
                        .foregroundStyle(.secondary)
                }
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}

struct AttendanceMarkRow: View {
    let student: Student
    @Binding var isPresent: Bool

    var body: some View {
        Button {
            isPresent.toggle()
        } label: {
            HStack {
                StudentRow(student: student)
                AttendanceMark(isPresent: isPresent)
            }
            .contentShape(Rectangle())
        }
        // .plain — чтобы List не красил текст кнопки в синий.
        .buttonStyle(.plain)
    }
}

struct JoinRequestRow: View {
    let request: JoinRequest
    let now: Date
    let onAccept: () -> Void
    let onDecline: () -> Void

    var body: some View {
        HStack(spacing: Spacing.m) {
            AvatarView(initials: request.student.initials)
            VStack(alignment: .leading, spacing: 0) {
                Text(request.student.shortName)
                    .font(.body)
                Text(TextFormatting.dayCommaTime(request.createdAt, now: now))
                    .font(.footnote)
                    .foregroundStyle(.secondary)
            }
            .frame(maxWidth: .infinity, alignment: .leading)

            Button("Принять", action: onAccept)
                .buttonStyle(.borderedProminent)
                .buttonBorderShape(.capsule)
                .controlSize(.small)

            Button(action: onDecline) {
                Image(systemName: "xmark")
            }
            .buttonStyle(.bordered)
            .buttonBorderShape(.circle)
            .controlSize(.small)
            .tint(.secondary)
            .accessibilityLabel("Отклонить")
        }
        // Чтобы в List нажимались кнопки, а не вся строка.
        .buttonStyle(.borderless)
    }
}

#Preview {
    @Previewable @State var isPresent = true
    let student = MockData.students[10]

    List {
        HStack {
            StudentRow(student: student, subtitle: "Пропусков: 3")
            AttendanceStatusView(status: .notMarked)
        }
        StudentRow(student: MockData.students[12], subtitle: "Пропусков: 6")
        AttendanceMarkRow(student: student, isPresent: $isPresent)
        JoinRequestRow(request: MockData.joinRequests[0], now: MockData.now, onAccept: {}, onDecline: {})
    }
    .listStyle(.insetGrouped)
}
