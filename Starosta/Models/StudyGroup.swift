//
//  StudyGroup.swift
//  Starosta
//
//  Не Group: это имя уже занято вью из SwiftUI.
//

import Foundation

struct StudyGroup: Identifiable, Hashable {
    let id: String
    let name: String
    let university: String
    let inviteCode: String    // 6 символов, например «K7R2M9»
    let headmanID: String     // Student.id старосты
}

struct JoinRequest: Identifiable, Hashable {
    let id: String
    let groupID: String
    let student: Student
    let createdAt: Date
}
