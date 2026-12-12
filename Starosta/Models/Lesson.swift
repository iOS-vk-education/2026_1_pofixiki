//
//  Lesson.swift
//  Starosta
//

import Foundation

struct Lesson: Identifiable, Hashable {
    let id: String
    let groupID: String
    let subject: String
    let type: LessonType
    let room: String
    let teacher: String
    let start: Date
    let end: Date

    func isNow(at date: Date) -> Bool {
        start <= date && date < end
    }
}

/// Заметка старосты к паре.
struct Note: Identifiable, Hashable {
    let id: String
    let lessonID: String
    let text: String
    let authorName: String
    let updatedAt: Date
}
