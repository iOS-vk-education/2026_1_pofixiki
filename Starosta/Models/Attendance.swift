//
//  Attendance.swift
//  Starosta
//

import Foundation

struct Attendance: Identifiable, Hashable {
    let id: String
    let lessonID: String
    let studentID: String
    let status: AttendanceStatus
    let markedAt: Date?
}

/// Жалоба студента на отметку «Не был».
struct Appeal: Identifiable, Hashable {
    let id: String
    let lessonID: String
    let studentID: String
    let comment: String
    let createdAt: Date
    let status: AppealStatus
    var rejectionReason: String? = nil
}
