//
//  TextFormatting.swift
//  Starosta
//
//  Общие функции, которые превращают даты и числа в текст для интерфейса.
//

import Foundation

enum TextFormatting {
    /// «09:00» — всегда две цифры у часов, как в макетах.
    static func time(_ date: Date) -> String {
        date.formatted(.dateTime.hour(.twoDigits(amPM: .omitted)).minute(.twoDigits))
    }

    /// «сегодня в 09:40», «вчера в 21:15» или «5 декабря в 10:00».
    /// `now` передаём явно, потому что в моках «сегодня» — 7 декабря 2026.
    static func dayAndTime(_ date: Date, now: Date) -> String {
        let calendar = Calendar.current
        let timeText = time(date)
        if calendar.isDate(date, inSameDayAs: now) {
            return "сегодня в \(timeText)"
        }
        if let yesterday = calendar.date(byAdding: .day, value: -1, to: now),
           calendar.isDate(date, inSameDayAs: yesterday) {
            return "вчера в \(timeText)"
        }
        return "\(date.formatted(.dateTime.day().month(.wide))) в \(timeText)"
    }

    /// «Сегодня, 09:40», «Вчера, 21:15» или «5 декабря, 10:00» — для строки заявки.
    static func dayCommaTime(_ date: Date, now: Date) -> String {
        let calendar = Calendar.current
        let timeText = time(date)
        if calendar.isDate(date, inSameDayAs: now) {
            return "Сегодня, \(timeText)"
        }
        if let yesterday = calendar.date(byAdding: .day, value: -1, to: now),
           calendar.isDate(date, inSameDayAs: yesterday) {
            return "Вчера, \(timeText)"
        }
        return "\(date.formatted(.dateTime.day().month(.wide))), \(timeText)"
    }

    /// «1 новая», «2 новые», «5 новых».
    static func newCount(_ count: Int) -> String {
        let lastTwo = count % 100
        let last = count % 10
        if lastTwo >= 11 && lastTwo <= 14 { return "\(count) новых" }
        if last == 1 { return "\(count) новая" }
        if last >= 2 && last <= 4 { return "\(count) новые" }
        return "\(count) новых"
    }

    /// «Понедельник, 7 декабря».
    static func weekdayAndDate(_ date: Date) -> String {
        let text = date.formatted(.dateTime.weekday(.wide).day().month(.wide))
        return text.prefix(1).uppercased() + text.dropFirst()
    }

    /// «Пн, 7 декабря».
    static func shortWeekdayAndDate(_ date: Date) -> String {
        let text = date.formatted(.dateTime.weekday(.abbreviated).day().month(.wide))
        return text.prefix(1).uppercased() + text.dropFirst()
    }

    /// «1 пара», «3 пары», «5 пар».
    static func lessonsCount(_ count: Int) -> String {
        let lastTwo = count % 100
        let last = count % 10
        if lastTwo >= 11 && lastTwo <= 14 { return "\(count) пар" }
        if last == 1 { return "\(count) пара" }
        if last >= 2 && last <= 4 { return "\(count) пары" }
        return "\(count) пар"
    }

    /// «Смирнов Алексей Викторович» → «Смирнов А. В.»
    static func shortPersonName(_ fullName: String) -> String {
        let parts = fullName.split(separator: " ")
        guard let lastName = parts.first else { return fullName }
        let initials = parts.dropFirst().compactMap { $0.first }.map { "\($0)." }
        return ([String(lastName)] + initials).joined(separator: " ")
    }
}
