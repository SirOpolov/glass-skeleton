import XCTest
import SwiftUI
@testable import GlassUI

final class IsShowingTests: XCTestCase {
    private struct Row: Identifiable {
        let id: Int
    }

    func testShowsOnlyTheMatchingRow() {
        var item: Row? = Row(id: 2)
        let binding = Binding(get: { item }, set: { item = $0 })
        XCTAssertTrue(isShowing(binding, 2).wrappedValue)
        XCTAssertFalse(isShowing(binding, 1).wrappedValue)
        item = nil
        XCTAssertFalse(isShowing(binding, 2).wrappedValue)
    }

    func testClosingClearsTheItem() {
        var item: Row? = Row(id: 2)
        let binding = Binding(get: { item }, set: { item = $0 })
        isShowing(binding, 2).wrappedValue = false
        XCTAssertNil(item)
    }
}
