import XCTest
@testable import GlassCore

final class LanguageTests: XCTestCase {
    override func tearDown() {
        UserDefaults.standard.removeObject(forKey: languageKey)
    }

    func testStoredLanguageWins() {
        UserDefaults.standard.set("de", forKey: languageKey)
        XCTAssertEqual(appLanguage(), "de")
    }

    func testUnsupportedStoredLanguageFallsBack() {
        UserDefaults.standard.set("fr", forKey: languageKey)
        XCTAssertTrue(defaultLanguages.contains(appLanguage()))
    }

    func testTextSwitchesWithoutRestart() {
        UserDefaults.standard.set("en", forKey: languageKey)
        XCTAssertEqual(glassText("Cancel"), "Cancel")
        UserDefaults.standard.set("de", forKey: languageKey)
        XCTAssertEqual(glassText("Cancel"), "Abbrechen")
    }

    func testLanguageNames() {
        XCTAssertEqual(languageName("de"), "Deutsch")
        XCTAssertEqual(languageName("en"), "English")
    }

    func testBothLanguagesHaveTheSameKeys() throws {
        func keys(_ language: String) throws -> Set<String> {
            let path = try XCTUnwrap(glassBundle.path(forResource: "Localizable", ofType: "strings", inDirectory: nil, forLocalization: language))
            let table = try XCTUnwrap(NSDictionary(contentsOfFile: path) as? [String: String])
            return Set(table.keys)
        }
        XCTAssertEqual(try keys("en"), try keys("de"))
    }
}
