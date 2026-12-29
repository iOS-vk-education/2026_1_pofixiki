//
//  LoginView.swift
//  Starosta
//
//  Экран 01 «Вход» (Figma 128:1754).
//

import SwiftUI

struct LoginView: View {
    @Environment(\.services) private var services
    @Environment(AppSession.self) private var session

    @State private var email = ""
    @State private var password = ""
    @State private var isLoading = false
    @State private var errorText: String?
    @State private var isResetSent = false

    private var canSignIn: Bool {
        AuthRules.isValidEmail(email) && AuthRules.isValidPassword(password) && !isLoading
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: Spacing.xl) {
                // TODO: заменить на иконку приложения, когда она будет готова.
                Text("Иконка")
                    .font(.caption.weight(.semibold))
                    .foregroundStyle(.secondary)
                    .frame(width: 72, height: 72)
                    .background(Color(.secondarySystemFill), in: RoundedRectangle(cornerRadius: Radius.lg))

                OnboardingHeader(
                    title: "Вход",
                    description: "Расписание, отметки и заметки вашей группы в одном месте",
                    isLarge: true
                )

                VStack(spacing: 0) {
                    FieldRow(title: "Почта", text: $email, prompt: "name@mail.ru")
                        .keyboardType(.emailAddress)
                        .textContentType(.emailAddress)
                        .textInputAutocapitalization(.never)
                        .autocorrectionDisabled()
                    RowDivider()
                    FieldRow(title: "Пароль", text: $password, prompt: "Не меньше 8 символов", isSecure: true)
                        .textContentType(.password)
                }
                .cardBackground()

                VStack(spacing: Spacing.xl) {
                    Button {
                        Task { await signIn() }
                    } label: {
                        Text("Войти")
                            .frame(maxWidth: .infinity)
                    }
                    .buttonStyle(.borderedProminent)
                    .buttonBorderShape(.capsule)
                    .controlSize(.large)
                    .font(.headline)
                    .disabled(!canSignIn)

                    NavigationLink("Создать аккаунт") {
                        RegisterView()
                    }
                    .font(.headline)

                    Button("Забыли пароль?") {
                        Task { await resetPassword() }
                    }
                    .font(.headline)
                }
            }
            .padding(.horizontal, Spacing.l)
            .padding(.top, Spacing.xxxl)
        }
        .background(Color(.systemGroupedBackground))
        // Навбар скрыт только на этом экране, на регистрации он нужен.
        .toolbarVisibility(.hidden, for: .navigationBar)
        .alert("Не удалось войти", isPresented: Binding(
            get: { errorText != nil },
            set: { isShown in if !isShown { errorText = nil } }
        )) {
            Button("ОК") {}
        } message: {
            Text(errorText ?? "")
        }
        .alert("Письмо отправлено", isPresented: $isResetSent) {
            Button("ОК") {}
        } message: {
            Text("Проверьте почту \(email): там ссылка для нового пароля.")
        }
    }

    private func signIn() async {
        isLoading = true
        do {
            session.currentStudent = try await services.auth.signIn(email: email, password: password)
            // TODO: проверять, состоит ли студент в группе, и отправлять на 02, если нет.
            session.stage = .ready
        } catch {
            errorText = "Проверьте почту и пароль."
        }
        isLoading = false
    }

    private func resetPassword() async {
        guard AuthRules.isValidEmail(email) else {
            errorText = "Сначала введите почту, на неё придёт ссылка для нового пароля."
            return
        }
        do {
            try await services.auth.resetPassword(email: email)
            isResetSent = true
        } catch {
            errorText = "Не получилось отправить письмо. Попробуйте ещё раз."
        }
    }
}

#Preview {
    NavigationStack {
        LoginView()
    }
    .environment(AppSession())
}
