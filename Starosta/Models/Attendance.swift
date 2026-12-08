//
//  Attendance.swift
//  Starosta
//

import Foundation

struct Attendance: Identifiable, Hashable {
    let id: String
    var lessonID: String
    var studentID: String
    var status: AttendanceStatus
    var markedAt: Date?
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
