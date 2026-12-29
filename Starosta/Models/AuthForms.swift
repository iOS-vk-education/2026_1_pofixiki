//
//  AuthForms.swift
//  Starosta
//
//  Правила проверки полей входа и регистрации. Лежат отдельно от экранов,
//  чтобы правила были в одном месте и их можно было проверить тестами.
//

import Foundation

enum AuthRules {
    static let minPasswordLength = 8

    // TODO: заменить на полноценную проверку формата почты.
    static func isValidEmail(_ email: String) -> Bool {
        email.contains("@")
    }

    static func isValidPassword(_ password: String) -> Bool {
        password.count >= minPasswordLength
    }
}

/// Поля экрана регистрации, пока пользователь их заполняет.
struct SignUpForm {
    var lastName = ""
    var firstName = ""
    var middleName = ""
    var email = ""
    var password = ""

    var trimmedLastName: String {
        lastName.trimmingCharacters(in: .whitespaces)
    }

    var trimmedFirstName: String {
        firstName.trimmingCharacters(in: .whitespaces)
    }

    /// nil, если отчество не указано.
    var trimmedMiddleName: String? {
        let trimmed = middleName.trimmingCharacters(in: .whitespaces)
        return trimmed.isEmpty ? nil : trimmed
    }

    var isValid: Bool {
        !trimmedLastName.isEmpty
            && !trimmedFirstName.isEmpty
            && AuthRules.isValidEmail(email)
            && AuthRules.isValidPassword(password)
    }
}
