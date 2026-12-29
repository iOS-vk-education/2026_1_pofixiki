//
//  GroupDTO.swift
//  Starosta
//
//  Документы groups/{id} и joinRequests/{uid} в Firestore. Схема — docs/Firebase.md.
//

import Foundation

struct GroupDTO: Codable {
    let name: String
    let university: String
    let inviteCode: String
    let headmanID: String
    let oddWeekStart: Date
}

/// id заявки — uid студента: у студента может быть только одна заявка.
struct JoinRequestDTO: Codable {
    let groupID: String
    let lastName: String
    let firstName: String
    let middleName: String?
    let createdAt: Date
}

enum GroupMapper {
    static func map(_ dto: GroupDTO, id: String) -> StudyGroup {
        StudyGroup(
            id: id,
            name: dto.name,
            university: dto.university,
            inviteCode: dto.inviteCode,
            headmanID: dto.headmanID,
            oddWeekStart: dto.oddWeekStart
        )
    }

    static func dto(from group: StudyGroup) -> GroupDTO {
        GroupDTO(
            name: group.name,
            university: group.university,
            inviteCode: group.inviteCode,
            headmanID: group.headmanID,
            oddWeekStart: group.oddWeekStart
        )
    }

    static func map(_ dto: JoinRequestDTO, studentID: String) -> JoinRequest {
        let student = Student(id: studentID, lastName: dto.lastName, firstName: dto.firstName,
                              middleName: dto.middleName, role: .student, birthday: nil)
        return JoinRequest(id: studentID, groupID: dto.groupID, student: student, createdAt: dto.createdAt)
    }

    static func dto(groupID: String, student: Student, createdAt: Date) -> JoinRequestDTO {
        JoinRequestDTO(
            groupID: groupID,
            lastName: student.lastName,
            firstName: student.firstName,
            middleName: student.middleName,
            createdAt: createdAt
        )
    }
}
