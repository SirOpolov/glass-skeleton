import XCTest
@testable import GlassCore

final class AmountTests: XCTestCase {
    func testParsesAmounts() {
        XCTAssertEqual(parseCents("12,50"), 1250)
        XCTAssertEqual(parseCents("12.5"), 1250)
        XCTAssertEqual(parseCents("1.234,56"), 123456)
        XCTAssertEqual(parseCents("1,234.56"), 123456)
        XCTAssertEqual(parseCents("1 000"), 100000)
        XCTAssertNil(parseCents(""))
        XCTAssertNil(parseCents("-5"))
        XCTAssertNil(parseCents("1,234"))
    }

    func testShiftsLikeACashRegister() {
        XCTAssertEqual(shiftedAmount("1", separator: ","), "0,01")
        XCTAssertEqual(shiftedAmount("1250", separator: ","), "12,50")
        XCTAssertEqual(shiftedAmount("12,505", separator: ","), "125,05")
        XCTAssertEqual(shiftedAmount("1,2", separator: "."), "0.12")
        XCTAssertEqual(shiftedAmount("0", separator: "."), "")
    }

    func testAmountText() {
        XCTAssertEqual(amountText(1250, separator: ","), "12,50")
        XCTAssertEqual(amountText(5, separator: "."), "0.05")
        XCTAssertEqual(amountText(0, separator: "."), "")
    }

    func testInitialsAndBlank() {
        XCTAssertEqual(initials("anna berg"), "AB")
        XCTAssertEqual(initials("Kim"), "K")
        XCTAssertTrue(isBlank("  \n"))
        XCTAssertFalse(isBlank(" a "))
    }
}
