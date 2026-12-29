//
//  MockServices.swift
//  Starosta
//
//  Данные хранятся в памяти: изменения живут, пока открыто приложение.
//

import Foundation

final class MockAuthService: AuthService {
    func currentStudent() async throws -> Student? {
        nil
    }

    /// Любой вход — староста Пётр Иванов: он уже в группе, это удобно для демо.
    func signIn(email: String, password: String) async throws -> Student {
        MockData.currentStudent
    }

    func signUp(lastName: String, firstName: String, middleName: String?,
                email: String, password: String) async throws -> Student {
        Student(id: UUID().uuidString, lastName: lastName, firstName: firstName,
                middleName: middleName, role: .student, birthday: nil)
    }

    func resetPassword(email: String) async throws {}

    func signOut() async throws {}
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
    private var storedStudents: [Student] = MockData.students
    private var storedRequests: [JoinRequest] = MockData.joinRequests
    private var storedGroups: [StudyGroup] = [MockData.group]

    func group(id: String) async throws -> StudyGroup {
        storedGroups.first { $0.id == id } ?? MockData.group
    }

    func createGroup(name: String, university: String, oddWeekStart: Date,
                     headman: Student) async throws -> StudyGroup {
        let group = StudyGroup(id: UUID().uuidString, name: name, university: university,
                               inviteCode: StudyGroup.makeInviteCode(), headmanID: headman.id,
                               oddWeekStart: oddWeekStart)
        storedGroups.append(group)

        var student = headman
        student.role = .headman
        student.groupID = group.id
        storedStudents.append(student)
        return group
    }

    func students(groupID: String) async throws -> [Student] {
        storedStudents
            .filter { $0.groupID == groupID }
            .sorted { $0.fullName < $1.fullName }
    }

    func joinRequests(groupID: String) async throws -> [JoinRequest] {
        storedRequests.filter { $0.groupID == groupID }
    }

    func joinRequest(studentID: String) async throws -> JoinRequest? {
        storedRequests.first { $0.student.id == studentID }
    }

    func findGroup(code: String) async throws -> StudyGroup? {
        storedGroups.first { $0.inviteCode == code.uppercased() }
    }

    func sendJoinRequest(groupID: String, student: Student, at date: Date) async throws {
        storedRequests.append(JoinRequest(id: UUID().uuidString, groupID: groupID, student: student, createdAt: date))
    }

    func accept(_ request: JoinRequest) async throws {
        var student = request.student
        student.groupID = request.groupID
        storedStudents.append(student)
        storedRequests.removeAll { $0.id == request.id }
    }

    func decline(_ request: JoinRequest) async throws {
        storedRequests.removeAll { $0.id == request.id }
    }
}

final class MockAttendanceService: AttendanceService {
    private var storedRecords: [Attendance] = MockData.attendance
    private var storedAppeals: [Appeal] = MockData.appeals

    func records(lessonID: String) async throws -> [Attendance] {
        storedRecords.filter { $0.lessonID == lessonID }
    }

    func save(_ records: [Attendance]) async throws {
        for record in records {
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

    func resolve(_ appeal: Appeal, accepted: Bool, reason: String?) async throws {
        guard let i = storedAppeals.firstIndex(where: { $0.id == appeal.id && $0.status == .pending }),
              let j = storedRecords.firstIndex(where: {
                  $0.lessonID == appeal.lessonID && $0.studentID == appeal.studentID
              }) else { throw ServiceError.unknown }
        storedAppeals[i] = Appeal(id: appeal.id, lessonID: appeal.lessonID, studentID: appeal.studentID,
                                  comment: appeal.comment, createdAt: appeal.createdAt,
                                  status: accepted ? .accepted : .rejected, rejectionReason: reason)
        storedRecords[j] = Attendance(id: storedRecords[j].id, lessonID: appeal.lessonID,
                                      studentID: appeal.studentID, status: accepted ? .present : .absent,
                                      markedAt: MockData.now)
    }

    func submitAppeal(lessonID: String, groupID: String, studentID: String,
                      comment: String, at date: Date) async throws {
        let appeal = Appeal(id: UUID().uuidString, lessonID: lessonID, studentID: studentID,
                            comment: comment, createdAt: date, status: .pending)
        storedAppeals.append(appeal)

        if let index = storedRecords.firstIndex(where: { $0.lessonID == lessonID && $0.studentID == studentID }) {
            let old = storedRecords[index]
            storedRecords[index] = Attendance(id: old.id, lessonID: old.lessonID, studentID: old.studentID,
                                              status: .appealed, markedAt: old.markedAt)
        }
    }
}
