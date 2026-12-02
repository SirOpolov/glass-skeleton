import Foundation
import GlassCore

/// A storage error with a readable message.
public struct StorageError: LocalizedError, Equatable {
    public let message: String

    public init(_ message: String) {
        self.message = message
    }

    public var errorDescription: String? {
        message
    }
}

/// JSON the same way everywhere: ISO 8601 dates, sorted keys, so files stay stable and readable.
public func encodeJSON<T: Encodable>(_ value: T) throws -> Data {
    let encoder = JSONEncoder()
    encoder.dateEncodingStrategy = .iso8601
    encoder.outputFormatting = [.sortedKeys, .prettyPrinted]
    return try encoder.encode(value)
}

/// JSON written by `encodeJSON`.
public func decodeJSON<T: Decodable>(_ type: T.Type, from data: Data) throws -> T {
    let decoder = JSONDecoder()
    decoder.dateDecodingStrategy = .iso8601
    return try decoder.decode(type, from: data)
}

/// A folder in Application Support, the usual home of app data.
public func supportFolder(_ name: String) -> URL {
    FileManager.default.urls(for: .applicationSupportDirectory, in: .userDomainMask)[0].appending(path: name)
}

/// One JSON file per item in a folder, named "<prefix>-<id>.json", written atomically with complete file protection.
/// Files that cannot be read are reported and never overwritten by `load`, so an update with a newer format or a
/// damaged file never loses data. New fields of `Item` must be optional or decoded with a default, so old files still
/// load.
public struct JSONFileStore<Item: Codable & Identifiable> where Item.ID == UUID {
    public let directory: URL
    public let prefix: String

    public init(directory: URL, prefix: String = "item") {
        self.directory = directory
        self.prefix = prefix
    }

    /// Every readable item and the names of the files that could not be read.
    public func load() -> (items: [Item], broken: [String]) {
        let files = (try? FileManager.default.contentsOfDirectory(at: directory, includingPropertiesForKeys: nil)) ?? []
        var items: [Item] = []
        var broken: [String] = []
        for url in files.sorted(by: { $0.lastPathComponent < $1.lastPathComponent }) where url.lastPathComponent.hasPrefix(prefix + "-") && url.pathExtension == "json" {
            do {
                items.append(try decodeJSON(Item.self, from: Data(contentsOf: url)))
            } catch {
                broken.append(url.lastPathComponent)
            }
        }
        return (items, broken)
    }

    /// Writes an item, creating the folder when needed.
    public func save(_ item: Item) throws {
        try FileManager.default.createDirectory(at: directory, withIntermediateDirectories: true)
        try encodeJSON(item).write(to: file(item.id), options: [.atomic, .completeFileProtection])
    }

    /// Removes an item, nothing when it does not exist.
    public func delete(_ id: UUID) throws {
        if contains(id) {
            try FileManager.default.removeItem(at: file(id))
        }
    }

    /// True when a file exists for this id, also when it cannot be read.
    public func contains(_ id: UUID) -> Bool {
        FileManager.default.fileExists(atPath: file(id).path(percentEncoded: false))
    }

    /// The file of an id.
    public func file(_ id: UUID) -> URL {
        directory.appending(path: prefix + "-" + id.uuidString + ".json")
    }
}

/// The value in a single JSON file, nil when there is no file. A file that cannot be read is first copied to
/// "<name>.damaged.json", so the next `saveJSONFile` cannot overwrite what is left of it.
public func loadJSONFile<T: Decodable>(_ type: T.Type, from url: URL) -> T? {
    guard let data = try? Data(contentsOf: url) else { return nil }
    if let value = try? decodeJSON(type, from: data) {
        return value
    }
    let copy = damagedCopy(of: url)
    try? FileManager.default.removeItem(at: copy)
    try? FileManager.default.copyItem(at: url, to: copy)
    return nil
}

/// Writes a value to a single JSON file atomically, creating the folder when needed. The file is encrypted until the
/// first unlock after a restart, so a launch in the background while the device is locked still reads it and never
/// starts empty.
public func saveJSONFile<T: Encodable>(_ value: T, to url: URL) throws {
    try FileManager.default.createDirectory(at: url.deletingLastPathComponent(), withIntermediateDirectories: true)
    try encodeJSON(value).write(to: url, options: [.atomic, .completeFileProtectionUntilFirstUserAuthentication])
}

/// Where `loadJSONFile` keeps an unreadable file: "entries.json" becomes "entries.damaged.json".
public func damagedCopy(of url: URL) -> URL {
    url.deletingPathExtension().appendingPathExtension("damaged.json")
}
