//
//  Attendance.swift
//  Starosta
//

import Foundation

/// Отметка одного студента на одной паре.
struct Attendance: Identifiable, Hashable {
    let id: String
    var lessonID: String
    var studentID: String
    var status: AttendanceStatus
    var markedAt: Date?   // когда староста поставил отметку
}

/// Жалоба студента на отметку «Не был».
struct Appeal: Identifiable, Hashable {
    let id: String
    var lessonID: String
    var studentID: String
    var comment: String
    var createdAt: Date
    var status: AppealStatus
}
