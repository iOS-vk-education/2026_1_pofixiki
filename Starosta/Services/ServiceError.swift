//
//  ServiceError.swift
//  Starosta
//
//  Ошибки сервисов с текстом для пользователя. Экран показывает
//  error.localizedDescription и не знает, откуда пришли данные.
//

import Foundation

enum ServiceError: LocalizedError {
    case invalidCredentials
    case emailTaken
    case invalidEmail
    case weakPassword
    case profileNotFound
    case groupNotFound
    case permissionDenied
    case network
    case unknown

    var errorDescription: String? {
        switch self {
        case .invalidCredentials: "Неверная почта или пароль."
        case .emailTaken: "Эта почта уже зарегистрирована."
        case .invalidEmail: "Почта выглядит неправильно."
        case .weakPassword: "Слишком простой пароль."
        case .profileNotFound: "Профиль не найден. Попробуйте зарегистрироваться заново."
        case .groupNotFound: "Группа не найдена."
        case .permissionDenied: "Нет доступа к данным."
        case .network: "Нет связи с сервером. Проверьте интернет."
        case .unknown: "Что-то пошло не так. Попробуйте ещё раз."
        }
    }
}
