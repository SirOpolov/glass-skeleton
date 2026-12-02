import XCTest
@testable import GlassCore

final class ShadeTests: XCTestCase {
    func testParsesHex() {
        let value = rgb("#FF8000")
        XCTAssertEqual(value?.red, 1)
        XCTAssertEqual(value?.green ?? 0, 128.0 / 255, accuracy: 0.0001)
        XCTAssertEqual(value?.blue, 0)
        XCTAssertNotNil(rgb("ff8000"))
        XCTAssertNil(rgb("#FFF"))
        XCTAssertNil(rgb("#GGGGGG"))
    }

    func testHexRoundTrip() {
        let value = rgb("#18793F")!
        XCTAssertEqual(hex(red: value.red, green: value.green, blue: value.blue), "#18793F")
        XCTAssertEqual(hex(red: 2, green: -1, blue: 0.5), "#FF0080")
    }

    func testContrast() {
        XCTAssertEqual(contrastRatio("#000000", "#FFFFFF"), 21, accuracy: 0.01)
        XCTAssertEqual(contrastRatio("#FFFFFF", "#FFFFFF"), 1, accuracy: 0.01)
        XCTAssertEqual(contrastRatio("#767676", "#FFFFFF"), 4.54, accuracy: 0.01)
    }

    func testContrastForeground() {
        XCTAssertEqual(contrastForeground("#000000"), "#FFFFFF")
        XCTAssertEqual(contrastForeground("#1C1B1F"), "#FFFFFF")
        XCTAssertEqual(contrastForeground("#FFFFFF"), "#000000")
        XCTAssertEqual(contrastForeground("#E0E0E0"), "#000000")
        XCTAssertEqual(contrastForeground("#808080"), "#FFFFFF")
    }

    func testSingleHexShade() {
        XCTAssertEqual(Shade("#123456"), Shade(light: "#123456", dark: "#123456"))
    }
}
