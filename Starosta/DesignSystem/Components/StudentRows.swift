//
//  StudentRows.swift
//  Starosta
//
//  Строки со студентами для List.
//  Figma: «Строка студента» 102:233, «Строка отметки» 104:448, «Строка заявки» 129:1960.
//

import SwiftUI

/// Студент в списке: аватар, ФИО и подпись. Растягивается на всю ширину,
/// поэтому справа можно поставить статус или метку:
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

/// Строка на экране отметки: нажатие на всю строку переключает «есть / нет».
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
            // Нажатие работает по всей строке, а не только по тексту.
            .contentShape(Rectangle())
        }
        // .plain — чтобы List не красил текст кнопки в синий.
        .buttonStyle(.plain)
    }
}

/// Заявка на вступление: «Принять» и серый крестик «Отклонить».
struct JoinRequestRow: View {
    let request: JoinRequest
    let onAccept: () -> Void
    let onDecline: () -> Void

    var body: some View {
        HStack(spacing: Spacing.m) {
            AvatarView(initials: request.student.initials)
            VStack(alignment: .leading, spacing: 0) {
                Text(request.student.shortName)
                    .font(.body)
                Text("Заявка \(dayAndTime(request.createdAt))")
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

    /// «сегодня в 09:40», «вчера в 21:15» или «5 декабря в 10:00».
    private func dayAndTime(_ date: Date) -> String {
        let time = date.formatted(date: .omitted, time: .shortened)
        if Calendar.current.isDateInToday(date) {
            return "сегодня в \(time)"
        }
        if Calendar.current.isDateInYesterday(date) {
            return "вчера в \(time)"
        }
        return "\(date.formatted(.dateTime.day().month(.wide))) в \(time)"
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
        JoinRequestRow(request: MockData.joinRequests[0], onAccept: {}, onDecline: {})
    }
    .listStyle(.insetGrouped)
}
