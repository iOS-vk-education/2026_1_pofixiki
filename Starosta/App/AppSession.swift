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
    // TODO: решить, как считать чётность недели (спека, раздел 10).
    var weekParity: WeekParity = MockData.weekParity

    var role: Role {
        get { currentStudent.role }
        set { currentStudent.role = newValue }
    }

    /// В моках «сейчас» зафиксировано на 7 декабря 2026, 11:15, чтобы экраны совпадали с макетами.
    // TODO: заменить на Date.now при переходе на настоящие данные.
    var now: Date = MockData.now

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
