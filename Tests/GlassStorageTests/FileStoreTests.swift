import XCTest
@testable import GlassStorage

struct Note: Codable, Identifiable, Equatable {
    var id = UUID()
    var text: String
    var updatedAt: Date?
}

final class FileStoreTests: XCTestCase {
    private var store: JSONFileStore<Note>!

    override func setUp() {
        store = JSONFileStore(directory: FileManager.default.temporaryDirectory.appending(path: "glass-\(UUID().uuidString)"), prefix: "note")
    }

    override func tearDown() {
        try? FileManager.default.removeItem(at: store.directory)
    }

    func testSaveLoadDelete() throws {
        XCTAssertTrue(store.load().items.isEmpty)
        let note = Note(text: "Hello", updatedAt: Date(timeIntervalSince1970: 1_000_000))
        try store.save(note)
        XCTAssertTrue(store.contains(note.id))
        XCTAssertEqual(store.load().items, [note])
        try store.delete(note.id)
        XCTAssertFalse(store.contains(note.id))
        try store.delete(note.id)
    }

    func testBrokenFilesAreReportedAndKept() throws {
        try store.save(Note(text: "fine"))
        let id = UUID()
        try Data("{nope".utf8).write(to: store.file(id))
        try Data("{}".utf8).write(to: store.directory.appending(path: "other.json"))
        let result = store.load()
        XCTAssertEqual(result.items.count, 1)
        XCTAssertEqual(result.broken, ["note-\(id.uuidString).json"])
        XCTAssertTrue(store.contains(id))
    }

    func testJSONDates() throws {
        let note = Note(text: "x", updatedAt: Date(timeIntervalSince1970: 0))
        let text = String(decoding: try encodeJSON(note), as: UTF8.self)
        XCTAssertTrue(text.contains("1970-01-01T00:00:00Z"))
        XCTAssertEqual(try decodeJSON(Note.self, from: encodeJSON(note)), note)
    }
}
