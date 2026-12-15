//
//  AttendanceViews.swift
//  Starosta
//
//  Figma: «Статус посещения» 79:13, «Отметка присутствия» 104:447.
//

import SwiftUI

/// Смысл статуса передаёт знак (✓, Н, ?, –), цвет только дублирует его.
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
        // SF Symbols крупнее букв того же кегля, поэтому у них шрифт меньше.
        case .present: Image(systemName: "checkmark").font(.subheadline.weight(.semibold))
        case .absent: Text("Н").font(.headline)
        case .appealed: Text("?").font(.headline)
        case .notMarked: Image(systemName: "minus").font(.subheadline.weight(.semibold))
        }
    }
}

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
