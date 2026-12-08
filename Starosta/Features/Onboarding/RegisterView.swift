//
//  RegisterView.swift
//  Starosta
//
//  Экран 28 «Регистрация» (Figma 132:2266). Открывается со входа.
//  ФИО как в зачётке, почта и пароль. После регистрации — «Добро пожаловать» (02).
//

import SwiftUI

struct RegisterView: View {
    @Environment(\.services) private var services
    @Environment(AppSession.self) private var session

    @State private var lastName = ""
    @State private var firstName = ""
    @State private var middleName = ""
    @State private var email = ""
    @State private var password = ""
    @State private var isLoading = false
    @State private var errorText: String?

    private var canSignUp: Bool {
        !lastName.trimmingCharacters(in: .whitespaces).isEmpty
            && !firstName.trimmingCharacters(in: .whitespaces).isEmpty
            && email.contains("@")
            && password.count >= 8
            && !isLoading
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: Spacing.xl) {
                OnboardingHeader(
                    title: "Создайте аккаунт",
                    description: "Укажите ФИО как в зачётке: по нему староста узнает вас в заявке, а одногруппники найдут в списке группы."
                )

                VStack(alignment: .leading, spacing: Spacing.s) {
                    SectionTitle(text: "ФИО")
                    VStack(spacing: 0) {
                        FieldRow(title: "Фамилия", text: $lastName)
                            .textContentType(.familyName)
                        RowDivider()
                        FieldRow(title: "Имя", text: $firstName)
                            .textContentType(.givenName)
                        RowDivider()
                        FieldRow(title: "Отчество", text: $middleName)
                            .textContentType(.middleName)
                    }
                    .cardBackground()
                    .autocorrectionDisabled()

                    Text("Отчество можно не указывать, если его нет.")
                        .font(.footnote)
                        .foregroundStyle(.secondary)
                        .padding(.horizontal, Spacing.l)
                }

                VStack(alignment: .leading, spacing: Spacing.s) {
                    SectionTitle(text: "Вход")
                    VStack(spacing: 0) {
                        FieldRow(title: "Почта", text: $email, prompt: "name@mail.ru")
                            .keyboardType(.emailAddress)
                            .textContentType(.emailAddress)
                            .textInputAutocapitalization(.never)
                            .autocorrectionDisabled()
                        RowDivider()
                        FieldRow(title: "Пароль", text: $password, prompt: "Не меньше 8 символов", isSecure: true)
                            .textContentType(.newPassword)
                    }
                    .cardBackground()
                }
            }
            .padding(Spacing.l)
        }
        .background(Color(.systemGroupedBackground))
        .navigationTitle("Регистрация")
        .navigationBarTitleDisplayMode(.inline)
        .safeAreaInset(edge: .bottom) {
            BottomActionButton(title: "Создать аккаунт", isEnabled: canSignUp) {
                Task { await signUp() }
            }
        }
        .alert("Не удалось создать аккаунт", isPresented: Binding(
            get: { errorText != nil },
            set: { isShown in if !isShown { errorText = nil } }
        )) {
            Button("ОК") {}
        } message: {
            Text(errorText ?? "")
        }
    }

    private func signUp() async {
        isLoading = true
        let trimmedMiddleName = middleName.trimmingCharacters(in: .whitespaces)
        do {
            let student = try await services.auth.signUp(
                lastName: lastName.trimmingCharacters(in: .whitespaces),
                firstName: firstName.trimmingCharacters(in: .whitespaces),
                // Пустое отчество сохраняем как nil — «отчества нет».
                middleName: trimmedMiddleName.isEmpty ? nil : trimmedMiddleName,
                email: email,
                password: password
            )
            session.currentStudent = student
            session.stage = .needsGroup
        } catch {
            errorText = "Возможно, эта почта уже занята."
        }
        isLoading = false
    }
}

#Preview {
    NavigationStack {
        RegisterView()
    }
    .environment(AppSession())
}
