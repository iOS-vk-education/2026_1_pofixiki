//
//  StudentDTO.swift
//  Starosta
//
//  Документ students/{uid} в Firestore. id документа — uid из Firebase Auth,
//  поэтому в самом документе его нет. Схема — docs/Firebase.md.
//

import Foundation

struct StudentDTO: Codable {
    let lastName: String
    let firstName: String
    let middleName: String?
    let role: String
    let birthday: Date?
    let groupID: String?
}

enum StudentMapper {
    static func map(_ dto: StudentDTO, id: String) -> Student {
        Student(
            id: id,
            lastName: dto.lastName,
            firstName: dto.firstName,
            middleName: dto.middleName,
            role: Role(rawValue: dto.role) ?? .student,
            birthday: dto.birthday,
            groupID: dto.groupID
        )
    }

    static func dto(from student: Student) -> StudentDTO {
        StudentDTO(
            lastName: student.lastName,
            firstName: student.firstName,
            middleName: student.middleName,
            role: student.role.rawValue,
            birthday: student.birthday,
            groupID: student.groupID
        )
    }
}
