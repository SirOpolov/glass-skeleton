import CommonCrypto
import CryptoKit
import Foundation
import GlassCore

/// Data sealed with a password: AES-GCM with a key derived from the password by PBKDF2-SHA256 with `rounds` rounds
/// and a random `salt`. Without the password the file reveals nothing but its own format.
public struct SealedFile: Codable, Equatable {
    public var format = sealedFormat
    public var version = 1
    public var salt: Data
    public var rounds: Int
    public var box: Data
}

/// The shortest password a sealed file accepts.
public let minimumPasswordLength = 8

/// The messages of a new password and its repetition that cannot be used yet.
public func passwordErrors(_ password: String, _ repeated: String) -> [String] {
    var errors: [String] = []
    if password.count < minimumPasswordLength {
        errors.append(glassText("Use at least 8 characters."))
    }
    if password != repeated {
        errors.append(glassText("The passwords do not match."))
    }
    return errors
}

/// The 256 bit key of a password and salt after PBKDF2-SHA256.
public func passwordKey(_ password: String, salt: Data, rounds: Int) -> SymmetricKey {
    let secret = Array(password.utf8)
    var derived = [UInt8](repeating: 0, count: 32)
    _ = salt.withUnsafeBytes { saltBytes in
        CCKeyDerivationPBKDF(CCPBKDFAlgorithm(kCCPBKDF2), secret.map { Int8(bitPattern: $0) }, secret.count,
                             saltBytes.bindMemory(to: UInt8.self).baseAddress, salt.count,
                             CCPseudoRandomAlgorithm(kCCPRFHmacAlgSHA256), UInt32(rounds), &derived, derived.count)
    }
    return SymmetricKey(data: derived)
}

/// The format name of sealed files unless an app keeps its own.
public let sealedFormat = "glass-sealed"

/// The most PBKDF2 rounds `openSealed` accepts, so a crafted file cannot keep the device busy for hours.
public let maximumRounds = 5_000_000

/// `data` sealed with a password as `SealedFile` JSON with the format name `format`.
public func sealData(_ data: Data, password: String, rounds: Int = 600_000, format: String = sealedFormat) throws -> Data {
    let salt = Data((0..<16).map { _ in UInt8.random(in: .min ... .max) })
    guard let box = try AES.GCM.seal(data, using: passwordKey(password, salt: salt, rounds: rounds)).combined else {
        throw StorageError(glassText("The file could not be sealed."))
    }
    return try JSONEncoder().encode(SealedFile(format: format, salt: salt, rounds: rounds, box: box))
}

/// True when the data is a sealed file of `format` that needs a password.
public func isSealed(_ data: Data, format: String = sealedFormat) -> Bool {
    (try? JSONDecoder().decode(SealedFile.self, from: data))?.format == format
}

/// The data inside a sealed file of `format`. Throws for a wrong password, a damaged file or more than
/// `maximumRounds` rounds.
public func openSealed(_ data: Data, password: String, format: String = sealedFormat) throws -> Data {
    guard let sealed = try? JSONDecoder().decode(SealedFile.self, from: data), sealed.format == format else {
        throw StorageError(glassText("This is not a sealed file."))
    }
    guard (1...maximumRounds).contains(sealed.rounds) else {
        throw StorageError(glassText("Wrong password, or the file is damaged."))
    }
    do {
        return try AES.GCM.open(AES.GCM.SealedBox(combined: sealed.box), using: passwordKey(password, salt: sealed.salt, rounds: sealed.rounds))
    } catch {
        throw StorageError(glassText("Wrong password, or the file is damaged."))
    }
}

/// Writes data to a temporary file for `ShareLink` or the Files app, replacing an older file of the same name.
public func temporaryFile(_ data: Data, name: String) throws -> URL {
    let url = FileManager.default.temporaryDirectory.appending(path: name)
    try data.write(to: url, options: [.atomic, .completeFileProtection])
    return url
}
