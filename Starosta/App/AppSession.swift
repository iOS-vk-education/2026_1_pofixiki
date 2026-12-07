//
//  AppSession.swift
//  Starosta
//
//  Кто сейчас вошёл в приложение и в какой он группе.
//  Пока вход не готов, это моковый староста Пётр Иванов. Роль можно переключить
//  на экране «Профиль», чтобы на демо показать, как приложение выглядит у студента.
//

import Foundation
import Observation

@Observable
final class AppSession {
    var currentStudent: Student = MockData.currentStudent
    var group: StudyGroup = MockData.group

    var role: Role {
        get { currentStudent.role }
        set { currentStudent.role = newValue }
    }

    /// Текущее время. В моках это 7 декабря 2026, 11:15, чтобы экраны совпадали с макетами.
    /// Когда подключим настоящие данные, заменим на `Date.now`.
    var now: Date = MockData.now
}
