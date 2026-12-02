import XCTest
@testable import GlassStorage

final class BackupTests: XCTestCase {
    func testRoundTrip() throws {
        let data = Data("backup".utf8)
        let sealed = try sealData(data, password: "correct horse", rounds: 1000)
        XCTAssertTrue(isSealed(sealed))
        XCTAssertFalse(isSealed(data))
        XCTAssertFalse(String(decoding: sealed, as: UTF8.self).contains("backup"))
        XCTAssertEqual(try openSealed(sealed, password: "correct horse"), data)
    }

    func testWrongPasswordAndTampering() throws {
        let sealed = try sealData(Data("backup".utf8), password: "correct horse", rounds: 1000)
        XCTAssertThrowsError(try openSealed(sealed, password: "wrong horse"))
        var file = try JSONDecoder().decode(SealedFile.self, from: sealed)
        file.box[file.box.count - 1] ^= 1
        XCTAssertThrowsError(try openSealed(try JSONEncoder().encode(file), password: "correct horse"))
        XCTAssertThrowsError(try openSealed(Data("{}".utf8), password: "correct horse"))
    }

    func testOwnFormatName() throws {
        let sealed = try sealData(Data("backup".utf8), password: "correct horse", rounds: 1000, format: "app-backup")
        XCTAssertTrue(isSealed(sealed, format: "app-backup"))
        XCTAssertFalse(isSealed(sealed))
        XCTAssertThrowsError(try openSealed(sealed, password: "correct horse"))
        XCTAssertEqual(try openSealed(sealed, password: "correct horse", format: "app-backup"), Data("backup".utf8))
    }

    func testTooManyRoundsAreRefused() throws {
        var file = try JSONDecoder().decode(SealedFile.self, from: sealData(Data("backup".utf8), password: "correct horse", rounds: 1000))
        file.rounds = maximumRounds + 1
        XCTAssertThrowsError(try openSealed(try JSONEncoder().encode(file), password: "correct horse"))
        file.rounds = 0
        XCTAssertThrowsError(try openSealed(try JSONEncoder().encode(file), password: "correct horse"))
    }

    func testPasswordErrors() {
        XCTAssertEqual(passwordErrors("short", "short").count, 1)
        XCTAssertEqual(passwordErrors("long enough", "other").count, 1)
        XCTAssertTrue(passwordErrors("long enough", "long enough").isEmpty)
    }
}
