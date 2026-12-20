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

    /// Создаёт группу, текущий студент становится в ней старостой.
    func createGroup(name: String, university: String, currentParity: WeekParity,
                     services: AppServices) async throws -> StudyGroup {
        let created = try await services.group.createGroup(
            name: name,
            university: university,
            oddWeekStart: StudyGroup.oddWeekStart(currentParity: currentParity, now: now),
            headman: currentStudent
        )
        group = created
        currentStudent.role = .headman
        currentStudent.groupID = created.id
        return created
    }
}
