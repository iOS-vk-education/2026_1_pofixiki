//
//  Lesson.swift
//  Starosta
//

import Foundation

struct Lesson: Identifiable, Hashable {
    let id: String
    var groupID: String
    var subject: String
    var type: LessonType
    var room: String
    var teacher: String
    var start: Date
    var end: Date

    func isNow(at date: Date) -> Bool {
        start <= date && date < end
    }
}

/// Заметка старосты к паре.
struct Note: Identifiable, Hashable {
    let id: String
    var lessonID: String
    var text: String
    var authorName: String
    var updatedAt: Date
}
