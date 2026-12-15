//
//  Enums.swift
//  Starosta
//

import Foundation

enum AttendanceStatus: String, CaseIterable {
    case present
    case absent
    case appealed
    case notMarked

    var title: String {
        switch self {
        case .present: "Был"
        case .absent: "Не был"
        case .appealed: "Обжалована"
        case .notMarked: "Не отмечен"
        }
    }
}

enum Role: String, CaseIterable {
    case student
    case headman      // староста
    case deputy       // заместитель старосты
    case unionLeader  // профорг

    var title: String {
        switch self {
        case .student: "Студент"
        case .headman: "Староста"
        case .deputy: "Заместитель"
        case .unionLeader: "Профорг"
        }
    }

    var canManageAttendance: Bool {
        self == .headman || self == .deputy
    }
}

enum LessonType: String, CaseIterable {
    case lecture
    case seminar
    case lab

    var title: String {
        switch self {
        case .lecture: "Лекция"
        case .seminar: "Семинар"
        case .lab: "Лабораторная"
        }
    }
}

enum WeekParity: String {
    case odd
    case even

    var title: String {
        switch self {
        case .odd: "Нечётная неделя"
        case .even: "Чётная неделя"
        }
    }
}

enum AppealStatus: String {
    case pending
    case accepted
    case rejected
}
