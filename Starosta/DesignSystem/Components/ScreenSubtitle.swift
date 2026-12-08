//
//  ScreenSubtitle.swift
//  Starosta
//
//  Подзаголовок под крупным заголовком экрана: «Доброе утро, Пётр», «Группа ИУ1-73».
//  Ставится в навбар через ToolbarItem(placement: .largeSubtitle).
//

import SwiftUI

struct ScreenSubtitle: View {
    let text: String

    var body: some View {
        Text(text)
            .font(.subheadline)
            .foregroundStyle(.secondary)
            .frame(maxWidth: .infinity, alignment: .leading)
            // Отступ от крупного заголовка, чтобы строки не слипались.
            .padding(.top, Spacing.s)
    }
}
