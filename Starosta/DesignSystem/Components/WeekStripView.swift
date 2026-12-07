//
//  WeekStripView.swift
//  Starosta
//
//  Лента дней недели. Figma: «Лента дней» 79:94, «День» 79:93.
//  Сверху месяц и тег чётности недели, ниже 7 дней. Нажатие на день выбирает его.
//

import SwiftUI

struct WeekStripView: View {
    /// 7 дат недели, начиная с понедельника.
    let days: [Date]
    let today: Date
    let parity: WeekParity
    /// Сколько пар в каждый день: [начало дня: количество].
    let lessonCounts: [Date: Int]
    @Binding var selectedDay: Date

    var body: some View {
        VStack(spacing: Spacing.s) {
            HStack {
                Text(monthTitle)
                    .font(.headline)
                Spacer()
                WeekParityTag(parity: parity)
            }

            HStack(spacing: 0) {
                ForEach(days, id: \.self) { day in
                    Button {
                        selectedDay = day
                    } label: {
                        DayCell(
                            date: day,
                            isToday: Calendar.current.isDate(day, inSameDayAs: today),
                            isSelected: Calendar.current.isDate(day, inSameDayAs: selectedDay),
                            lessonCount: lessonCounts[day] ?? 0
                        )
                    }
                    .buttonStyle(.plain)
                    // Дни распределяются по ширине с равными промежутками.
                    .frame(maxWidth: .infinity)
                }
            }
        }
    }

    /// «Декабрь 2026». Формат LLLL — название месяца в именительном падеже.
    private var monthTitle: String {
        let formatter = DateFormatter()
        formatter.dateFormat = "LLLL yyyy"
        let text = formatter.string(from: days.first ?? today)
        return text.prefix(1).uppercased() + text.dropFirst()
    }
}

/// Один день в ленте: «Пн», число в круге и точки пар.
struct DayCell: View {
    let date: Date
    let isToday: Bool
    let isSelected: Bool
    let lessonCount: Int

    var body: some View {
        VStack(spacing: Spacing.xs) {
            Text(weekday)
                .font(.caption2)
                .foregroundStyle(.secondary)

            Text(date, format: .dateTime.day())
                .font(.title3)
                .foregroundStyle(numberColor)
                .frame(width: 36, height: 36)
                .background(isSelected ? Color.accentColor : Color.clear, in: Circle())

            LessonDotsView(count: lessonCount)
        }
        .padding(.vertical, Spacing.s)
        .frame(width: 44)
        .contentShape(Rectangle())
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(date.formatted(.dateTime.weekday(.wide).day().month(.wide)))
        .accessibilityValue("Пар: \(lessonCount)")
        .accessibilityAddTraits(isSelected ? .isSelected : [])
    }

    /// Выбранный день — белое число на синем круге, сегодня — синее число.
    private var numberColor: Color {
        if isSelected { return .white }
        if isToday { return .accentColor }
        return .primary
    }

    /// «Пн», «Вт»…
    private var weekday: String {
        let text = date.formatted(.dateTime.weekday(.abbreviated))
        return text.prefix(1).uppercased() + text.dropFirst()
    }
}

#Preview {
    @Previewable @State var selected = MockData.weekStart
    let days = (0..<7).compactMap { Calendar.current.date(byAdding: .day, value: $0, to: MockData.weekStart) }

    WeekStripView(
        days: days,
        today: MockData.now,
        parity: .odd,
        lessonCounts: [days[0]: 3, days[1]: 2, days[2]: 4],
        selectedDay: $selected
    )
    .padding(Spacing.l)
}
