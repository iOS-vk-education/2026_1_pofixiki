//
//  Enums.swift
//  Starosta
//
//  Перечисления, которые используют сразу несколько моделей.
//

import Foundation

/// Статус посещения студентом одной пары.
enum AttendanceStatus: String, CaseIterable {
    case present     // был
    case absent      // не был
    case appealed    // студент обжаловал отметку «не был»
    case notMarked   // староста ещё не отметил

    var title: String {
        switch self {
        case .present: "Был"
        case .absent: "Не был"
        case .appealed: "Обжалована"
        case .notMarked: "Не отмечен"
        }
    }
}

/// Роль пользователя в группе. От неё зависят вкладки и доступные действия.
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

    /// Староста и заместитель видят журнал и отмечают посещаемость.
    var canManageAttendance: Bool {
        self == .headman || self == .deputy
    }
}

/// Тип занятия: от него зависит цвет точки в теге.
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

/// Чётность недели (показывается тегом в шапке ленты дней).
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

/// Состояние жалобы на отметку.
enum AppealStatus: String {
    case pending   // ждёт решения старосты
    case accepted  // староста исправил отметку на «Был»
    case rejected  // староста оставил «Не был»
}
