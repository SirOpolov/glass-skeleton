import Foundation

/// An SMTP client: TLS on port 465, STARTTLS on any other port, AUTH PLAIN.
public final class SMTP {
    private let connection: Connection

    /// Connects and logs in. Throws the server's message when the server refuses.
    public init(host: String, port: Int, login: String, password: String) async throws {
        let tls = port == 465
        connection = Connection(host: host, port: port, tls: tls)
        try await expect()
        try await send("EHLO [127.0.0.1]")
        if !tls {
            try await send("STARTTLS")
            connection.startTLS()
            try await send("EHLO [127.0.0.1]")
        }
        try await send("AUTH PLAIN " + plainToken(login: login, password: password))
    }

    public func close() {
        connection.close()
    }

    /// Delivers a message built with `mimeMessage` to every recipient and says goodbye.
    public func deliver(from: String, to recipients: [String], message: Data) async throws {
        try await send("MAIL FROM:<" + from + ">")
        for recipient in recipients {
            try await send("RCPT TO:<" + recipient + ">")
        }
        try await send("DATA")
        try await connection.write(dotStuffed(message) + Data("\r\n.\r\n".utf8))
        try await expect()
        try? await send("QUIT")
    }

    private func send(_ command: String) async throws {
        try await connection.send(command + "\r\n")
        try await expect()
    }

    private func expect() async throws {
        var line = ""
        repeat {
            line = String(decoding: try await connection.line(), as: UTF8.self)
        } while line.count > 3 && Array(line)[3] == "-"
        guard line.first == "2" || line.first == "3" else {
            throw MailError(line)
        }
    }
}

/// The AUTH PLAIN token of a login and password.
public func plainToken(login: String, password: String) -> String {
    Data(("\0" + login + "\0" + password).utf8).base64EncodedString()
}

/// The message with a dot doubled at the start of every line, so no line ends the DATA section early.
public func dotStuffed(_ message: Data) -> Data {
    let text = String(decoding: message, as: UTF8.self)
    let lines = text.components(separatedBy: "\r\n").map { $0.hasPrefix(".") ? "." + $0 : $0 }
    return Data(lines.joined(separator: "\r\n").utf8)
}
