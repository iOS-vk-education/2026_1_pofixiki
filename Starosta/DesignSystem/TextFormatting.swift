//
//  TextFormatting.swift
//  Starosta
//

import Foundation

enum TextFormatting {
    /// «09:00»
    static func time(_ date: Date) -> String {
        date.formatted(.dateTime.hour(.twoDigits(amPM: .omitted)).minute(.twoDigits))
    }

    /// «10:50–12:25»
    static func timeRange(from start: Date, to end: Date) -> String {
        "\(time(start))–\(time(end))"
    }

    /// «сегодня в 09:40», «вчера в 21:15», «5 декабря в 10:00».
    /// `now` передаётся явно: в моках «сегодня» — 7 декабря 2026, а не системная дата.
    static func dayAndTime(_ date: Date, now: Date) -> String {
        "\(relativeDay(date, now: now)) в \(time(date))"
    }

    /// «Сегодня, 09:40», «Вчера, 21:15», «5 декабря, 10:00».
    static func dayCommaTime(_ date: Date, now: Date) -> String {
        "\(capitalized(relativeDay(date, now: now))), \(time(date))"
    }

    /// «Понедельник, 7 декабря»
    static func weekdayAndDate(_ date: Date) -> String {
        capitalized(date.formatted(.dateTime.weekday(.wide).day().month(.wide)))
    }

    /// «Пн, 7 декабря»
    static func shortWeekdayAndDate(_ date: Date) -> String {
        capitalized(date.formatted(.dateTime.weekday(.abbreviated).day().month(.wide)))
    }

    /// «1 пара», «3 пары», «5 пар»
    static func lessonsCount(_ count: Int) -> String {
        "\(count) \(plural(count, one: "пара", few: "пары", many: "пар"))"
    }

    /// «1 новая», «2 новые», «5 новых»
    static func newCount(_ count: Int) -> String {
        "\(count) \(plural(count, one: "новая", few: "новые", many: "новых"))"
    }

    /// «Смирнов Алексей Викторович» --> «Смирнов А. В.»
    static func shortPersonName(_ fullName: String) -> String {
        let parts = fullName.split(separator: " ")
        guard let lastName = parts.first else { return fullName }
        let initials = parts.dropFirst().compactMap { $0.first }.map { "\($0)." }
        return ([String(lastName)] + initials).joined(separator: " ")
    }

    // MARK: - Вспомогательные

    private static func relativeDay(_ date: Date, now: Date) -> String {
        let calendar = Calendar.current
        if calendar.isDate(date, inSameDayAs: now) {
            return "сегодня"
        }
        if let yesterday = calendar.date(byAdding: .day, value: -1, to: now),
           calendar.isDate(date, inSameDayAs: yesterday) {
            return "вчера"
        }
        return date.formatted(.dateTime.day().month(.wide))
    }

    /// Русское склонение после числа: 1 пара, 2 пары, 5 пар, 11 пар, 21 пара.
    private static func plural(_ count: Int, one: String, few: String, many: String) -> String {
        let lastTwo = count % 100
        let last = count % 10
        if lastTwo >= 11 && lastTwo <= 14 { return many }
        if last == 1 { return one }
        if last >= 2 && last <= 4 { return few }
        return many
    }

    private static func capitalized(_ text: String) -> String {
        text.prefix(1).uppercased() + text.dropFirst()
    }
}
