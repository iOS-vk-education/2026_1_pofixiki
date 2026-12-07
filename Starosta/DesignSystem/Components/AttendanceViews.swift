//
//  AttendanceViews.swift
//  Starosta
//
//  Всё, что показывает посещаемость.
//  Figma: «Статус посещения» 79:13, «Отметка присутствия» 104:447.
//

import SwiftUI

/// Кружок со статусом посещения: галочка, «Н», «?» или минус.
/// Статус никогда не показываем только цветом — внутри всегда есть знак.
struct AttendanceStatusView: View {
    let status: AttendanceStatus

    var body: some View {
        symbol
            .foregroundStyle(status.color)
            .frame(width: 28, height: 28)
            .background(status.color.opacity(0.15), in: Circle())
            .accessibilityElement()
            .accessibilityLabel(status.title)
    }

    @ViewBuilder
    private var symbol: some View {
        switch status {
        // Буквы — как в макете, .headline (17, полужирный); значки чуть меньше, чтобы не вылезали из круга.
        case .present: Image(systemName: "checkmark").font(.subheadline.weight(.semibold))
        case .absent: Text("Н").font(.headline)
        case .appealed: Text("?").font(.headline)
        case .notMarked: Image(systemName: "minus").font(.subheadline.weight(.semibold))
        }
    }
}

/// Отметка присутствия на экране 14: синий кружок с галочкой или пустой кружок.
struct AttendanceMark: View {
    let isPresent: Bool

    var body: some View {
        Image(systemName: isPresent ? "checkmark.circle.fill" : "circle")
            .font(.title)
            .foregroundStyle(isPresent ? Color.accentColor : Color.secondary)
            .accessibilityLabel(isPresent ? "Присутствует" : "Отсутствует")
    }
}

extension AttendanceStatus {
    /// Цвет статуса. Свои цвета лежат в Assets.xcassets, «Не отмечен» — системный серый.
    var color: Color {
        switch self {
        case .present: .attendancePresent
        case .absent: .attendanceAbsent
        case .appealed: .attendanceAppeal
        case .notMarked: Color(.systemGray)
        }
    }
}

#Preview {
    VStack(spacing: Spacing.l) {
        HStack {
            ForEach(AttendanceStatus.allCases, id: \.self) { status in
                AttendanceStatusView(status: status)
            }
        }
        HStack {
            AttendanceMark(isPresent: true)
            AttendanceMark(isPresent: false)
        }
    }
    .padding()
}
