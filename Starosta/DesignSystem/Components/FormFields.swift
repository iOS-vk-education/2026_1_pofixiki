//
//  FormFields.swift
//  Starosta
//
//  Поля ввода в карточке, как в формах iOS. Figma: «Поле ввода» 127:2454.
//  Подпись слева, поле справа, между строками разделитель с отступом 16.
//

import SwiftUI

/// Строка формы: «Почта  name@mail.ru». Для пароля isSecure = true.
/// Тип клавиатуры и автозаполнение задаются снаружи: FieldRow(...).keyboardType(.emailAddress).
struct FieldRow: View {
    let title: String
    @Binding var text: String
    var prompt: String = ""
    var isSecure: Bool = false

    var body: some View {
        HStack(spacing: Spacing.l) {
            Text(title)
                .font(.body)
                .frame(width: 84, alignment: .leading)

            if isSecure {
                SecureField(title, text: $text, prompt: Text(prompt))
            } else {
                TextField(title, text: $text, prompt: Text(prompt))
            }
        }
        .padding(.horizontal, Spacing.l)
        .padding(.vertical, Spacing.m)
    }
}

/// Разделитель между строками формы: начинается с отступа 16, как в списках iOS.
struct RowDivider: View {
    var body: some View {
        Divider()
            .padding(.leading, Spacing.l)
    }
}

extension View {
    /// Белая карточка со скруглением 16 на сером фоне экрана.
    func cardBackground() -> some View {
        background(Color(.secondarySystemGroupedBackground),
                   in: RoundedRectangle(cornerRadius: Radius.lg))
    }
}

/// Заголовок и описание экрана онбординга: «Вход», «Создайте аккаунт», «Введите код группы».
struct OnboardingHeader: View {
    let title: String
    let description: String
    /// Крупный заголовок (.largeTitle) — на экранах без навбара (01, 02).
    var isLarge: Bool = false

    var body: some View {
        VStack(alignment: .leading, spacing: Spacing.s) {
            Text(title)
                .font(isLarge ? .largeTitle.bold() : .title2.bold())
            Text(description)
                .font(.body)
                .foregroundStyle(.secondary)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}

/// Главная кнопка внизу экрана: «Создать аккаунт», «Найти группу», «Отправить заявку».
/// Ставится через .safeAreaInset(edge: .bottom) — поверх контента, без подложки.
struct BottomActionButton: View {
    let title: String
    var isEnabled: Bool = true
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Text(title)
                .frame(maxWidth: .infinity)
        }
        .buttonStyle(.borderedProminent)
        .buttonBorderShape(.capsule)
        .controlSize(.large)
        .font(.headline)  // в макете текст кнопок — Headline
        .disabled(!isEnabled)
        .padding(.horizontal, Spacing.l)
        .padding(.bottom, Spacing.s)
    }
}

#Preview {
    @Previewable @State var email = ""
    @Previewable @State var password = ""

    VStack(spacing: Spacing.l) {
        OnboardingHeader(title: "Вход", description: "Расписание, отметки и заметки вашей группы в одном месте", isLarge: true)
        VStack(spacing: 0) {
            FieldRow(title: "Почта", text: $email, prompt: "name@mail.ru")
            RowDivider()
            FieldRow(title: "Пароль", text: $password, prompt: "Не меньше 8 символов", isSecure: true)
        }
        .cardBackground()
    }
    .padding(Spacing.l)
    .background(Color(.systemGroupedBackground))
}
