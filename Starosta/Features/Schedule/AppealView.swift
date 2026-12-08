//
//  AppealView.swift
//  Starosta
//
//  Экран 09 «Обжалование» (Figma 126:1124). Открывается из шита пары кнопкой
//  «Обжаловать отметку». Студент пишет комментарий старосте и отправляет жалобу.
//

import SwiftUI

struct AppealView: View {
    let lesson: Lesson
    /// Вызывается после успешной отправки, чтобы шит пары показал «Обжалована».
    let onSent: () -> Void

    @Environment(\.services) private var services
    @Environment(AppSession.self) private var session
    @Environment(\.dismiss) private var dismiss

    @State private var comment = ""
    @State private var isSending = false

    /// Пустой комментарий (или одни пробелы) отправлять нельзя.
    private var canSend: Bool {
        !comment.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty && !isSending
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
            // Главное действие внизу экрана поверх контента (спека, раздел 6).
            .safeAreaInset(edge: .bottom) {
                Button {
                    Task { await send() }
                } label: {
                    Text("Отправить жалобу")
                        .frame(maxWidth: .infinity)
                }
                .buttonStyle(.borderedProminent)
                .buttonBorderShape(.capsule)
                .controlSize(.large)
                .font(.headline)  // в макете текст кнопок — Headline
                .disabled(!canSend)
                .padding(.horizontal, Spacing.l)
                .padding(.bottom, Spacing.s)
            }
        }
    }

    // MARK: - Части экрана

    /// Какую пару обжалуем и какой сейчас статус.
    private var lessonCard: some View {
        VStack(alignment: .leading, spacing: Spacing.m) {
            VStack(alignment: .leading, spacing: Spacing.xs) {
                Text(lesson.subject)
                    .font(.headline)
                Text("\(TextFormatting.shortWeekdayAndDate(lesson.start)), \(lesson.timeRange), \(lesson.room)")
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
        .background(Color(.secondarySystemGroupedBackground),
                    in: RoundedRectangle(cornerRadius: Radius.lg))
    }

    private var commentSection: some View {
        VStack(alignment: .leading, spacing: Spacing.s) {
            SectionTitle(text: "Комментарий для старосты")

            TextEditor(text: $comment)
                .font(.body)
                // Убираем белый фон TextEditor, чтобы был виден фон карточки.
                .scrollContentBackground(.hidden)
                .frame(height: 132)
                .padding(.horizontal, Spacing.m)
                .padding(.vertical, Spacing.s)
                .background(Color(.secondarySystemGroupedBackground),
                            in: RoundedRectangle(cornerRadius: Radius.lg))
                .overlay(alignment: .topLeading) {
                    // У TextEditor нет плейсхолдера, рисуем его сами, пока поле пустое.
                    if comment.isEmpty {
                        Text("Например: был на паре, сидел в последнем ряду")
                            .font(.body)
                            .foregroundStyle(.tertiary)
                            .padding(.horizontal, Spacing.l)
                            .padding(.vertical, Spacing.l)
                            .allowsHitTesting(false)
                    }
                }

            Text("Староста получит жалобу и решит, исправить ли отметку. Ответ придёт в уведомления.")
                .font(.footnote)
                .foregroundStyle(.secondary)
                .padding(.horizontal, Spacing.l)
        }
    }

    // MARK: - Логика

    private func send() async {
        isSending = true
        do {
            try await services.attendance.submitAppeal(
                lessonID: lesson.id,
                studentID: session.currentStudent.id,
                comment: comment.trimmingCharacters(in: .whitespacesAndNewlines),
                at: session.now
            )
            onSent()
            dismiss()
        } catch {
            print("Не удалось отправить жалобу: \(error)")
        }
        isSending = false
    }
}

#Preview {
    AppealView(lesson: MockData.lessons[0], onSent: {})
        .environment(AppSession())
}
