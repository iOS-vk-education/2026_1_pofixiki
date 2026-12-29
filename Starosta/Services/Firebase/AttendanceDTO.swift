//
//  AttendanceDTO.swift
//  Starosta
//
//  Документы attendance/{lessonID_studentID} и appeals/{lessonID_studentID} в Firestore.
//  У студента на паре одна отметка и не больше одной жалобы. Схема — docs/Firebase.md.
//

import Foundation

struct AttendanceDTO: Codable {
    let lessonID: String
    let studentID: String
    let status: String
    let markedAt: Date?
}

struct AppealDTO: Codable {
    let lessonID: String
    let groupID: String
    let studentID: String
    let comment: String
    let createdAt: Date
    var rejectionReason: String? = nil
    let status: String
}

enum AttendanceMapper {
    static func documentID(lessonID: String, studentID: String) -> String {
        "\(lessonID)_\(studentID)"
    }

    static func map(_ dto: AttendanceDTO, id: String) -> Attendance {
        Attendance(
            id: id,
            lessonID: dto.lessonID,
            studentID: dto.studentID,
            status: AttendanceStatus(rawValue: dto.status) ?? .notMarked,
            markedAt: dto.markedAt
        )
    }

    static func dto(from record: Attendance) -> AttendanceDTO {
        AttendanceDTO(
            lessonID: record.lessonID,
            studentID: record.studentID,
            status: record.status.rawValue,
            markedAt: record.markedAt
        )
    }

    static func map(_ dto: AppealDTO, id: String) -> Appeal {
        Appeal(
            id: id,
            lessonID: dto.lessonID,
            studentID: dto.studentID,
            comment: dto.comment,
            createdAt: dto.createdAt,
            status: AppealStatus(rawValue: dto.status) ?? .pending, rejectionReason: dto.rejectionReason
        )
    }
}
