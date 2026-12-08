//
//  AttendanceMarkingView.swift
//  Starosta
//
//  Экран 14 «Отметка на паре» (Figma 125:2349). Открывается из журнала.
//  Староста нажимает на строки студентов, «Отметить всех» ставит всем «есть»,
//  галочка в навбаре сохраняет отметки и возвращает в журнал.
//

import SwiftUI

struct AttendanceMarkingView: View {
    let lesson: Lesson

    @Environment(\.services) private var services
    @Environment(AppSession.self) private var session
    @Environment(\.dismiss) private var dismiss

    @State private var students: [Student] = []
    /// id студентов, которые сейчас отмечены как присутствующие.
    @State private var presentIDs: Set<String> = []
    @State private var isSaving = false

    var body: some View {
        List {
            Section {
                lessonInfo
            }

            Section {
                ForEach(students) { student in
                    AttendanceMarkRow(student: student, isPresent: isPresentBinding(for: student))
                }
            } header: {
                header
            }
        }
        .listStyle(.insetGrouped)
        .navigationTitle("Отметка")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .confirmationAction) {
                Button("Сохранить", systemImage: "checkmark") {
                    Task { await save() }
                }
                .disabled(isSaving || students.isEmpty)
            }
        }
        .task {
            await load()
        }
    }

    // MARK: - Части экрана

    private var lessonInfo: some View {
        VStack(alignment: .leading, spacing: Spacing.xs) {
            Text(lesson.subject)
                .font(.headline)
            HStack(spacing: Spacing.s) {
                Text("\(lesson.timeRange), \(lesson.room)")
                    .font(.footnote)
                    .foregroundStyle(.secondary)
                LessonTypeTag(type: lesson.type)
            }
        }
    }

    /// Шапка списка: «ИУ1-73», «Присутствуют 18 из 25» и кнопка «Отметить всех».
    private var header: some View {
        HStack(alignment: .bottom) {
            VStack(alignment: .leading, spacing: 0) {
                Text(session.group.name)
                    .font(.headline)
                    // Color.primary, а не .primary: шапка секции сама серая,
                    // и .primary означал бы «основной оттенок серого».
                    .foregroundStyle(Color.primary)
                Text("Присутствуют \(presentIDs.count) из \(students.count)")
                    .font(.footnote)
                    .foregroundStyle(.secondary)
            }
            Spacer()
            Button("Отметить всех") {
                presentIDs = Set(students.map { $0.id })
            }
            .font(.headline)
        }
        // В шапке секции List по умолчанию пишет всё капсом — отключаем.
        .textCase(nil)
        // List сдвигает шапку внутрь на 16; в макете она начинается от края карточки.
        .padding(.horizontal, -Spacing.l)
    }

    // MARK: - Логика

    /// Превращает «есть ли id в presentIDs» в Binding<Bool> для переключателя в строке.
    private func isPresentBinding(for student: Student) -> Binding<Bool> {
        Binding(
            get: { presentIDs.contains(student.id) },
            set: { isPresent in
                if isPresent {
                    presentIDs.insert(student.id)
                } else {
                    presentIDs.remove(student.id)
                }
            }
        )
    }

    private func load() async {
        do {
            students = try await services.group.students(groupID: session.group.id)
            // Если отметки на этой паре уже сохраняли, показываем их.
            let records = try await services.attendance.records(lessonID: lesson.id)
            presentIDs = Set(records.filter { $0.status == .present }.map { $0.studentID })
        } catch {
            print("Не удалось загрузить студентов: \(error)")
        }
    }

    private func save() async {
        isSaving = true
        let records = students.map { student in
            Attendance(
                id: "\(lesson.id)-\(student.id)",
                lessonID: lesson.id,
                studentID: student.id,
                status: presentIDs.contains(student.id) ? .present : .absent,
                markedAt: session.now
            )
        }

        do {
            try await services.attendance.save(records)
            dismiss()
        } catch {
            print("Не удалось сохранить отметки: \(error)")
        }
        isSaving = false
    }
}

#Preview {
    NavigationStack {
        AttendanceMarkingView(lesson: MockData.lessons[1])
    }
    .environment(AppSession())
}
