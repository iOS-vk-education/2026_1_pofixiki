//
//  Badges.swift
//  Starosta
//
//  Аватар, счётчик и точки пар.
//  Figma: «Аватар» 100:229, «Счётчик» 100:227, «Точки пар» 79:35.
//

import SwiftUI

/// Серый кружок с инициалами, например «ИП».
struct AvatarView: View {
    let initials: String

    var body: some View {
        Text(initials)
            .font(.subheadline.weight(.semibold))
            .foregroundStyle(.secondary)
            .frame(width: 36, height: 36)
            .background(Color(.secondarySystemFill), in: Circle())
            .accessibilityHidden(true)
    }
}

/// Красный счётчик с белым числом. В строках List вместо него используем `.badge(n)`.
struct CounterBadge: View {
    let count: Int

    var body: some View {
        Text("\(count)")
            .font(.caption.weight(.semibold))
            .foregroundStyle(.white)
            .padding(.horizontal, Spacing.xs)
            .frame(minWidth: 20, minHeight: 20)
            .background(Color.badgeBackground, in: Capsule())
    }
}

/// Точки под днём в ленте: сколько в этот день пар (от 0 до 5).
struct LessonDotsView: View {
    let count: Int

    var body: some View {
        HStack(spacing: Spacing.xs) {
            ForEach(0..<min(count, 5), id: \.self) { _ in
                Circle()
                    .fill(Color(.systemGray))
                    .frame(width: 4, height: 4)
            }
        }
        .frame(height: 4)
        .accessibilityLabel("Пар: \(count)")
    }
}

#Preview {
    VStack(spacing: Spacing.l) {
        AvatarView(initials: "ИП")
        CounterBadge(count: 3)
        CounterBadge(count: 25)
        LessonDotsView(count: 3)
        LessonDotsView(count: 5)
    }
    .padding()
}
