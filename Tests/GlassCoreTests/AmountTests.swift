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

    func testTypesAsWritten() {
        var text = ""
        for key in ["1", "2", ",", "5"] {
            text = typedAmount(text + key, separator: ",")
        }
        XCTAssertEqual(text, "12,5")
        XCTAssertEqual(parseCents(text), 1250)
        XCTAssertEqual(typedAmount("12.5", separator: ","), "12,5")
        XCTAssertEqual(typedAmount("12,5", separator: "."), "12.5")
        XCTAssertEqual(typedAmount(",5", separator: ","), "0,5")
        XCTAssertEqual(typedAmount("007", separator: ","), "7")
        XCTAssertEqual(typedAmount("", separator: ","), "")
        XCTAssertEqual(typedAmount("12,505", separator: ","), "12,50")
        XCTAssertEqual(typedAmount("1,2,3", separator: ","), "1,23")
        XCTAssertEqual(typedAmount("12,50 €", separator: ","), "12,50")
        XCTAssertEqual(typedAmount("1.234,56", separator: ","), "1234,56")
        XCTAssertEqual(typedAmount("1,234.56", separator: "."), "1234.56")
        XCTAssertEqual(typedAmount("1234567890123", separator: "."), "123456789012")
    }

    func testCompletedAmount() {
        XCTAssertEqual(completedAmount("12", separator: ","), "12,00")
        XCTAssertEqual(completedAmount("12,5", separator: ","), "12,50")
        XCTAssertEqual(completedAmount("12.5", separator: ","), "12,50")
        XCTAssertEqual(completedAmount("0", separator: "."), "0.00")
        XCTAssertEqual(completedAmount("", separator: ","), "")
        XCTAssertEqual(completedAmount("abc", separator: ","), "abc")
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
