//
//  FirebaseScheduleService.swift
//  Starosta
//
//  Пары и заметки старосты в Firestore. Пары пока заводятся вручную
//  в консоли Firebase, см. docs/Firebase.md.
//

import FirebaseFirestore

final class FirebaseScheduleService: ScheduleService {
    private var lessons: CollectionReference {
        Firestore.firestore().collection("lessons")
    }

    private var notes: CollectionReference {
        Firestore.firestore().collection("notes")
    }

    func lessons(groupID: String, from: Date, to: Date) async throws -> [Lesson] {
        do {
            // Даты фильтруем здесь, а не в запросе: запрос по группе и диапазону дат
            // потребовал бы составного индекса в консоли. Пар у группы немного.
            let snapshot = try await lessons.whereField("groupID", isEqualTo: groupID).getDocuments()
            let result = try snapshot.documents.map { document in
                ScheduleMapper.map(try document.data(as: LessonDTO.self), id: document.documentID)
            }
            return result
                .filter { $0.start >= from && $0.start < to }
                .sorted { $0.start < $1.start }
        } catch {
            throw ServiceError(firebase: error)
        }
    }

    func note(lessonID: String) async throws -> Note? {
        do {
            let snapshot = try await notes.document(lessonID).getDocument()
            guard snapshot.exists else {
                return nil
            }
            return ScheduleMapper.map(try snapshot.data(as: NoteDTO.self), lessonID: lessonID)
        } catch {
            throw ServiceError(firebase: error)
        }
    }
}
