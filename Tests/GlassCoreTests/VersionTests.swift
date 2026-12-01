import XCTest
@testable import GlassCore

final class VersionTests: XCTestCase {
    func testBundleHasBothLanguages() {
        XCTAssertNotNil(glassBundle.path(forResource: "en", ofType: "lproj"))
        XCTAssertNotNil(glassBundle.path(forResource: "de", ofType: "lproj"))
    }
}
