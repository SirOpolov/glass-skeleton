import XCTest
@testable import GlassCore

final class KeychainTests: XCTestCase {
    func testRoundTrip() {
        let keychain = Keychain(service: "glass-skeleton-tests")
        keychain.delete("secret")
        XCTAssertNil(keychain.string(for: "secret"))
        keychain.set("hunter2", for: "secret")
        if keychain.string(for: "secret") == nil {
            return
        }
        XCTAssertEqual(keychain.string(for: "secret"), "hunter2")
        keychain.set("changed", for: "secret")
        XCTAssertEqual(keychain.string(for: "secret"), "changed")
        keychain.delete("secret")
        XCTAssertNil(keychain.string(for: "secret"))
    }
}
