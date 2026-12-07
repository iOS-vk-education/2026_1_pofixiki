//
//  ScreenSubtitle.swift
//  Starosta
//
//  Подзаголовок под крупным заголовком экрана: «Доброе утро, Пётр», «Группа ИУ1-73».
//  Ставится первой строкой контента (спека, раздел 6).
//

import SwiftUI

struct ScreenSubtitle: View {
    let text: String

    var body: some View {
        Text(text)
            .font(.subheadline)
            .foregroundStyle(.secondary)
            .frame(maxWidth: .infinity, alignment: .leading)
    }
}
