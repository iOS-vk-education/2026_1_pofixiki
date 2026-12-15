//
//  CommonViews.swift
//  Starosta
//

import SwiftUI

extension View {
    /// Белая карточка со скруглением 16 на сером фоне экрана.
    func cardBackground() -> some View {
        background(Color(.secondarySystemGroupedBackground),
                   in: RoundedRectangle(cornerRadius: Radius.lg))
    }
}

/// Главная кнопка внизу экрана. Ставится через .safeAreaInset(edge: .bottom).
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
        .font(.headline)
        .disabled(!isEnabled)
        .padding(.horizontal, Spacing.l)
        .padding(.bottom, Spacing.s)
    }
}

/// Серый заголовок над карточкой: «Заметка старосты», «Посещение».
struct SectionTitle: View {
    let text: String

    var body: some View {
        Text(text)
            .font(.footnote)
            .foregroundStyle(.secondary)
            .padding(.leading, Spacing.l)
    }
}

/// Заголовок секции List: слева заголовок, справа серое значение («Студенты · 25»).
struct SectionHeader: View {
    let title: String
    var value: String? = nil

    var body: some View {
        HStack {
            Text(title)
                .font(.headline)
                // Шапка секции сама задаёт серый цвет, и .primary был бы его оттенком.
                .foregroundStyle(Color.primary)
            Spacer()
            if let value {
                Text(value)
                    .font(.footnote)
                    .foregroundStyle(.secondary)
            }
        }
        .textCase(nil)
        // List сдвигает шапку на 16 внутрь, в макете она начинается от края карточки.
        .padding(.horizontal, -Spacing.l)
    }
}

/// Экран, для которого ещё нет макета.
struct NotReadyView: View {
    let title: String

    var body: some View {
        ContentUnavailableView(title, systemImage: "hammer",
                               description: Text("Экран появится в следующих версиях"))
            .navigationTitle(title)
            .navigationBarTitleDisplayMode(.inline)
    }
}
