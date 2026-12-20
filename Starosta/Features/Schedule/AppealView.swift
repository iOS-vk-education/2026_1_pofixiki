//
//  AppealView.swift
//  Starosta
//
//  Экран 09 «Обжалование» (Figma 126:1124).
//

import SwiftUI

struct AppealView: View {
    let lesson: Lesson
    let onSent: () -> Void

    @Environment(\.services) private var services
    @Environment(AppSession.self) private var session
    @Environment(\.dismiss) private var dismiss

    @State private var comment = ""
    @State private var isSending = false
    @State private var errorText: String?

    private var trimmedComment: String {
        comment.trimmingCharacters(in: .whitespacesAndNewlines)
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: Spacing.l) {
                    lessonCard
                    commentSection
                }
                .padding(Spacing.l)
            }
            .background(Color(.systemGroupedBackground))
            .navigationTitle("Обжалование")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Закрыть", systemImage: "xmark") {
                        dismiss()
                    }
                }
            }
            .safeAreaInset(edge: .bottom) {
                BottomActionButton(title: "Отправить жалобу", isEnabled: !trimmedComment.isEmpty && !isSending) {
                    Task { await send() }
                }
            }
            .alert("Не удалось отправить жалобу", isPresented: Binding(
                get: { errorText != nil },
                set: { isShown in if !isShown { errorText = nil } }
            )) {
                Button("ОК") {}
            } message: {
                Text(errorText ?? "")
            }
        }
    }

    // MARK: - Части экрана

    private var lessonCard: some View {
        VStack(alignment: .leading, spacing: Spacing.m) {
            VStack(alignment: .leading, spacing: Spacing.xs) {
                Text(lesson.subject)
                    .font(.headline)
                Text("\(TextFormatting.shortWeekdayAndDate(lesson.start)), \(TextFormatting.timeRange(from: lesson.start, to: lesson.end)), \(lesson.room)")
                    .font(.footnote)
                    .foregroundStyle(.secondary)
            }
            HStack(spacing: Spacing.m) {
                AttendanceStatusView(status: .absent)
                Text("Сейчас стоит «Не был»")
                    .font(.subheadline)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.horizontal, Spacing.l)
        .padding(.vertical, Spacing.m)
        .cardBackground()
    }

    private var commentSection: some View {
        VStack(alignment: .leading, spacing: Spacing.s) {
            SectionTitle(text: "Комментарий для старосты")

            TextEditor(text: $comment)
                .font(.body)
                // Иначе у TextEditor свой белый фон поверх карточки.
                .scrollContentBackground(.hidden)
                .frame(height: 132)
                .padding(.horizontal, Spacing.m)
                .padding(.vertical, Spacing.s)
                .cardBackground()
                .overlay(alignment: .topLeading) {
                    // У TextEditor нет встроенного плейсхолдера.
                    if comment.isEmpty {
                        Text("Например: был на паре, сидел в последнем ряду")
                            .font(.body)
                            .foregroundStyle(.tertiary)
                            .padding(Spacing.l)
                            .allowsHitTesting(false)
                    }
                }

            Text("Староста получит жалобу и решит, исправить ли отметку. Ответ придёт в уведомления.")
                .font(.footnote)
                .foregroundStyle(.secondary)
                .padding(.horizontal, Spacing.l)
        }
    }

    // MARK: - Отправка

    private func send() async {
        isSending = true
        do {
            try await services.attendance.submitAppeal(
                lessonID: lesson.id,
                groupID: lesson.groupID,
                studentID: session.currentStudent.id,
                comment: trimmedComment,
                at: session.now
            )
            onSent()
            dismiss()
        } catch {
            errorText = error.localizedDescription
        }
        isSending = false
    }
}

#Preview {
    AppealView(lesson: MockData.lessons[0], onSent: {})
        .environment(AppSession())
}
