//
//  FirebaseGroupService.swift
//  Starosta
//
//  Группы, заявки на вступление и список студентов в Firestore.
//

import FirebaseFirestore

final class FirebaseGroupService: GroupService {
    private var database: Firestore {
        Firestore.firestore()
    }

    private var groups: CollectionReference {
        database.collection("groups")
    }

    private var students: CollectionReference {
        database.collection("students")
    }

    private var requests: CollectionReference {
        database.collection("joinRequests")
    }

    func group(id: String) async throws -> StudyGroup {
        do {
            let snapshot = try await groups.document(id).getDocument()
            guard snapshot.exists else {
                throw ServiceError.groupNotFound
            }
            return GroupMapper.map(try snapshot.data(as: GroupDTO.self), id: id)
        } catch {
            throw ServiceError(firebase: error)
        }
    }

    func createGroup(name: String, university: String, oddWeekStart: Date,
                     headman: Student) async throws -> StudyGroup {
        do {
            let document = groups.document()
            let group = StudyGroup(id: document.documentID, name: name, university: university,
                                   inviteCode: try await makeUniqueInviteCode(), headmanID: headman.id,
                                   oddWeekStart: oddWeekStart)

            // Группа и новая роль создателя записываются вместе: либо обе, либо ни одной.
            let batch = database.batch()
            batch.setData(try Firestore.Encoder().encode(GroupMapper.dto(from: group)), forDocument: document)
            batch.updateData(["groupID": group.id, "role": Role.headman.rawValue],
                             forDocument: students.document(headman.id))
            try await batch.commit()
            return group
        } catch {
            throw ServiceError(firebase: error)
        }
    }

    func students(groupID: String) async throws -> [Student] {
        do {
            let snapshot = try await students.whereField("groupID", isEqualTo: groupID).getDocuments()
            let result = try snapshot.documents.map { document in
                StudentMapper.map(try document.data(as: StudentDTO.self), id: document.documentID)
            }
            return result.sorted { $0.fullName < $1.fullName }
        } catch {
            throw ServiceError(firebase: error)
        }
    }

    func joinRequests(groupID: String) async throws -> [JoinRequest] {
        do {
            let snapshot = try await requests.whereField("groupID", isEqualTo: groupID).getDocuments()
            let result = try snapshot.documents.map { document in
                GroupMapper.map(try document.data(as: JoinRequestDTO.self), studentID: document.documentID)
            }
            return result.sorted { $0.createdAt > $1.createdAt }
        } catch {
            throw ServiceError(firebase: error)
        }
    }

    func joinRequest(studentID: String) async throws -> JoinRequest? {
        do {
            let snapshot = try await requests.document(studentID).getDocument()
            guard snapshot.exists else {
                return nil
            }
            return GroupMapper.map(try snapshot.data(as: JoinRequestDTO.self), studentID: studentID)
        } catch {
            throw ServiceError(firebase: error)
        }
    }

    func findGroup(code: String) async throws -> StudyGroup? {
        do {
            let snapshot = try await groups
                .whereField("inviteCode", isEqualTo: code.uppercased())
                .limit(to: 1)
                .getDocuments()
            guard let document = snapshot.documents.first else {
                return nil
            }
            return GroupMapper.map(try document.data(as: GroupDTO.self), id: document.documentID)
        } catch {
            throw ServiceError(firebase: error)
        }
    }

    func sendJoinRequest(groupID: String, student: Student, at date: Date) async throws {
        do {
            let dto = GroupMapper.dto(groupID: groupID, student: student, createdAt: date)
            try await requests.document(student.id).setData(try Firestore.Encoder().encode(dto))
        } catch {
            throw ServiceError(firebase: error)
        }
    }

    func accept(_ request: JoinRequest) async throws {
        do {
            let batch = database.batch()
            batch.updateData(["groupID": request.groupID], forDocument: students.document(request.student.id))
            batch.deleteDocument(requests.document(request.id))
            try await batch.commit()
        } catch {
            throw ServiceError(firebase: error)
        }
    }

    func decline(_ request: JoinRequest) async throws {
        do {
            try await requests.document(request.id).delete()
        } catch {
            throw ServiceError(firebase: error)
        }
    }

    /// Код может совпасть с кодом другой группы, поэтому проверяем и при совпадении берём новый.
    private func makeUniqueInviteCode() async throws -> String {
        for _ in 0..<5 {
            let code = StudyGroup.makeInviteCode()
            if try await findGroup(code: code) == nil {
                return code
            }
        }
        throw ServiceError.unknown
    }
}
