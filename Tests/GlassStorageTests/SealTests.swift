import CryptoKit
import XCTest
@testable import GlassStorage

final class SealTests: XCTestCase {
    func testRoundTrip() throws {
        let key = SymmetricKey(size: .bits256)
        let sealed = try seal("DE89 3704", key)
        XCTAssertTrue(sealed.hasPrefix(sealedPrefix))
        XCTAssertFalse(sealed.contains("3704"))
        XCTAssertEqual(try seal(sealed, key), sealed)
        XCTAssertEqual(try unseal(sealed, key), "DE89 3704")
        XCTAssertEqual(try seal("", key), "")
        XCTAssertEqual(try unseal("plain", nil), "plain")
    }

    func testTextsThatLookSealedStayReadable() throws {
        let key = SymmetricKey(size: .bits256)
        XCTAssertEqual(try unseal("sealed: cash", nil), "sealed: cash")
        XCTAssertEqual(try unseal("sealed:AAAA", key), "sealed:AAAA")
        XCTAssertEqual(try unseal(seal("sealed: cash", key), key), "sealed: cash")
    }

    func testWrongKeyFails() throws {
        let sealed = try seal("secret", SymmetricKey(size: .bits256))
        XCTAssertThrowsError(try unseal(sealed, SymmetricKey(size: .bits256)))
        XCTAssertThrowsError(try unseal(sealed, nil))
    }
}
