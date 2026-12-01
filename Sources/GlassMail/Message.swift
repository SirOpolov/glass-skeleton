import Foundation

/// A file attached to a mail.
public struct MailAttachment: Hashable, Identifiable {
    public var id = UUID()
    public var name: String
    public var type: String
    public var data: Data

    public init(name: String, type: String, data: Data) {
        self.name = name
        self.type = type
        self.data = data
    }
}

/// A mail to send: sender, recipients, subject, plain text body, attachments and the message id it answers.
public struct OutgoingMail: Hashable {
    public var from: String
    public var name: String
    public var to: [String]
    public var cc: [String]
    public var subject: String
    public var body: String
    public var attachments: [MailAttachment]
    public var inReplyTo: String

    public init(from: String, name: String = "", to: [String], cc: [String] = [], subject: String, body: String, attachments: [MailAttachment] = [], inReplyTo: String = "") {
        self.from = from
        self.name = name
        self.to = to
        self.cc = cc
        self.subject = subject
        self.body = body
        self.attachments = attachments
        self.inReplyTo = inReplyTo
    }

    /// Every recipient, To and Cc.
    public var recipients: [String] {
        to + cc
    }
}

/// A header value as an RFC 2047 encoded word when it is not plain ASCII.
public func encodeWord(_ text: String) -> String {
    if text.allSatisfy(\.isASCII) {
        return text
    }
    return "=?UTF-8?B?" + Data(text.utf8).base64EncodedString() + "?="
}

/// A text in double quotes with quotes and backslashes escaped, for headers and IMAP commands.
public func quote(_ text: String) -> String {
    "\"" + text.replacingOccurrences(of: "\\", with: "\\\\").replacingOccurrences(of: "\"", with: "\\\"") + "\""
}

/// The addresses of a typed list separated by commas or semicolons, names and brackets removed.
public func addresses(_ text: String) -> [String] {
    text.split { $0 == "," || $0 == ";" }.map { address(String($0)) }.filter { $0.contains("@") }
}

/// A mail as MIME with CRLF line endings: UTF-8 base64 text, multipart with attachments, RFC 2047 headers.
public func mimeMessage(_ mail: OutgoingMail, date: Date = .now, messageID: String = UUID().uuidString, boundary: String = "glass-" + UUID().uuidString) -> Data {
    let formatter = DateFormatter()
    formatter.locale = Locale(identifier: "en_US_POSIX")
    formatter.dateFormat = "EEE, d MMM yyyy HH:mm:ss Z"
    let domain = mail.from.split(separator: "@").last.map(String.init) ?? "localhost"
    let sender = mail.name.isEmpty ? mail.from : (mail.name.allSatisfy(\.isASCII) ? quote(mail.name) : encodeWord(mail.name)) + " <" + mail.from + ">"
    var lines = ["From: " + sender, "To: " + mail.to.joined(separator: ", ")]
    if !mail.cc.isEmpty {
        lines.append("Cc: " + mail.cc.joined(separator: ", "))
    }
    lines += [
        "Subject: " + encodeWord(mail.subject),
        "Date: " + formatter.string(from: date),
        "Message-ID: <" + messageID + "@" + domain + ">",
        "MIME-Version: 1.0",
    ]
    if !mail.inReplyTo.isEmpty {
        lines += ["In-Reply-To: " + mail.inReplyTo, "References: " + mail.inReplyTo]
    }
    let text = [
        "Content-Type: text/plain; charset=utf-8",
        "Content-Transfer-Encoding: base64",
        "",
        Data(mail.body.utf8).base64EncodedString(options: [.lineLength76Characters, .endLineWithCarriageReturn, .endLineWithLineFeed]),
    ]
    if mail.attachments.isEmpty {
        lines += text
    } else {
        lines += ["Content-Type: multipart/mixed; boundary=\"" + boundary + "\"", "", "--" + boundary] + text
        for attachment in mail.attachments {
            let name = encodeWord(attachment.name.replacingOccurrences(of: "\"", with: "'"))
            lines += [
                "--" + boundary,
                "Content-Type: " + attachment.type + "; name=\"" + name + "\"",
                "Content-Disposition: attachment; filename=\"" + name + "\"",
                "Content-Transfer-Encoding: base64",
                "",
                attachment.data.base64EncodedString(options: [.lineLength76Characters, .endLineWithCarriageReturn, .endLineWithLineFeed]),
            ]
        }
        lines.append("--" + boundary + "--")
    }
    return Data(lines.joined(separator: "\r\n").utf8)
}
