//
//  StudyGroup.swift
//  Starosta
//
//  Не Group: это имя уже занято вью из SwiftUI.
//

import Foundation

struct StudyGroup: Identifiable, Hashable {
    let id: String
    var name: String
    var university: String
    var inviteCode: String    // 6 символов, например «K7R2M9»
    var headmanID: String     // Student.id старосты
}

struct JoinRequest: Identifiable, Hashable {
    let id: String
    var groupID: String
    var student: Student
    var createdAt: Date
}
