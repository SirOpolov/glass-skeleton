import XCTest
@testable import GlassMail

final class MailTests: XCTestCase {
    private let date = Date(timeIntervalSince1970: 1_780_000_000)

    func testPlainMessage() {
        let mail = OutgoingMail(from: "kim@example.com", name: "Kim Lee", to: ["ana@example.com"], subject: "Hello", body: "Hi there")
        let text = String(decoding: mimeMessage(mail, date: date, messageID: "id1"), as: UTF8.self)
        XCTAssertTrue(text.hasPrefix("From: \"Kim Lee\" <kim@example.com>\r\nTo: ana@example.com\r\n"))
        XCTAssertTrue(text.contains("Subject: Hello\r\n"))
        XCTAssertTrue(text.contains("Message-ID: <id1@example.com>\r\n"))
        XCTAssertTrue(text.contains(Data("Hi there".utf8).base64EncodedString()))
        XCTAssertFalse(text.contains("multipart"))
        XCTAssertFalse(text.replacingOccurrences(of: "\r\n", with: "").contains("\n"))
    }

    func testUnicodeHeaders() {
        let mail = OutgoingMail(from: "kim@example.com", name: "Jürgen", to: ["ana@example.com"], cc: ["bo@example.com"], subject: "Grüße", body: "", inReplyTo: "<x@y>")
        let text = String(decoding: mimeMessage(mail, date: date, messageID: "id"), as: UTF8.self)
        XCTAssertTrue(text.contains("From: " + encodeWord("Jürgen") + " <kim@example.com>"))
        XCTAssertTrue(text.contains("Subject: =?UTF-8?B?"))
        XCTAssertTrue(text.contains("Cc: bo@example.com\r\n"))
        XCTAssertTrue(text.contains("In-Reply-To: <x@y>\r\n"))
        XCTAssertEqual(decodeWords(encodeWord("Grüße")), "Grüße")
        XCTAssertEqual(mail.recipients, ["ana@example.com", "bo@example.com"])
    }

    func testAttachmentsRoundTrip() {
        let file = MailAttachment(name: "notes.txt", type: "text/plain", data: Data("note".utf8))
        let mail = OutgoingMail(from: "kim@example.com", to: ["ana@example.com"], subject: "Files", body: "See attached", attachments: [file])
        let raw = mimeMessage(mail, date: date, messageID: "id", boundary: "b1")
        let text = String(decoding: raw, as: UTF8.self)
        XCTAssertTrue(text.contains("Content-Type: multipart/mixed; boundary=\"b1\""))
        XCTAssertTrue(text.hasSuffix("--b1--"))
        let content = parseMail(raw)
        XCTAssertEqual(content.text, "See attached")
        XCTAssertEqual(content.attachments.first?.name, "notes.txt")
        XCTAssertEqual(content.attachments.first?.data, Data("note".utf8))
    }

    func testDotStuffingAndToken() {
        XCTAssertEqual(String(decoding: dotStuffed(Data("a\r\n.b\r\n..c".utf8)), as: UTF8.self), "a\r\n..b\r\n...c")
        XCTAssertEqual(plainToken(login: "a", password: "b"), Data("\0a\0b".utf8).base64EncodedString())
    }

    func testAddresses() {
        XCTAssertEqual(addresses("Ana <ana@example.com>, bo@example.com; nope"), ["ana@example.com", "bo@example.com"])
        XCTAssertEqual(senderName("\"Ana Berg\" <ana@example.com>"), "Ana Berg")
        XCTAssertEqual(senderName("ana@example.com"), "ana@example.com")
        XCTAssertEqual(quote("a\"b\\c"), "\"a\\\"b\\\\c\"")
    }

    func testParsesHeadersAndDates() {
        let headers = parseHeaders(Data("Subject: Hello\r\n World\r\nFrom: a@b.c\r\n".utf8))
        XCTAssertEqual(headers["subject"], "Hello World")
        XCTAssertEqual(headers["from"], "a@b.c")
        XCTAssertEqual(parseDate("Tue, 1 Dec 2026 12:00:00 +0000")?.timeIntervalSince1970, 1_796_126_400)
        XCTAssertNil(parseDate("yesterday"))
        XCTAssertEqual(decodeWords("=?ISO-8859-1?Q?Gr=FC=DFe?="), "Grüße")
    }

    func testParsesFetchResponses() {
        let response = Data("* 1 FETCH (UID 42 FLAGS (\\Seen \\Flagged) BODY[HEADER.FIELDS (SUBJECT)] {9}\r\nSubject:x)\r\n".utf8)
        let items = fetches(response)
        XCTAssertEqual(items.count, 1)
        XCTAssertEqual(items[0]["UID"]?.string, "42")
        XCTAssertTrue(isSeen(items[0]["FLAGS"]))
        XCTAssertTrue(hasFlag(items[0]["FLAGS"], "\\flagged"))
        XCTAssertEqual(items[0]["BODY"]?.string, "Subject:x")
    }

    func testFolderNames() {
        XCTAssertEqual(folderName("INBOX.Gel&APY-scht"), "Gelöscht")
        XCTAssertEqual(folderName("Archive/2026"), "2026")
        XCTAssertEqual(folderName("Tom &- Jerry"), "Tom & Jerry")
    }

    func testStripsHTML() {
        XCTAssertEqual(stripHTML("<style>x</style><p>Hi&nbsp;there</p>Bye"), "Hi there\nBye")
        XCTAssertEqual(escapeHTML("<a&b>"), "&lt;a&amp;b&gt;")
    }
}
