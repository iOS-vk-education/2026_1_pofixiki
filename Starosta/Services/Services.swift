//
//  Services.swift
//  Starosta
//
//  Протоколы сервисов данных. Экраны знают только эти протоколы и ничего не знают
//  про Firebase. Сейчас за ними стоят моки (папка Mock), позже появятся реализации
//  на Firestore (папка Firebase). Чтобы заменить базу данных, достаточно написать новые
//  реализации протоколов и поменять одну строку в AppServices — экраны не меняются.
//

import SwiftUI

protocol ScheduleService {
    /// Пары группы в промежутке [from, to).
    func lessons(groupID: String, from: Date, to: Date) async throws -> [Lesson]
    func note(lessonID: String) async throws -> Note?
}

protocol GroupService {
    func group(id: String) async throws -> StudyGroup
    /// Студенты группы по алфавиту.
    func students(groupID: String) async throws -> [Student]
    func joinRequests(groupID: String) async throws -> [JoinRequest]
    /// Староста принимает заявку: студент попадает в группу, заявка удаляется.
    func accept(_ request: JoinRequest) async throws
    /// Староста отклоняет заявку: она просто удаляется.
    func decline(_ request: JoinRequest) async throws
}

protocol AttendanceService {
    /// Все отметки на паре. Если студента ещё не отметили, записи для него нет.
    func records(lessonID: String) async throws -> [Attendance]
    func save(_ records: [Attendance]) async throws
    /// Сколько пар студент пропустил за семестр.
    func absenceCount(studentID: String) async throws -> Int
    func appeals(groupID: String) async throws -> [Appeal]
    /// Студент обжалует отметку «Не был»: создаётся жалоба, статус становится «Обжалована».
    func submitAppeal(lessonID: String, studentID: String, comment: String, at date: Date) async throws
}

/// Набор сервисов, который приложение передаёт экранам через Environment.
struct AppServices {
    var schedule: ScheduleService
    var group: GroupService
    var attendance: AttendanceService

    /// Моки с данными из макетов.
    static let mock = AppServices(
        schedule: MockScheduleService(),
        group: MockGroupService(),
        attendance: MockAttendanceService()
    )
}

extension EnvironmentValues {
    /// Экран получает сервисы так: `@Environment(\.services) private var services`.
    @Entry var services: AppServices = .mock
}
