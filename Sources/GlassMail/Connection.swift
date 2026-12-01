import Foundation
import GlassCore

/// A mail error with the server's or a readable message.
public struct MailError: LocalizedError {
    public let message: String

    public init(_ message: String) {
        self.message = message
    }

    public var errorDescription: String? {
        message
    }
}

/// A line based TCP connection to a mail server, with TLS right away or later through STARTTLS.
public final class Connection {
    private let task: URLSessionStreamTask
    private var buffer = Data()

    /// Connects to `host` on `port`, with TLS from the start when `tls` is true.
    public init(host: String, port: Int, tls: Bool) {
        task = URLSession.shared.streamTask(withHostName: host, port: port)
        task.resume()
        if tls {
            task.startSecureConnection()
        }
    }

    /// Switches the connection to TLS after STARTTLS.
    public func startTLS() {
        task.startSecureConnection()
    }

    public func close() {
        task.cancel()
    }

    /// Sends a text as UTF-8.
    public func send(_ text: String) async throws {
        try await write(Data(text.utf8))
    }

    public func write(_ data: Data) async throws {
        try await task.write(data, timeout: 30)
    }

    /// The next line without its CRLF.
    public func line() async throws -> Data {
        let separator = Data("\r\n".utf8)
        while true {
            if let range = buffer.range(of: separator) {
                let line = Data(buffer[buffer.startIndex..<range.lowerBound])
                buffer = Data(buffer[range.upperBound...])
                return line
            }
            try await fill()
        }
    }

    /// The next `count` bytes, for IMAP literals.
    public func bytes(_ count: Int) async throws -> Data {
        while buffer.count < count {
            try await fill()
        }
        let data = Data(buffer.prefix(count))
        buffer = Data(buffer.dropFirst(count))
        return data
    }

    private func fill() async throws {
        let (data, end) = try await task.readData(ofMinLength: 1, maxLength: 65536, timeout: 30)
        if let data, !data.isEmpty {
            buffer.append(data)
            return
        }
        if end {
            throw MailError(glassText("Connection closed by server"))
        }
    }
}
