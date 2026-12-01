import XCTest
@testable import GlassUI

final class GlassUITests: XCTestCase {
    func testReexportsCore() {
        XCTAssertFalse(glassVersion.isEmpty)
    }
}
