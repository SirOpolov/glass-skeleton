import XCTest
@testable import GlassStorage

extension Note: Stamped {}

final class MergeTests: XCTestCase {
    func testMergeKeepsNewerAndAddsNew() {
        let shared = UUID()
        let old = Date(timeIntervalSince1970: 100)
        let new = Date(timeIntervalSince1970: 200)
        let local = [Note(id: shared, text: "local", updatedAt: old), Note(text: "only local")]
        let incoming = [Note(id: shared, text: "incoming", updatedAt: new), Note(text: "only incoming")]
        let result = mergeNewer(local, incoming)
        XCTAssertEqual(result.items.map(\.text), ["incoming", "only local", "only incoming"])
        XCTAssertEqual(result.added, 1)
        XCTAssertEqual(result.updated, 1)
    }

    func testOlderOrUndatedNeverWins() {
        let shared = UUID()
        let local = [Note(id: shared, text: "local", updatedAt: Date(timeIntervalSince1970: 200))]
        XCTAssertEqual(mergeNewer(local, [Note(id: shared, text: "old", updatedAt: Date(timeIntervalSince1970: 100))]).items.map(\.text), ["local"])
        XCTAssertEqual(mergeNewer(local, [Note(id: shared, text: "undated")]).updated, 0)
        XCTAssertEqual(mergeNewer(local, []).items.count, 1)
    }
}
