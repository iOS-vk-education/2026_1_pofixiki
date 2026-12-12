//
//  FirebaseAuthService.swift
//  Starosta
//
//  Вход через Firebase Auth. ФИО, роль и группа студента лежат
//  в Firestore, в документе students/{uid}.
//

import FirebaseAuth
import FirebaseFirestore

final class FirebaseAuthService: AuthService {
    private var students: CollectionReference {
        Firestore.firestore().collection("students")
    }

    func currentStudent() async throws -> Student? {
        guard let user = Auth.auth().currentUser else {
            return nil
        }
        do {
            return try await loadStudent(id: user.uid)
        } catch {
            throw ServiceError(firebase: error)
        }
    }

    func signIn(email: String, password: String) async throws -> Student {
        do {
            let result = try await Auth.auth().signIn(withEmail: trimmed(email), password: password)
            return try await loadStudent(id: result.user.uid)
        } catch {
            throw ServiceError(firebase: error)
        }
    }

    func signUp(lastName: String, firstName: String, middleName: String?,
                email: String, password: String) async throws -> Student {
        do {
            let result = try await Auth.auth().createUser(withEmail: trimmed(email), password: password)
            let student = Student(id: result.user.uid, lastName: lastName, firstName: firstName,
                                  middleName: middleName, role: .student, birthday: nil)
            do {
                let data = try Firestore.Encoder().encode(StudentMapper.dto(from: student))
                try await students.document(student.id).setData(data)
            } catch {
                // Без профиля в Firestore войти не получится, поэтому удаляем
                // аккаунт, чтобы почта не осталась занятой.
                try? await result.user.delete()
                throw error
            }
            return student
        } catch {
            throw ServiceError(firebase: error)
        }
    }

    func resetPassword(email: String) async throws {
        do {
            Auth.auth().languageCode = "ru"
            try await Auth.auth().sendPasswordReset(withEmail: trimmed(email))
        } catch {
            throw ServiceError(firebase: error)
        }
    }

    func signOut() async throws {
        do {
            try Auth.auth().signOut()
        } catch {
            throw ServiceError(firebase: error)
        }
    }

    private func loadStudent(id: String) async throws -> Student {
        let snapshot = try await students.document(id).getDocument()
        guard snapshot.exists else {
            throw ServiceError.profileNotFound
        }
        let dto = try snapshot.data(as: StudentDTO.self)
        return StudentMapper.map(dto, id: id)
    }

    private func trimmed(_ email: String) -> String {
        email.trimmingCharacters(in: .whitespacesAndNewlines)
    }
}
