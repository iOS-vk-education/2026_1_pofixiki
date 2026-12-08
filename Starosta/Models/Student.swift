//
//  Student.swift
//  Starosta
//

import Foundation

struct Student: Identifiable, Hashable {
    let id: String
    var lastName: String
    var firstName: String
    var middleName: String?
    var role: Role
    var birthday: Date?

    /// «Иванов Пётр Сергеевич»
    var fullName: String {
        if let middleName {
            return "\(lastName) \(firstName) \(middleName)"
        }
        return "\(lastName) \(firstName)"
    }

    /// «Иванов Пётр»
    var shortName: String {
        "\(lastName) \(firstName)"
    }

    /// «Пётр Иванов»
    var displayName: String {
        "\(firstName) \(lastName)"
    }

    /// «ИП»
    var initials: String {
        let first = lastName.first.map { String($0) } ?? ""
        let second = firstName.first.map { String($0) } ?? ""
        return first + second
    }
}
