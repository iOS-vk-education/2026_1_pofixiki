//
//  CreateGroupView.swift
//  Starosta
//
//  Экран 05 «Создание группы». Макета нет, собран по спеке (раздел 8).
//

import SwiftUI

struct CreateGroupView: View {
    @Environment(\.services) private var services
    @Environment(AppSession.self) private var session

    @State private var university = ""
    @State private var name = ""
    @State private var parity = WeekParity.odd
    @State private var createdGroup: StudyGroup?
    @State private var isCreating = false
    @State private var errorText: String?

    private var trimmedUniversity: String {
        university.trimmingCharacters(in: .whitespaces)
    }

    private var trimmedName: String {
        name.trimmingCharacters(in: .whitespaces)
    }

    private var canCreate: Bool {
        !trimmedUniversity.isEmpty && !trimmedName.isEmpty && !isCreating
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: Spacing.xl) {
                OnboardingHeader(
                    title: "Создайте группу",
                    description: "Вы станете старостой. Код для одногруппников появится сразу после создания."
                )

                VStack(spacing: 0) {
                    FieldRow(title: "Вуз", text: $university, prompt: "Например, МГТУ")
                    RowDivider()
                    FieldRow(title: "Группа", text: $name, prompt: "Например, ИУ1-73")
                        .textInputAutocapitalization(.characters)
                }
                .cardBackground()
                .autocorrectionDisabled()

                VStack(alignment: .leading, spacing: Spacing.s) {
                    SectionTitle(text: "Текущая неделя")
                    Picker("Текущая неделя", selection: $parity) {
                        Text("Нечётная").tag(WeekParity.odd)
                        Text("Чётная").tag(WeekParity.even)
                    }
                    .pickerStyle(.segmented)

                    Text("По ней приложение посчитает чётность следующих недель.")
                        .font(.footnote)
                        .foregroundStyle(.secondary)
                        .padding(.horizontal, Spacing.l)
                }

                // TODO: поиск готового расписания группы и «Заполнить вручную» (спека, раздел 8).
            }
            .padding(Spacing.l)
        }
        .background(Color(.systemGroupedBackground))
        .navigationTitle("Новая группа")
        .navigationBarTitleDisplayMode(.inline)
        .safeAreaInset(edge: .bottom) {
            BottomActionButton(title: "Создать группу", isEnabled: canCreate) {
                Task { await create() }
            }
        }
        .navigationDestination(item: $createdGroup) { group in
            InviteView(group: group) {
                session.stage = .ready
            }
            // Назад нельзя: повторное нажатие создало бы вторую группу.
            .navigationBarBackButtonHidden()
        }
        .alert("Не удалось создать группу", isPresented: Binding(
            get: { errorText != nil },
            set: { isShown in if !isShown { errorText = nil } }
        )) {
            Button("ОК") {}
        } message: {
            Text(errorText ?? "")
        }
    }

    private func create() async {
        isCreating = true
        do {
            let group = try await services.group.createGroup(
                name: trimmedName,
                university: trimmedUniversity,
                oddWeekStart: StudyGroup.oddWeekStart(currentParity: parity, now: session.now),
                headman: session.currentStudent
            )
            session.group = group
            session.currentStudent.role = .headman
            session.currentStudent.groupID = group.id
            createdGroup = group
        } catch {
            errorText = error.localizedDescription
        }
        isCreating = false
    }
}

#Preview {
    NavigationStack {
        CreateGroupView()
    }
    .environment(AppSession())
}
