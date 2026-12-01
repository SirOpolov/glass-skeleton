import Foundation
import GlassCore

/// The ISO 8601 calendar in the app language and the current time zone: weeks start on Monday, week 1 holds the
/// first Thursday of the year.
public func isoCalendar() -> Calendar {
    var calendar = Calendar(identifier: .iso8601)
    calendar.locale = appLocale()
    calendar.timeZone = .current
    return calendar
}

/// Noon of a day, so time zone changes never move it to another day.
public func date(_ year: Int, _ month: Int, _ day: Int) -> Date {
    isoCalendar().date(from: DateComponents(year: year, month: month, day: day, hour: 12)) ?? .now
}

/// The number of days of a month.
public func daysInMonth(year: Int, month: Int) -> Int {
    isoCalendar().range(of: .day, in: .month, for: date(year, month, 1))?.count ?? 30
}

/// The weeks of a month from Monday to Sunday. Days outside the month are nil.
public func weeks(year: Int, month: Int) -> [[Date?]] {
    let calendar = isoCalendar()
    let first = date(year, month, 1)
    let offset = (calendar.component(.weekday, from: first) + 5) % 7
    var cells: [Date?] = Array(repeating: nil, count: offset)
    for day in 1...daysInMonth(year: year, month: month) {
        cells.append(date(year, month, day))
    }
    while cells.count % 7 != 0 {
        cells.append(nil)
    }
    return stride(from: 0, to: cells.count, by: 7).map { Array(cells[$0..<$0 + 7]) }
}

/// The ISO week number of a day, from 1 to 53.
public func weekNumber(_ day: Date) -> Int {
    isoCalendar().component(.weekOfYear, from: day)
}

/// The ISO week number of a week of `weeks`, nil for a week without days.
public func weekNumber(_ week: [Date?]) -> Int? {
    week.compactMap { $0 }.first.map { weekNumber($0) }
}

/// True when both dates are on the same day.
public func isSameDay(_ first: Date, _ second: Date) -> Bool {
    isoCalendar().isDate(first, inSameDayAs: second)
}

/// The "YYYY-MM-DD" key of a day, for storing days as text.
public func dayKey(_ day: Date) -> String {
    let parts = isoCalendar().dateComponents([.year, .month, .day], from: day)
    return String(format: "%04d-%02d-%02d", parts.year ?? 0, parts.month ?? 0, parts.day ?? 0)
}

/// The day of a "YYYY-MM-DD" key, nil when it is malformed or no real day.
public func parseDayKey(_ key: String) -> Date? {
    let parts = key.split(separator: "-").compactMap { Int($0) }
    guard parts.count == 3, (1...12).contains(parts[1]), (1...daysInMonth(year: parts[0], month: parts[1])).contains(parts[2]) else { return nil }
    return date(parts[0], parts[1], parts[2])
}

/// The "YYYY-MM" key of a month.
public func monthKey(year: Int, month: Int) -> String {
    String(format: "%04d-%02d", year, month)
}

/// The "YYYY-MM" key of the month of a day.
public func monthKey(_ day: Date) -> String {
    String(dayKey(day).prefix(7))
}

/// Year and month of a "YYYY-MM" key, nil when it is malformed.
public func parseMonthKey(_ key: String) -> (year: Int, month: Int)? {
    let parts = key.split(separator: "-").compactMap { Int($0) }
    guard parts.count == 2, (1...12).contains(parts[1]) else { return nil }
    return (parts[0], parts[1])
}

/// The month `count` months after a "YYYY-MM" key, before it for a negative count. The key itself when malformed.
public func addMonths(_ key: String, _ count: Int) -> String {
    guard let parts = parseMonthKey(key) else { return key }
    let index = parts.year * 12 + parts.month - 1 + count
    return monthKey(year: index / 12, month: index % 12 + 1)
}

/// The number of months from one "YYYY-MM" key to another, negative when `to` is earlier. 0 for malformed keys.
public func monthsBetween(_ from: String, _ to: String) -> Int {
    guard let start = parseMonthKey(from), let end = parseMonthKey(to) else { return 0 }
    return (end.year - start.year) * 12 + end.month - start.month
}

/// The very short weekday names from Monday to Sunday in the app language, like "M" or "Mo".
public func weekdaySymbols() -> [String] {
    let symbols = isoCalendar().shortStandaloneWeekdaySymbols
    return Array(symbols[1...] + symbols[..<1])
}

/// The name of a month from 1 to 12 in the app language, like "March".
public func monthName(_ month: Int) -> String {
    let symbols = isoCalendar().standaloneMonthSymbols
    return symbols.indices.contains(month - 1) ? symbols[month - 1] : String(month)
}

/// The short name of a month from 1 to 12 in the app language, like "Mar".
public func shortMonthName(_ month: Int) -> String {
    let symbols = isoCalendar().shortStandaloneMonthSymbols
    return symbols.indices.contains(month - 1) ? symbols[month - 1] : String(month)
}

/// Month and year in the app language, like "March 2026".
public func monthTitle(year: Int, month: Int) -> String {
    let formatter = DateFormatter()
    formatter.calendar = isoCalendar()
    formatter.locale = appLocale()
    formatter.setLocalizedDateFormatFromTemplate("MMMMyyyy")
    return formatter.string(from: date(year, month, 1))
}

/// A day in full in the app language, like "Monday, 2 March 2026", for VoiceOver and headers.
public func longDayName(_ day: Date) -> String {
    day.formatted(.dateTime.weekday(.wide).day().month(.wide).year().locale(appLocale()))
}

/// Minutes as hours and minutes, like "7:30 h".
public func hoursText(_ minutes: Int) -> String {
    (minutes < 0 ? "-" : "") + String(format: "%d:%02d h", abs(minutes) / 60, abs(minutes) % 60)
}
