import XCTest
@testable import GlassCalendar

final class DatesTests: XCTestCase {
    func testWeeksStartOnMonday() {
        let rows = weeks(year: 2026, month: 3)
        XCTAssertEqual(rows.first?.compactMap { $0 }.count, 1)
        XCTAssertEqual(rows.first?[6].map(dayKey), "2026-03-01")
        XCTAssertTrue(rows.allSatisfy { $0.count == 7 })
        XCTAssertEqual(rows.flatMap { $0 }.compactMap { $0 }.count, 31)
    }

    func testLeapYear() {
        XCTAssertEqual(daysInMonth(year: 2028, month: 2), 29)
        XCTAssertEqual(daysInMonth(year: 2026, month: 2), 28)
        XCTAssertNotNil(parseDayKey("2028-02-29"))
        XCTAssertNil(parseDayKey("2026-02-29"))
    }

    func testWeekNumbers() {
        XCTAssertEqual(weekNumber(date(2026, 12, 31)), 53)
        XCTAssertEqual(weekNumber(date(2027, 1, 1)), 53)
        XCTAssertEqual(weekNumber(date(2027, 1, 4)), 1)
        XCTAssertEqual(weekNumber(weeks(year: 2026, month: 1)[0]), 1)
    }

    func testKeysRoundTrip() {
        let day = date(2026, 7, 9)
        XCTAssertEqual(dayKey(day), "2026-07-09")
        XCTAssertEqual(parseDayKey("2026-07-09").map(dayKey), "2026-07-09")
        XCTAssertEqual(monthKey(day), "2026-07")
        XCTAssertNil(parseDayKey("2026-13-01"))
        XCTAssertNil(parseMonthKey("2026"))
    }

    func testMonthMath() {
        XCTAssertEqual(addMonths("2026-11", 3), "2027-02")
        XCTAssertEqual(addMonths("2026-01", -1), "2025-12")
        XCTAssertEqual(monthsBetween("2025-12", "2026-03"), 3)
        XCTAssertEqual(monthsBetween("2026-03", "2025-12"), -3)
    }

    func testNames() {
        XCTAssertEqual(weekdaySymbols().count, 7)
        XCTAssertEqual(hoursText(450), "7:30 h")
        XCTAssertEqual(hoursText(-15), "-0:15 h")
    }
}
