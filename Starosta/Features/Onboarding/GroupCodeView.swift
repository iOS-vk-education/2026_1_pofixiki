//
//  GroupCodeView.swift
//  Starosta
//
//  Экран 03 «Код группы» (Figma 128:1830).
//

import SwiftUI
import UIKit

struct GroupCodeView: View {
    @Environment(\.services) private var services

    @State private var code = ""
    @State private var foundGroup: StudyGroup?
    @State private var isSearching = false
    @State private var isNotFound = false

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: Spacing.xl) {
                OnboardingHeader(
                    title: "Введите код группы",
                    description: "Код из шести символов даёт староста. Или откройте ссылку-приглашение из чата группы."
                )

                VStack(alignment: .leading, spacing: Spacing.l) {
                    FieldRow(title: "Код", text: $code, prompt: "Например, K7R2M9")
                        .textInputAutocapitalization(.characters)
                        .autocorrectionDisabled()
                        .cardBackground()

                    // PasteButton из SwiftUI нельзя оформить как текстовую кнопку из макета.
                    Button("Вставить из буфера") {
                        if let text = UIPasteboard.general.string {
                            code = text
                        }
                    }
                    .font(.headline)
                }
            }
            .padding(Spacing.l)
        }
        .background(Color(.systemGroupedBackground))
        .navigationTitle("Код группы")
        .navigationBarTitleDisplayMode(.inline)
        .onChange(of: code) {
            let cleaned = String(code.uppercased().filter { $0.isLetter || $0.isNumber }.prefix(6))
            if cleaned != code {
                code = cleaned
            }
        }
        .safeAreaInset(edge: .bottom) {
            BottomActionButton(title: "Найти группу", isEnabled: code.count == 6 && !isSearching) {
                Task { await search() }
            }
        }
        .navigationDestination(item: $foundGroup) { group in
            GroupConfirmView(group: group)
        }
        .alert("Группа не найдена", isPresented: $isNotFound) {
            Button("ОК") {}
        } message: {
            Text("Проверьте код у старосты.")
        }
    }

    private func search() async {
        isSearching = true
        do {
            if let group = try await services.group.findGroup(code: code) {
                foundGroup = group
            } else {
                isNotFound = true
            }
        } catch {
            isNotFound = true
        }
        isSearching = false
    }
}

#Preview {
    NavigationStack {
        GroupCodeView()
    }
    .environment(AppSession())
}
