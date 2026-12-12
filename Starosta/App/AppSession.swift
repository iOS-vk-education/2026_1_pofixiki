//
//  AppSession.swift
//  Starosta
//

import Foundation
import Observation


@Observable
final class AppSession {
    enum Stage {
        /// Проверяем, вошёл ли пользователь раньше.
        case launching
        case signedOut
        case needsGroup
        case waitingForApproval
        case ready
    }
    /// От этапа зависит корневой экран, см. RootView.
    var stage: Stage = .launching
    var currentStudent: Student = MockData.currentStudent
    var group: StudyGroup = MockData.group
    var weekParity: WeekParity {
        group.weekParity(at: now)
    }

    var role: Role {
        currentStudent.role
    }

    /// Экраны берут время отсюда, а не из Date.now: так его можно подменить в одном месте.
    var now: Date {
        Date.now
    }

    /// Запоминает вошедшего студента и выбирает этап: вкладки, ожидание заявки или выбор группы.
    func enter(as student: Student, services: AppServices) async throws {
        if let groupID = student.groupID {
            group = try await services.group.group(id: groupID)
            stage = .ready
        } else if let request = try await services.group.joinRequest(studentID: student.id) {
            group = try await services.group.group(id: request.groupID)
            stage = .waitingForApproval
        } else {
            stage = .needsGroup
        }
        currentStudent = student
    }
}
