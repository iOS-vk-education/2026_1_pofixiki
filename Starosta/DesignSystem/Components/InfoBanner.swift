//
//  InfoBanner.swift
//  Starosta
//
//  Баннер в карточке: аватар, заголовок и подпись.
//  Figma: «Баннер: день рождения» на экране 07 (118:216).
//

import SwiftUI

struct InfoBanner: View {
    let initials: String
    let title: String
    let subtitle: String

    var body: some View {
        HStack(spacing: Spacing.m) {
            AvatarView(initials: initials)
            VStack(alignment: .leading, spacing: 0) {
                Text(title)
                    .font(.subheadline.weight(.semibold))
                Text(subtitle)
                    .font(.footnote)
                    .foregroundStyle(.secondary)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
        }
        .padding(.horizontal, Spacing.l)
        .padding(.vertical, Spacing.m)
        .background(Color(.secondarySystemGroupedBackground),
                    in: RoundedRectangle(cornerRadius: Radius.lg))
        .accessibilityElement(children: .combine)
    }
}

#Preview {
    InfoBanner(initials: "ВД", title: "День рождения у Дарьи Волковой",
               subtitle: "Поздравьте её в чате группы")
        .padding(Spacing.l)
        .background(Color(.systemGroupedBackground))
}
