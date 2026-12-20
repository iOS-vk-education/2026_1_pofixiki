//
//  StudyGroup.swift
//  Starosta
//
//  Не Group: это имя уже занято вью из SwiftUI.
//

import Foundation

struct StudyGroup: Identifiable, Hashable {
    let id: String
    let name: String
    let university: String
    let inviteCode: String    // 6 символов, например «K7R2M9»
    let headmanID: String     // Student.id старосты
    /// Понедельник любой нечётной недели: от него считается чётность.
    let oddWeekStart: Date

    /// Считаем, сколько недель между понедельниками, а не между самими датами:
    /// иначе среда перед `oddWeekStart` дала бы 0 недель и попала бы в нечётную.
    /// Дни делим на 7 с округлением, чтобы разница в часовых поясах не сдвигала неделю.
    func weekParity(at date: Date) -> WeekParity {
        let calendar = Calendar(identifier: .iso8601)
        let monday = calendar.dateInterval(of: .weekOfYear, for: date)?.start ?? date
        let days = calendar.dateComponents([.day], from: oddWeekStart, to: monday).day ?? 0
        let weeks = Int((Double(days) / 7).rounded())
        return weeks.isMultiple(of: 2) ? .odd : .even
    }

    /// Староста при создании группы говорит, какая неделя идёт сейчас.
    /// Отсюда находим понедельник нечётной недели: этой или прошлой.
    static func oddWeekStart(currentParity: WeekParity, now: Date) -> Date {
        // В календаре ISO 8601 неделя начинается с понедельника.
        let calendar = Calendar(identifier: .iso8601)
        let monday = calendar.dateInterval(of: .weekOfYear, for: now)?.start ?? now
        if currentParity == .odd {
            return monday
        }
        return calendar.date(byAdding: .weekOfYear, value: -1, to: monday) ?? monday
    }

    /// Шесть символов без похожих 0/O и 1/I, например «K7R2M9».
    static func makeInviteCode() -> String {
        let symbols = Array("ABCDEFGHJKLMNPQRSTUVWXYZ23456789")
        return String((0..<6).map { _ in symbols.randomElement() ?? "A" })
    }
}

struct JoinRequest: Identifiable, Hashable {
    let id: String
    let groupID: String
    let student: Student
    let createdAt: Date
}
