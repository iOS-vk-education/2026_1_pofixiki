//
//  Student.swift
//  Starosta
//

import Foundation

struct Student: Identifiable, Hashable {
    let id: String
    var lastName: String
    var firstName: String
    var middleName: String?   // отчества может не быть
    var role: Role
    var birthday: Date?

    /// «Иванов Пётр Сергеевич» — для списков группы и отметок.
    var fullName: String {
        if let middleName {
            return "\(lastName) \(firstName) \(middleName)"
        }
        return "\(lastName) \(firstName)"
    }

    /// «Иванов Пётр» — для строки заявки.
    var shortName: String {
        "\(lastName) \(firstName)"
    }

    /// «Пётр Иванов» — для подписей вроде автора заметки.
    var displayName: String {
        "\(firstName) \(lastName)"
    }

    /// «ИП» — для аватара.
    var initials: String {
        let first = lastName.first.map { String($0) } ?? ""
        let second = firstName.first.map { String($0) } ?? ""
        return first + second
    }
}
