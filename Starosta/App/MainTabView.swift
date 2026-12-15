//
//  MainTabView.swift
//  Starosta
//
//  Вкладки по ролям (спека, раздел 6): у студента «Расписание» и «Профиль»,
//  у старосты и заместителя ещё «Журнал».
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
                    // TODO: экран 10 «Профиль».
                    NotReadyView(title: "Профиль")
                }
            }
        }
    }
}

#Preview {
    MainTabView()
        .environment(AppSession())
}
