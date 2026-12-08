//
//  ScreenSubtitle.swift
//  Starosta
//
//  Ставится через ToolbarItem(placement: .largeSubtitle): системный .navigationSubtitle
//  слишком мелкий и прилипает к крупному заголовку.
//

import SwiftUI

struct ScreenSubtitle: View {
    let text: String

    var body: some View {
        Text(text)
            .font(.subheadline)
            .foregroundStyle(.secondary)
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(.top, Spacing.s)
    }
}
