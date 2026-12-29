//
//  MockData.swift
//  Starosta
//
//  Моковые данные. Совпадают с макетами в Figma (раздел 9 спеки):
//  сегодня понедельник 7 декабря 2026, нечётная неделя, группа ИУ1-73,
//  пользователь — староста Пётр Иванов.
//

import Foundation

enum MockData {

    // MARK: - Даты

    /// «Сейчас» для моков: 7 декабря 2026, 11:15 — идёт вторая пара.
    static let now = date(day: 7, hour: 11, minute: 15)
    static let weekParity = WeekParity.odd
    /// Понедельник недели, которую показывает лента дней (7–13 декабря).
    static let weekStart = date(day: 7, hour: 0, minute: 0)

    static func date(day: Int, hour: Int, minute: Int) -> Date {
        let components = DateComponents(year: 2026, month: 12, day: day, hour: hour, minute: minute)
        return Calendar.current.date(from: components) ?? .now
    }

    // MARK: - Группа

    static let group = StudyGroup(
        id: "group-iu1-73",
        name: "ИУ1-73",
        university: "Технический университет",
        inviteCode: "K7R2M9",
        headmanID: "s11",
        oddWeekStart: weekStart
    )

    /// Текущий пользователь на экранах расписания и журнала.
    static var currentStudent: Student {
        students.first { $0.id == "s11" }!
    }

    static let students: [Student] = [
        student("s01", "Абрамова", "Анна", "Викторовна"),
        student("s02", "Белов", "Кирилл", "Дмитриевич"),
        student("s03", "Борисов", "Илья", "Андреевич"),
        student("s04", "Васильева", "Екатерина", "Павловна"),
        Student(id: "s05", lastName: "Волкова", firstName: "Дарья", middleName: "Сергеевна",
                role: .student, birthday: date(day: 7, hour: 0, minute: 0), groupID: group.id),
        student("s06", "Гончаров", "Артём", "Ильич"),
        student("s07", "Давыдова", "Полина", "Романовна"),
        student("s08", "Егоров", "Никита", "Алексеевич"),
        student("s09", "Жукова", "Софья", "Андреевна"),
        student("s10", "Захаров", "Максим", "Евгеньевич"),
        student("s11", "Иванов", "Пётр", "Сергеевич", role: .headman),
        student("s12", "Козлова", "Вероника", "Игоревна"),
        // Самое длинное ФИО: на нём проверяем, что вёрстка не ломается.
        student("s13", "Константинопольский-Добровольский", "Александр", "Владимирович"),
        student("s14", "Лебедев", "Тимофей", "Олегович"),
        student("s15", "Морозова", "Алина", "Денисовна"),
        student("s16", "Никитин", "Роман", "Викторович"),
        student("s17", "Орлова", "Ксения", "Михайловна"),
        student("s18", "Павлов", "Даниил", "Сергеевич"),
        student("s19", "Романова", "Елизавета", "Юрьевна"),
        student("s20", "Сергеев", "Матвей", "Антонович"),
        student("s21", "Смирнова", "Мария", "Олеговна"),
        student("s22", "Тихонов", "Владислав", "Ильич"),
        student("s23", "Ульянова", "Арина", "Константиновна"),
        student("s24", "Фёдоров", "Глеб", "Игоревич"),
        student("s25", "Яковлева", "Ева", "Максимовна"),
    ]

    private static func student(_ id: String, _ lastName: String, _ firstName: String,
                                _ middleName: String?, role: Role = .student,
                                groupID: String? = group.id) -> Student {
        Student(id: id, lastName: lastName, firstName: firstName, middleName: middleName,
                role: role, birthday: nil, groupID: groupID)
    }

    static let joinRequests: [JoinRequest] = [
        JoinRequest(id: "jr1", groupID: group.id,
                    student: student("n1", "Кравцов", "Даниил", nil, groupID: nil),
                    createdAt: date(day: 7, hour: 9, minute: 40)),
        JoinRequest(id: "jr2", groupID: group.id,
                    student: student("n2", "Лаптева", "Ника", nil, groupID: nil),
                    createdAt: date(day: 6, hour: 21, minute: 15)),
    ]

    // MARK: - Расписание

    static let lessons: [Lesson] = [
        // Понедельник, 7 декабря — эти три пары нарисованы в макетах.
        lesson("l1", day: 7, from: (9, 0), to: (10, 35), "Математический анализ", .lecture,
               "392 ГЗ", "Смирнов Алексей Викторович"),
        lesson("l2", day: 7, from: (10, 50), to: (12, 25), "Теория вероятностей", .seminar,
               "218 Л", "Кузнецова Ольга Павловна"),
        lesson("l3", day: 7, from: (12, 40), to: (14, 15), "Базы данных", .lab,
               "515 ГЗ", "Орлов Денис Игоревич"),
        // Остальные дни недели — чтобы у ленты дней были точки пар.
        lesson("l4", day: 8, from: (9, 0), to: (10, 35), "Базы данных", .lecture,
               "305 ГЗ", "Орлов Денис Игоревич"),
        lesson("l5", day: 8, from: (10, 50), to: (12, 25), "Теория вероятностей", .lecture,
               "218 Л", "Кузнецова Ольга Павловна"),
        lesson("l6", day: 9, from: (10, 50), to: (12, 25), "Математический анализ", .seminar,
               "401 ГЗ", "Смирнов Алексей Викторович"),
        lesson("l7", day: 9, from: (12, 40), to: (14, 15), "Физика", .lecture,
               "116 Л", "Белова Наталья Сергеевна"),
        lesson("l8", day: 9, from: (14, 30), to: (16, 5), "Физика", .lab,
               "520 ГЗ", "Белова Наталья Сергеевна"),
        lesson("l9", day: 10, from: (9, 0), to: (10, 35), "Иностранный язык", .seminar,
               "704 ГЗ", "Миллер Анна Петровна"),
        lesson("l10", day: 10, from: (10, 50), to: (12, 25), "Математический анализ", .lecture,
               "392 ГЗ", "Смирнов Алексей Викторович"),
        lesson("l11", day: 10, from: (12, 40), to: (14, 15), "Базы данных", .lab,
               "515 ГЗ", "Орлов Денис Игоревич"),
        lesson("l12", day: 10, from: (14, 30), to: (16, 5), "Физика", .seminar,
               "301 Л", "Белова Наталья Сергеевна"),
        lesson("l13", day: 11, from: (10, 50), to: (12, 25), "Теория вероятностей", .seminar,
               "218 Л", "Кузнецова Ольга Павловна"),
        lesson("l14", day: 11, from: (12, 40), to: (14, 15), "Иностранный язык", .seminar,
               "704 ГЗ", "Миллер Анна Петровна"),
        lesson("l15", day: 12, from: (9, 0), to: (10, 35), "Физкультура", .seminar,
               "Спорткомплекс", "Сидоров Олег Иванович"),
    ]

    private static func lesson(_ id: String, day: Int, from: (Int, Int), to: (Int, Int),
                               _ subject: String, _ type: LessonType,
                               _ room: String, _ teacher: String) -> Lesson {
        Lesson(id: id, groupID: group.id, subject: subject, type: type, room: room, teacher: teacher,
               start: date(day: day, hour: from.0, minute: from.1),
               end: date(day: day, hour: to.0, minute: to.1))
    }

    static let notes: [Note] = [
        Note(id: "n-l1", lessonID: "l1",
             text: "Конспект шестой лекции выложен в чате группы. На следующей лекции коллоквиум по пределам.",
             authorName: "Пётр Иванов", updatedAt: date(day: 7, hour: 10, minute: 40)),
        Note(id: "n-l2", lessonID: "l2",
             text: "Принести решённое домашнее задание по формуле Байеса.",
             authorName: "Пётр Иванов", updatedAt: date(day: 6, hour: 19, minute: 5)),
    ]

    // MARK: - Посещаемость

    /// Кто не был на «Теории вероятностей». Петра (s11) ещё не отметили —
    /// в макете у него «Не отмечен», поэтому присутствуют 18 из 25.
    private static let seminarAbsentIDs: Set<String> = ["s03", "s07", "s12", "s13", "s17", "s22"]
    /// Кто не был на «Математическом анализе»: Пётр и трое, кто подал жалобы.
    private static let lectureAbsentIDs: Set<String> = ["s03", "s11", "s12", "s22"]

    static let attendance: [Attendance] =
        students.map { student in
            Attendance(id: "l1-\(student.id)", lessonID: "l1", studentID: student.id,
                       status: lectureAbsentIDs.contains(student.id) ? .absent : .present,
                       markedAt: date(day: 7, hour: 9, minute: 12))
        }
        + students.filter { $0.id != "s11" }.map { student in
            Attendance(id: "l2-\(student.id)", lessonID: "l2", studentID: student.id,
                       status: seminarAbsentIDs.contains(student.id) ? .absent : .present,
                       markedAt: date(day: 7, hour: 10, minute: 58))
        }

    /// Пропуски за семестр («Пропусков: 3» в списке группы).
    static let absenceCounts: [String: Int] = [
        "s01": 1, "s02": 0, "s03": 3, "s04": 0, "s05": 2, "s06": 1, "s07": 4, "s08": 0,
        "s09": 1, "s10": 2, "s11": 1, "s12": 5, "s13": 6, "s14": 0, "s15": 1, "s16": 0,
        "s17": 3, "s18": 2, "s19": 0, "s20": 1, "s21": 0, "s22": 4, "s23": 0, "s24": 1, "s25": 2,
    ]

    static let appeals: [Appeal] = [
        Appeal(id: "a1", lessonID: "l1", studentID: "s03",
               comment: "Был на лекции, сидел в последнем ряду. Могу показать конспект.",
               createdAt: date(day: 7, hour: 10, minute: 50), status: .pending),
        Appeal(id: "a2", lessonID: "l1", studentID: "s12",
               comment: "Опоздала на 10 минут, но была на паре.",
               createdAt: date(day: 7, hour: 10, minute: 52), status: .pending),
        Appeal(id: "a3", lessonID: "l1", studentID: "s22",
               comment: "Был, отвечал у доски.",
               createdAt: date(day: 7, hour: 11, minute: 5), status: .pending),
    ]
}
