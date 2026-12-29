//
//  AttendanceMarkingView.swift
//  Starosta
//
//  Экран 14 «Отметка на паре» (Figma 125:2349).
//

import SwiftUI

struct AttendanceMarkingView: View {
    let lesson: Lesson

    @Environment(\.services) private var services
    @Environment(AppSession.self) private var session
    @Environment(\.dismiss) private var dismiss

    @State private var students: [Student] = []
    @State private var presentIDs: Set<String> = []
    @State private var appealedIDs: Set<String> = []
    @State private var loadError: String?
    @State private var isSaving = false
    @State private var errorText: String?

    var body: some View {
        List {
            Section {
                lessonInfo
            }

            Section {
                ForEach(students) { student in
                    AttendanceMarkRow(student: student, isPresent: isPresentBinding(for: student))
                        .disabled(appealedIDs.contains(student.id))
                    if appealedIDs.contains(student.id) {
                        Text("Отметка обжалована").font(.footnote)
                    }
                }
            } header: {
                header
            }
        }
        .disabled(isSaving)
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
        .alert("Не удалось загрузить отметки", isPresented: Binding(
            get: { loadError != nil },
            set: { if !$0 { loadError = nil } }
        )) {
            Button("Повторить") { Task { await load() } }
            Button("Закрыть", role: .cancel) { dismiss() }
        } message: {
            Text(loadError ?? "")
        }
        .alert("Не удалось сохранить отметки", isPresented: Binding(
            get: { errorText != nil },
            set: { isShown in if !isShown { errorText = nil } }
        )) {
            Button("ОК") {}
        } message: {
            Text(errorText ?? "")
        }
    }

    // MARK: - Части экрана

    private var lessonInfo: some View {
        VStack(alignment: .leading, spacing: Spacing.xs) {
            Text(lesson.subject)
                .font(.headline)
            HStack(spacing: Spacing.s) {
                Text("\(TextFormatting.timeRange(from: lesson.start, to: lesson.end)), \(lesson.room)")
                    .font(.footnote)
                    .foregroundStyle(.secondary)
                LessonTypeTag(type: lesson.type)
            }
        }
    }

    private var header: some View {
        HStack(alignment: .bottom) {
            VStack(alignment: .leading, spacing: 0) {
                Text(session.group.name)
                    .font(.headline)
                    .foregroundStyle(Color.primary)
                Text("Присутствуют \(presentIDs.count) из \(students.count)")
                    .font(.footnote)
                    .foregroundStyle(.secondary)
            }
            Spacer()
            Button("Отметить всех") {
                presentIDs = Set(students.map { $0.id }).subtracting(appealedIDs)
            }
            .font(.headline)
        }
        .textCase(nil)
        .padding(.horizontal, -Spacing.l)
    }

    // MARK: - Логика

    /// Строке нужен Binding<Bool>, а отметки хранятся набором id.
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
            let loadedStudents = try await services.group.students(groupID: session.group.id)
            let records = try await services.attendance.records(lessonID: lesson.id)
            // Считаем только студентов из списка, иначе «Присутствуют» может стать больше,
            // чем студентов в группе (например, если отметки пришли из моков).
            students = loadedStudents
            appealedIDs = Set(records.filter { $0.status == .appealed }.map { $0.studentID })
            let studentIDs = Set(students.map { $0.id })
            presentIDs = Set(records
                .filter { $0.status == .present && studentIDs.contains($0.studentID) }
                .map { $0.studentID })
        } catch {
            students = []
            loadError = error.localizedDescription
        }
    }

    private func save() async {
        guard !students.isEmpty, !isSaving else { return }
        isSaving = true
        // Повторное сохранение списка не должно превращать жалобу в пропуск.
        let records = students.filter {
            !appealedIDs.contains($0.id)
        }.map { student in
            Attendance(
                id: "\(lesson.id)-\(student.id)",
                lessonID: lesson.id,
                studentID: student.id,
                status: presentIDs.contains(student.id) ? .present : .absent,
                markedAt: session.now
            )
        }

        do {
            if !records.isEmpty { try await services.attendance.save(records) }
            dismiss()
        } catch {
            errorText = error.localizedDescription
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
