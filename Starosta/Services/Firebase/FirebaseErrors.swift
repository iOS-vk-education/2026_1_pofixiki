//
//  FirebaseErrors.swift
//  Starosta
//

import FirebaseAuth
import FirebaseFirestore

extension ServiceError {
    /// Переводит ошибку Firebase Auth или Firestore в ServiceError.
    init(firebase error: Error) {
        if let error = error as? ServiceError {
            self = error
            return
        }

        let nsError = error as NSError
        if nsError.domain == AuthErrors.domain, let code = AuthErrorCode(rawValue: nsError.code) {
            switch code {
            // При включённой защите от перебора почт Firebase отвечает invalidCredential
            // и на неверный пароль, и на несуществующую почту.
            case .wrongPassword, .userNotFound, .invalidCredential: self = .invalidCredentials
            case .emailAlreadyInUse: self = .emailTaken
            case .invalidEmail: self = .invalidEmail
            case .weakPassword: self = .weakPassword
            case .networkError: self = .network
            default: self = .unknown
            }
        } else if nsError.domain == FirestoreErrorDomain {
            switch FirestoreErrorCode.Code(rawValue: nsError.code) {
            case .permissionDenied: self = .permissionDenied
            case .unavailable, .deadlineExceeded: self = .network
            default: self = .unknown
            }
        } else {
            self = .unknown
        }
    }
}
