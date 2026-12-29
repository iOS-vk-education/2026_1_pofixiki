//
//  FirebaseAttendanceService.swift
//  Starosta
//
//  Отметки на парах и жалобы студентов в Firestore.
//

import FirebaseFirestore

final class FirebaseAttendanceService: AttendanceService {
    private var database: Firestore {
        Firestore.firestore()
    }

    private var attendance: CollectionReference {
        database.collection("attendance")
    }

    private var appeals: CollectionReference {
        database.collection("appeals")
    }

    func records(lessonID: String) async throws -> [Attendance] {
        do {
            let snapshot = try await attendance.whereField("lessonID", isEqualTo: lessonID).getDocuments()
            return try snapshot.documents.map { document in
                AttendanceMapper.map(try document.data(as: AttendanceDTO.self), id: document.documentID)
            }
        } catch {
            throw ServiceError(firebase: error)
        }
    }

    func save(_ records: [Attendance]) async throws {
        do {
            // Все отметки пары записываются вместе: либо все, либо ни одной.
            let batch = database.batch()
            for record in records {
                let id = AttendanceMapper.documentID(lessonID: record.lessonID, studentID: record.studentID)
                let data = try Firestore.Encoder().encode(AttendanceMapper.dto(from: record))
                batch.setData(data, forDocument: attendance.document(id))
            }
            try await batch.commit()
        } catch {
            throw ServiceError(firebase: error)
        }
    }

    func absenceCount(studentID: String) async throws -> Int {
        do {
            let snapshot = try await attendance.whereField("studentID", isEqualTo: studentID).getDocuments()
            let records = try snapshot.documents.map { document in
                try document.data(as: AttendanceDTO.self)
            }
            // TODO: считать только текущий семестр.
            return records.filter { $0.status == AttendanceStatus.absent.rawValue }.count
        } catch {
            throw ServiceError(firebase: error)
        }
    }

    func appeals(groupID: String) async throws -> [Appeal] {
        do {
            let snapshot = try await appeals.whereField("groupID", isEqualTo: groupID).getDocuments()
            let result = try snapshot.documents.map { document in
                AttendanceMapper.map(try document.data(as: AppealDTO.self), id: document.documentID)
            }
            return result.sorted { $0.createdAt > $1.createdAt }
        } catch {
            throw ServiceError(firebase: error)
        }
    }

    func resolve(_ appeal: Appeal, accepted: Bool, reason: String?) async throws {
        do {
            let batch = database.batch()
            let decision: AppealStatus = accepted ? .accepted : .rejected
            let mark: AttendanceStatus = accepted ? .present : .absent
            var fields = ["status": decision.rawValue]
            if !accepted, let reason { fields["rejectionReason"] = reason }
            batch.updateData(fields, forDocument: appeals.document(appeal.id))
            batch.updateData(["status": mark.rawValue, "markedAt": FieldValue.serverTimestamp()],
                             forDocument: attendance.document(appeal.id))
            try await batch.commit()
        } catch {
            throw ServiceError(firebase: error)
        }
    }

    func submitAppeal(lessonID: String, groupID: String, studentID: String,
                      comment: String, at date: Date) async throws {
        do {
            let id = AttendanceMapper.documentID(lessonID: lessonID, studentID: studentID)
            let dto = AppealDTO(lessonID: lessonID, groupID: groupID, studentID: studentID,
                                comment: comment, createdAt: date, status: AppealStatus.pending.rawValue)

            // Жалоба и статус «Обжалована» записываются вместе: либо оба, либо ничего.
            let batch = database.batch()
            batch.setData(try Firestore.Encoder().encode(dto), forDocument: appeals.document(id))
            batch.updateData(["status": AttendanceStatus.appealed.rawValue], forDocument: attendance.document(id))
            try await batch.commit()
        } catch {
            throw ServiceError(firebase: error)
        }
    }
}
