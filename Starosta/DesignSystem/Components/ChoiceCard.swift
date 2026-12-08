//
//  ChoiceCard.swift
//  Starosta
//
//  Карточка выбора на экране «Добро пожаловать». Figma: «Карточка выбора» 127:2455.
//  Слева синяя плашка с символом, в центре заголовок и описание, справа шеврон.
//

import SwiftUI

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
    VStack(spacing: Spacing.m) {
        ChoiceCard(systemImage: "person.2", title: "Вступить в группу",
                   description: "Код или ссылку даёт староста")
        ChoiceCard(systemImage: "plus", title: "Создать группу",
                   description: "Если вы староста: код и ссылка появятся сразу")
    }
    .padding(Spacing.l)
    .background(Color(.systemGroupedBackground))
}
