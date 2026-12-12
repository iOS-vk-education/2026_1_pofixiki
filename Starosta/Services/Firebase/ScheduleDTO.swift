//
//  ScheduleDTO.swift
//  Starosta
//
//  Документы lessons/{id} и notes/{lessonID} в Firestore. Схема — docs/Firebase.md.
//

import Foundation

struct LessonDTO: Codable {
    let groupID: String
    let subject: String
    let type: String
    let room: String
    let teacher: String
    let start: Date
    let end: Date
}

/// id заметки — id пары: у пары одна заметка старосты.
struct NoteDTO: Codable {
    let text: String
    let authorName: String
    let updatedAt: Date
}

enum ScheduleMapper {
    static func map(_ dto: LessonDTO, id: String) -> Lesson {
        Lesson(
            id: id,
            groupID: dto.groupID,
            subject: dto.subject,
            type: LessonType(rawValue: dto.type) ?? .lecture,
            room: dto.room,
            teacher: dto.teacher,
            start: dto.start,
            end: dto.end
        )
    }

    static func map(_ dto: NoteDTO, lessonID: String) -> Note {
        Note(id: lessonID, lessonID: lessonID, text: dto.text, authorName: dto.authorName, updatedAt: dto.updatedAt)
    }
}
