//
//  Services.swift
//  Starosta
//
//  Экраны работают только с этими протоколами и не знают про Firebase.
//  Реализации на Firestore — в Services/Firebase/, моки — в Services/Mock/.
//

import SwiftUI

protocol AuthService {
    /// Студент, который уже вошёл раньше. nil — нужно войти заново.
    func currentStudent() async throws -> Student?
    func signIn(email: String, password: String) async throws -> Student
    /// Новый студент ещё не состоит в группе.
    func signUp(lastName: String, firstName: String, middleName: String?,
                email: String, password: String) async throws -> Student
    func resetPassword(email: String) async throws
    func signOut() async throws
}

protocol ScheduleService {
    /// Пары группы с началом в промежутке [from, to).
    func lessons(groupID: String, from: Date, to: Date) async throws -> [Lesson]
    func note(lessonID: String) async throws -> Note?
}

protocol GroupService {
    func group(id: String) async throws -> StudyGroup
    /// Создаёт группу с новым кодом приглашения. Создатель становится старостой.
    func createGroup(name: String, university: String, oddWeekStart: Date,
                     headman: Student) async throws -> StudyGroup
    /// Студенты группы по алфавиту.
    func students(groupID: String) async throws -> [Student]
    func joinRequests(groupID: String) async throws -> [JoinRequest]
    /// Заявка студента, которая ждёт старосту. nil — заявки нет.
    func joinRequest(studentID: String) async throws -> JoinRequest?
    /// nil — группы с таким кодом нет.
    func findGroup(code: String) async throws -> StudyGroup?
    func sendJoinRequest(groupID: String, student: Student, at date: Date) async throws
    /// Студент из заявки добавляется в группу, заявка удаляется.
    func accept(_ request: JoinRequest) async throws
    func decline(_ request: JoinRequest) async throws
}

protocol AttendanceService {
    /// Отметки на паре. Если студента ещё не отметили, записи для него нет.
    func records(lessonID: String) async throws -> [Attendance]
    func save(_ records: [Attendance]) async throws
    /// Пропуски студента за семестр.
    func absenceCount(studentID: String) async throws -> Int
    func resolve(_ appeal: Appeal, accepted: Bool, reason: String?) async throws
    func appeals(groupID: String) async throws -> [Appeal]
    /// Создаёт жалобу и меняет статус отметки студента на «Обжалована».
    func submitAppeal(lessonID: String, groupID: String, studentID: String,
                      comment: String, at date: Date) async throws
}

struct AppServices {
    let auth: AuthService
    let schedule: ScheduleService
    let group: GroupService
    let attendance: AttendanceService

    static let mock = AppServices(
        auth: MockAuthService(),
        schedule: MockScheduleService(),
        group: MockGroupService(),
        attendance: MockAttendanceService()
    )

    static let firebase = AppServices(
        auth: FirebaseAuthService(),
        schedule: FirebaseScheduleService(),
        group: FirebaseGroupService(),
        attendance: FirebaseAttendanceService()
    )
}

extension EnvironmentValues {
    @Entry var services: AppServices = .mock
}
