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

/// На каком этапе пользователь. От этого зависит, какой экран показать при запуске.
enum AppStage {
    case signedOut           // не вошёл — экран входа (01)
    case needsGroup          // вошёл, но не в группе — «Добро пожаловать» (02)
    case waitingForApproval  // отправил заявку и ждёт старосту
    case ready               // в группе — вкладки приложения
}

@Observable
final class AppSession {
    var stage: AppStage = .signedOut
    var currentStudent: Student = MockData.currentStudent
    var group: StudyGroup = MockData.group
    /// Чётность текущей недели. Как её считать, ещё не решено (спека, раздел 10).
    var weekParity: WeekParity = MockData.weekParity

    var role: Role {
        get { currentStudent.role }
        set { currentStudent.role = newValue }
    }

    /// Текущее время. В моках это 7 декабря 2026, 11:15, чтобы экраны совпадали с макетами.
    /// Когда подключим настоящие данные, заменим на `Date.now`.
    var now: Date = MockData.now
}
