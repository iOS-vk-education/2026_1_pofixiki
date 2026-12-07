//
//  StudyGroup.swift
//  Starosta
//
//  Называется StudyGroup, а не Group: в SwiftUI уже есть вью Group.
//

import Foundation

struct StudyGroup: Identifiable, Hashable {
    let id: String
    var name: String          // «ИУ1-73»
    var university: String    // «Технический университет»
    var inviteCode: String    // 6 символов, например «K7R2M9»
    var headmanID: String     // id старосты (Student.id)
}

/// Заявка на вступление в группу. Пока её не принял староста, расписание группы закрыто.
struct JoinRequest: Identifiable, Hashable {
    let id: String
    var groupID: String
    var student: Student
    var createdAt: Date
}
