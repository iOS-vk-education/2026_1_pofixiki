//
//  FormViews.swift
//  Starosta
//
//  Figma: «Поле ввода» 127:2454, «Карточка выбора» 127:2455.
//

import SwiftUI

/// Тип клавиатуры и автозаполнение задаются снаружи: `FieldRow(...).keyboardType(.emailAddress)`.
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

struct RowDivider: View {
    var body: some View {
        Divider()
            .padding(.leading, Spacing.l)
    }
}

struct OnboardingHeader: View {
    let title: String
    let description: String
    /// .largeTitle — для экранов без навбара (01, 02).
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

struct ChoiceCard: View {
    let systemImage: String
    let title: String
    let description: String

    var body: some View {
        HStack(spacing: Spacing.m) {
            Image(systemName: systemImage)
                .font(.title3)
                .foregroundStyle(Color.accentColor)
                .frame(width: 44, height: 44)
                .background(Color.accentColor.opacity(0.15),
                            in: RoundedRectangle(cornerRadius: Radius.md))

            VStack(alignment: .leading, spacing: 0) {
                Text(title)
                    .font(.headline)
                Text(description)
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
            }
            .frame(maxWidth: .infinity, alignment: .leading)

            Image(systemName: "chevron.right")
                .font(.footnote.weight(.semibold))
                .foregroundStyle(.tertiary)
        }
        .padding(Spacing.l)
        .cardBackground()
        .accessibilityElement(children: .combine)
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
        ChoiceCard(systemImage: "person.2", title: "Вступить в группу", description: "Код или ссылку даёт староста")
    }
    .padding(Spacing.l)
    .background(Color(.systemGroupedBackground))
}
