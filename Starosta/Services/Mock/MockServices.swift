//
//  MockServices.swift
//  Starosta
//
//  Реализации сервисов на моковых данных: работают без интернета и без Firebase.
//

import Foundation

final class MockAuthService: AuthService {
    /// В моках любой вход — это староста Пётр Иванов: он уже в группе, сразу откроется расписание.
    func signIn(email: String, password: String) async throws -> Student {
        MockData.currentStudent
    }

    /// Новый студент без группы: после регистрации он попадёт на экран «Добро пожаловать».
    func signUp(lastName: String, firstName: String, middleName: String?,
                email: String, password: String) async throws -> Student {
        Student(id: UUID().uuidString, lastName: lastName, firstName: firstName,
                middleName: middleName, role: .student, birthday: nil)
    }

    func resetPassword(email: String) async throws {
        // В моках письмо никуда не уходит.
    }

    func signOut() async throws {
        // В моках выходить не из чего.
    }
}

final class MockScheduleService: ScheduleService {
    func lessons(groupID: String, from: Date, to: Date) async throws -> [Lesson] {
        MockData.lessons
            .filter { $0.groupID == groupID && $0.start >= from && $0.start < to }
            .sorted { $0.start < $1.start }
    }

    func note(lessonID: String) async throws -> Note? {
        MockData.notes.first { $0.lessonID == lessonID }
    }
}

final class MockGroupService: GroupService {
    // Храним в памяти, чтобы принятие и отклонение заявок работали, пока приложение открыто.
    private var storedStudents: [Student] = MockData.students
    private var storedRequests: [JoinRequest] = MockData.joinRequests

    func group(id: String) async throws -> StudyGroup {
        MockData.group
    }

    func students(groupID: String) async throws -> [Student] {
        storedStudents.sorted { $0.fullName < $1.fullName }
    }

    func joinRequests(groupID: String) async throws -> [JoinRequest] {
        storedRequests
    }

    func findGroup(code: String) async throws -> StudyGroup? {
        // Код сравниваем без учёта регистра: «k7r2m9» тоже найдёт группу.
        if code.uppercased() == MockData.group.inviteCode {
            return MockData.group
        }
        return nil
    }

    func sendJoinRequest(groupID: String, student: Student, at date: Date) async throws {
        let request = JoinRequest(id: UUID().uuidString, groupID: groupID, student: student, createdAt: date)
        storedRequests.append(request)
    }

    func accept(_ request: JoinRequest) async throws {
        storedStudents.append(request.student)
        storedRequests.removeAll { $0.id == request.id }
    }

    func decline(_ request: JoinRequest) async throws {
        storedRequests.removeAll { $0.id == request.id }
    }
}

final class MockAttendanceService: AttendanceService {
    // Храним отметки в памяти, чтобы сохранение работало, пока приложение открыто.
    private var storedRecords: [Attendance] = MockData.attendance
    private var storedAppeals: [Appeal] = MockData.appeals

    func records(lessonID: String) async throws -> [Attendance] {
        storedRecords.filter { $0.lessonID == lessonID }
    }

    func save(_ records: [Attendance]) async throws {
        for record in records {
            // Убираем старую отметку этого студента на этой паре и кладём новую.
            storedRecords.removeAll {
                $0.lessonID == record.lessonID && $0.studentID == record.studentID
            }
            storedRecords.append(record)
        }
    }

    func absenceCount(studentID: String) async throws -> Int {
        MockData.absenceCounts[studentID] ?? 0
    }

    func appeals(groupID: String) async throws -> [Appeal] {
        storedAppeals
    }

    func submitAppeal(lessonID: String, studentID: String, comment: String, at date: Date) async throws {
        let appeal = Appeal(
            id: UUID().uuidString,
            lessonID: lessonID,
            studentID: studentID,
            comment: comment,
            createdAt: date,
            status: .pending
        )
        storedAppeals.append(appeal)

        // Меняем статус отметки студента на «Обжалована».
        if let index = storedRecords.firstIndex(where: { $0.lessonID == lessonID && $0.studentID == studentID }) {
            storedRecords[index].status = .appealed
        }
    }
}
