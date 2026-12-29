import SwiftUI

struct AppealsView: View {
    @Environment(\.services) private var services
    @Environment(AppSession.self) private var session
    let onChange: () async -> Void

    @State private var items: [Appeal] = []
    @State private var students: [Student] = []
    @State private var lessons: [Lesson] = []
    @State private var loading = true
    @State private var errorText: String?

    var body: some View {
        List {
            group("Новые", items.filter { $0.status == .pending })
            group("Разобранные", items.filter { $0.status != .pending })
        }
        .navigationTitle("Жалобы")
        .navigationBarTitleDisplayMode(.inline)
        .overlay {
            if loading { ProgressView() }
            else if items.isEmpty && errorText == nil {
                ContentUnavailableView("Жалоб нет", systemImage: "tray")
            }
        }
        .task { await load() }
        .refreshable { await load(); await onChange() }
        .alert("Не удалось обновить жалобы", isPresented: Binding(
            get: { errorText != nil }, set: { if !$0 { errorText = nil } }
        )) { Button("OK") {} } message: { Text(errorText ?? "") }
    }

    private func load() async {
        loading = true
        defer { loading = false }
        do {
            let id = session.group.id
            students = try await services.group.students(groupID: id)
            let ids = Set(students.map(\.id))
            let all = try await services.attendance.appeals(groupID: id).filter { ids.contains($0.studentID) }
            items = all.filter { $0.status == .pending } + all.filter { $0.status != .pending }
            lessons = try await services.schedule.lessons(groupID: id, from: .distantPast, to: .distantFuture)
        } catch { errorText = error.localizedDescription }
    }

    @ViewBuilder
    private func group(_ title: String, _ rows: [Appeal]) -> some View {
        if !rows.isEmpty {
            Section {
                ForEach(rows) { item in
                    if let student = students.first(where: { $0.id == item.studentID }) {
                        let lesson = lessons.first { $0.id == item.lessonID }
                        HStack {
                            StudentRow(student: student, subtitle: item.subtitle(lesson))
                            AttendanceStatusView(status: item.mark)
                        }
                        .padding(.vertical, 4)
                        .background {
                            NavigationLink {
                                AppealDetail(item: item, student: student, lesson: lesson) {
                                    await load()
                                    await onChange()
                                }
                            } label: { EmptyView() }.opacity(0)
                        }
                    }
                }
            } header: {
                SectionHeader(title: title, value: String(rows.count))
            }
        }
    }
}

private extension Appeal {
    var mark: AttendanceStatus {
        switch status {
        case .accepted: .present
        case .pending: .appealed
        case .rejected: .absent
        }
    }

    func subtitle(_ lesson: Lesson?) -> String {
        let suffix = status == .pending ? "" : (status == .accepted ? ", принята" : ", отклонена")
        guard let lesson else { return "Пара недоступна" + suffix }
        let date = lesson.start.formatted(.dateTime.day().month(.wide).locale(Locale(identifier: "ru_RU")))
        return "\(lesson.subject), \(date)" + suffix
    }
}

private struct AppealDetail: View {
    @Environment(\.services) private var services
    @Environment(AppSession.self) private var session
    @Environment(\.dismiss) private var dismiss
    let item: Appeal
    let student: Student
    let lesson: Lesson?
    let onChange: () async -> Void

    @State private var count: Int?
    @State private var markedAt: Date?
    @State private var saving = false
    @State private var accepted = false
    @State private var rejecting = false
    @State private var reason = ""
    @State private var failure: String?
    private var trimmed: String { reason.trimmingCharacters(in: .whitespacesAndNewlines) }

    var body: some View {
        List {
            Section("Студент") {
                StudentRow(student: student, subtitle: count.map { "Пропусков: \($0)" })
                    .padding(.vertical, 4)
            }
            if let lesson {
                Section {
                    LessonCard(lesson: lesson, status: item.mark, hasNote: false, isNow: false)
                        .listRowInsets(EdgeInsets())
                } header: {
                    Text("Пара")
                } footer: {
                    Text(explanation(lesson))
                }
            }
            Section {
                Text(item.comment).padding(.vertical, 4)
            } header: {
                Text("Комментарий студента")
            } footer: {
                Text("Отправлена \(TextFormatting.dayAndTime(item.createdAt, now: session.now))")
            }
            if let reason = item.rejectionReason {
                Section("Причина отказа") { Text(reason) }
            }
        }
        .textCase(nil)
        .navigationTitle("Жалоба")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar(.hidden, for: .tabBar)
        .safeAreaInset(edge: .bottom) {
            if item.status == .pending && session.currentStudent.role == .headman {
                actions
            }
        }
        .task {
            count = try? await services.attendance.absenceCount(studentID: student.id)
            markedAt = try? await services.attendance.records(lessonID: item.lessonID)
                .first { $0.studentID == student.id }?.markedAt
        }
        .alert("Жалоба принята", isPresented: $accepted) {
            Button("ОК") { dismiss() }.keyboardShortcut(.defaultAction)
        } message: {
            Text("\(student.shortName) — \(item.subtitle(lesson)). Теперь стоит «Был». Решение видно в карточке пары.")
        }
        .alert("Отклонить жалобу?", isPresented: $rejecting) {
            TextField("Причина отказа", text: $reason)
            Button("Отмена", role: .cancel) {}
            Button("Отклонить", role: .destructive) { Task { await save(false) } }
                .disabled(trimmed.isEmpty || trimmed.count > 500)
        } message: {
            Text("Отметка «Не был» останется. \(student.shortName) увидит причину в карточке пары. До 500 символов.")
        }
        .alert("Не удалось сохранить решение", isPresented: Binding(
            get: { failure != nil }, set: { if !$0 { failure = nil } }
        )) { Button("ОК") {} } message: { Text(failure ?? "") }
    }

    private func explanation(_ lesson: Lesson) -> String {
        let day = TextFormatting.weekdayAndDate(lesson.start)
        guard item.status == .pending else {
            return day + (item.status == .accepted ? ". Жалоба принята." : ". Жалоба отклонена.")
        }
        let time = markedAt.map { " Отметка «Не был» поставлена в \(TextFormatting.time($0))." } ?? ""
        return day + "." + time + " Если принять жалобу, отметка сменится на «Был»."
    }

    private var actions: some View {
        VStack(spacing: 8) {
            Button { Task { await save(true) } } label: {
                Text("Принять жалобу").frame(maxWidth: .infinity)
            }.buttonStyle(.borderedProminent)
            Button { rejecting = true } label: {
                Text("Отклонить").frame(maxWidth: .infinity)
            }.buttonStyle(.bordered).tint(.blue)
        }
        .font(.headline)
        .controlSize(.large)
        .buttonBorderShape(.capsule)
        .disabled(saving || accepted)
        .padding()
        .background(Color(.systemGroupedBackground))
    }

    private func save(_ accept: Bool) async {
        guard !saving else { return }
        saving = true
        defer { saving = false }
        do {
            try await services.attendance.resolve(item, accepted: accept, reason: accept ? nil : trimmed)
            if accept { accepted = true } else { dismiss() }
            await onChange()
        } catch { failure = error.localizedDescription }
    }
}
