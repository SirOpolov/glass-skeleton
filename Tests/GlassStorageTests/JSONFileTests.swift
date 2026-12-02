import XCTest
@testable import GlassStorage

final class JSONFileTests: XCTestCase {
    private var file: URL!

    override func setUp() {
        file = FileManager.default.temporaryDirectory.appending(path: "glass-\(UUID().uuidString)").appending(path: "entries.json")
    }

    override func tearDown() {
        try? FileManager.default.removeItem(at: file.deletingLastPathComponent())
    }

    func testRoundTrip() throws {
        XCTAssertNil(loadJSONFile([String: Int].self, from: file))
        try saveJSONFile(["2026-12-01": 90], to: file)
        XCTAssertEqual(loadJSONFile([String: Int].self, from: file), ["2026-12-01": 90])
    }

    func testKeepsAnUnreadableFile() throws {
        try FileManager.default.createDirectory(at: file.deletingLastPathComponent(), withIntermediateDirectories: true)
        try Data("not json".utf8).write(to: file)
        XCTAssertNil(loadJSONFile([String: Int].self, from: file))
        XCTAssertEqual(damagedCopy(of: file).lastPathComponent, "entries.damaged.json")
        XCTAssertEqual(try Data(contentsOf: damagedCopy(of: file)), Data("not json".utf8))
    }
}
