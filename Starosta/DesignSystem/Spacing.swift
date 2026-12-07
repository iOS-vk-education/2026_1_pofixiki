//
//  Spacing.swift
//  Starosta
//
//  Шкала отступов и скруглений из спеки (раздел 3). Других значений в интерфейсе нет.
//
//  Цвета отдельно объявлять не нужно: Xcode сам создаёт их из Assets.xcassets,
//  например Color.attendancePresent или Color.lessonLecture.
//  Системные цвета берём системными: Color(.secondarySystemGroupedBackground) и т. п.
//

import CoreGraphics

enum Spacing {
    static let xs: CGFloat = 4
    static let s: CGFloat = 8
    static let m: CGFloat = 12
    static let l: CGFloat = 16     // поля экрана, отступы внутри карточек
    static let xl: CGFloat = 24    // между смысловыми блоками экрана
    static let xxl: CGFloat = 32
    static let xxxl: CGFloat = 48
}

enum Radius {
    static let xs: CGFloat = 4
    static let sm: CGFloat = 8
    static let md: CGFloat = 12
    static let lg: CGFloat = 16    // карточки и списки
    static let xl: CGFloat = 24
}
