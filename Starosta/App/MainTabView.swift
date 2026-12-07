//
//  MainTabView.swift
//  Starosta
//
//  Нижние вкладки (спека, раздел 6). У студента «Расписание» и «Профиль»,
//  у старосты и заместителя между ними ещё «Журнал».
//  Каждая вкладка живёт в своём NavigationStack.
//

import SwiftUI

struct MainTabView: View {
    @Environment(AppSession.self) private var session

    var body: some View {
        TabView {
            Tab("Расписание", systemImage: "calendar") {
                NavigationStack {
                    ScheduleView()
                }
            }

            if session.role.canManageAttendance {
                Tab("Журнал", systemImage: "book.fill") {
                    NavigationStack {
                        JournalView()
                    }
                }
            }

            Tab("Профиль", systemImage: "person.crop.circle.fill") {
                NavigationStack {
                    ProfileView()
                }
            }
        }
    }
}

#Preview {
    MainTabView()
        .environment(AppSession())
}
