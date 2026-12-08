//
//  LoginView.swift
//  Starosta
//
//  Экран 01 «Вход» (Figma 128:1754). Первый экран, если пользователь не вошёл.
//  «Войти» — в расписание (или на «Добро пожаловать», если нет группы),
//  «Создать аккаунт» — на регистрацию (28).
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

    /// Простая проверка, чтобы не отправлять заведомо неверные данные.
    private var canSignIn: Bool {
        email.contains("@") && password.count >= 8 && !isLoading
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: Spacing.xl) {
                // Иконка приложения пока заглушка (решение автора макета).
                Text("Иконка")
                    .font(.caption.weight(.semibold))
                    .foregroundStyle(.secondary)
                    .frame(width: 72, height: 72)
                    .background(Color(.secondarySystemFill),
                                in: RoundedRectangle(cornerRadius: Radius.lg))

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
                    .font(.headline)  // в макете текст кнопок — Headline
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
        // На первом экране навбара нет, но он нужен, чтобы открыть регистрацию.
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
            let student = try await services.auth.signIn(email: email, password: password)
            session.currentStudent = student
            // В моках вошедший студент уже в группе — сразу открываем вкладки.
            session.stage = .ready
        } catch {
            errorText = "Проверьте почту и пароль."
        }
        isLoading = false
    }

    private func resetPassword() async {
        guard email.contains("@") else {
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
