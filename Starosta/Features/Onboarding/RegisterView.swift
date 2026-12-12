//
//  RegisterView.swift
//  Starosta
//
//  Экран 28 «Регистрация» (Figma 132:2266).
//

import SwiftUI

struct RegisterView: View {
    @Environment(\.services) private var services
    @Environment(AppSession.self) private var session

    @State private var form = SignUpForm()
    @State private var isLoading = false
    @State private var errorText: String?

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
                        FieldRow(title: "Фамилия", text: $form.lastName)
                            .textContentType(.familyName)
                        RowDivider()
                        FieldRow(title: "Имя", text: $form.firstName)
                            .textContentType(.givenName)
                        RowDivider()
                        FieldRow(title: "Отчество", text: $form.middleName)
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
                        FieldRow(title: "Почта", text: $form.email, prompt: "name@mail.ru")
                            .keyboardType(.emailAddress)
                            .textContentType(.emailAddress)
                            .textInputAutocapitalization(.never)
                            .autocorrectionDisabled()
                        RowDivider()
                        FieldRow(title: "Пароль", text: $form.password, prompt: "Не меньше 8 символов", isSecure: true)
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
            BottomActionButton(title: "Создать аккаунт", isEnabled: form.isValid && !isLoading) {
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
        do {
            session.currentStudent = try await services.auth.signUp(
                lastName: form.trimmedLastName,
                firstName: form.trimmedFirstName,
                middleName: form.trimmedMiddleName,
                email: form.email,
                password: form.password
            )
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
