import Foundation

/// A received mail as shown in a list: the headers and flags of one UID in one folder.
public struct MailHeader: Codable, Hashable, Identifiable {
    public let uid: Int
    public let folder: String
    public var from: String
    public var to: String
    public var cc: String
    public var subject: String
    public var date: Date
    public var seen: Bool
    public var flagged: Bool
    public var messageID: String

    public init(uid: Int, folder: String, from: String, to: String, cc: String, subject: String, date: Date, seen: Bool, flagged: Bool, messageID: String) {
        self.uid = uid
        self.folder = folder
        self.from = from
        self.to = to
        self.cc = cc
        self.subject = subject
        self.date = date
        self.seen = seen
        self.flagged = flagged
        self.messageID = messageID
    }

    public var id: String {
        folder + "/" + String(uid)
    }
}

/// The readable name of an IMAP folder path: the last part, modified UTF-7 decoded, like "Gelöscht" for "INBOX.Gel&APY-scht".
public func folderName(_ name: String) -> String {
    let last = name.split(whereSeparator: { $0 == "/" || $0 == "." }).last.map(String.init) ?? name
    var result = ""
    var rest = Substring(last)
    while let amp = rest.firstIndex(of: "&") {
        result += rest[..<amp]
        let after = rest[rest.index(after: amp)...]
        guard let dash = after.firstIndex(of: "-") else {
            return result + after
        }
        let chunk = after[..<dash]
        if chunk.isEmpty {
            result += "&"
        } else {
            var encoded = chunk.replacingOccurrences(of: ",", with: "/")
            while encoded.count % 4 != 0 {
                encoded += "="
            }
            if let data = Data(base64Encoded: encoded), let text = String(data: data, encoding: .utf16BigEndian) {
                result += text
            }
        }
        rest = after[after.index(after: dash)...]
    }
    return result + rest
}
