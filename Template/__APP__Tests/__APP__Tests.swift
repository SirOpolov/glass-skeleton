import XCTest
@testable import __APP__

final class __APP__Tests: XCTestCase {
    func testBothLanguagesHaveTheSameKeys() throws {
        func keys(_ language: String) throws -> Set<String> {
            let path = try XCTUnwrap(Bundle.main.path(forResource: "Localizable", ofType: "strings", inDirectory: nil, forLocalization: language))
            let table = try XCTUnwrap(NSDictionary(contentsOfFile: path) as? [String: String])
            return Set(table.keys)
        }
        XCTAssertEqual(try keys("en"), try keys("de"))
    }

    func testBrandSpeaksBothLanguages() {
        XCTAssertEqual(brand.languages, ["en", "de"])
    }
}
