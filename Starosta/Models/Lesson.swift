//
//  Lesson.swift
//  Starosta
//

import Foundation

/// Одна пара в расписании группы.
struct Lesson: Identifiable, Hashable {
    let id: String
    var groupID: String
    var subject: String   // «Математический анализ»
    var type: LessonType
    var room: String      // «392 ГЗ»
    var teacher: String   // «Смирнов Алексей Викторович»
    var start: Date
    var end: Date

    /// Идёт ли пара в момент `date`.
    func isNow(at date: Date) -> Bool {
        start <= date && date < end
    }

    /// «10:50–12:25»
    var timeRange: String {
        "\(start.formatted(date: .omitted, time: .shortened))–\(end.formatted(date: .omitted, time: .shortened))"
    }
}

/// Заметка старосты к паре.
struct Note: Identifiable, Hashable {
    let id: String
    var lessonID: String
    var text: String
    var authorName: String   // «Пётр Иванов»
    var updatedAt: Date
}
