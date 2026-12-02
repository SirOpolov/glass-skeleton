import CryptoKit
import Foundation
import GlassCore

/// The start of a sealed text.
public let sealedPrefix = "sealed:"

/// A text sealed with AES-GCM as "sealed:<base64>", so a copied file alone does not reveal it. Empty and already
/// sealed texts stay as they are.
public func seal(_ text: String, _ key: SymmetricKey) throws -> String {
    guard !text.isEmpty, !text.hasPrefix(sealedPrefix), let combined = try AES.GCM.seal(Data(text.utf8), using: key).combined else { return text }
    return sealedPrefix + combined.base64EncodedString()
}

/// The text of a sealed value, any other text as it is, also one that only starts with "sealed:" but holds no sealed
/// data. Throws when a sealed value cannot be opened, so data is never loaded, and later saved, with a field silently
/// missing.
public func unseal(_ text: String, _ key: SymmetricKey?) throws -> String {
    guard text.hasPrefix(sealedPrefix), let data = Data(base64Encoded: String(text.dropFirst(sealedPrefix.count))), data.count > 28 else { return text }
    guard let key else {
        throw StorageError(glassText("A protected field could not be opened on this device."))
    }
    let plain = try AES.GCM.open(AES.GCM.SealedBox(combined: data), using: key)
    return String(decoding: plain, as: UTF8.self)
}

/// A 256 bit key kept in the Keychain under `account`, created on first use. It is readable after the first unlock
/// and travels with encrypted device backups, so a restored iPhone can still open its files. Nil without a Keychain.
public func keychainKey(_ keychain: Keychain, account: String = "field-key") -> SymmetricKey? {
    if let data = keychain.data(for: account), data.count == 32 {
        return SymmetricKey(data: data)
    }
    let key = SymmetricKey(size: .bits256)
    return keychain.set(key.withUnsafeBytes { Data($0) }, for: account) ? key : nil
}
