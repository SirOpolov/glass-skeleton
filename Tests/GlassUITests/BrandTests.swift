import XCTest
@testable import GlassUI

final class BrandTests: XCTestCase {
    func testFixedBrandIgnoresStoredAccent() {
        let brand = Brand(name: "Fixed", accent: Shade("#112233"), accentPolicy: .fixed)
        XCTAssertEqual(resolvedAccent(brand, stored: "#FF0000"), Shade("#112233"))
        XCTAssertFalse(brand.isSelectable)
        XCTAssertTrue(brand.swatches.isEmpty)
    }

    func testSelectableBrandUsesStoredAccent() {
        let brand = Brand(name: "Open")
        XCTAssertEqual(resolvedAccent(brand, stored: ""), glassGreen)
        XCTAssertEqual(resolvedAccent(brand, stored: "nonsense"), glassGreen)
        XCTAssertEqual(resolvedAccent(brand, stored: "#ff0000"), Shade("#FF0000"))
        XCTAssertEqual(resolvedAccent(brand, stored: accentSwatches[2].light.lowercased()), accentSwatches[2])
    }

    func testSwatchesAreReadable() {
        for shade in accentSwatches {
            XCTAssertGreaterThanOrEqual(contrastRatio(shade.light, "#FFFFFF"), 4.5, shade.light)
            XCTAssertGreaterThanOrEqual(contrastRatio(shade.dark, "#1C1C1E"), 4.5, shade.dark)
        }
    }

    func testTextSizeRange() {
        XCTAssertEqual(textSizeRange(0), .xSmall ... .accessibility5)
        XCTAssertEqual(textSizeRange(3), .large ... .large)
        XCTAssertEqual(textSizeRange(99), .xSmall ... .accessibility5)
        XCTAssertEqual(textSizeNames().count, textSizes.count)
    }

    func testHexOfColor() {
        XCTAssertEqual(hexString(Shade("#18793F").color), "#18793F")
    }
}
