import Foundation
import Security

/// Secrets of one service in the Keychain, readable after the first unlock of the iPhone.
public struct Keychain: Sendable {
    public let service: String

    public init(service: String) {
        self.service = service
    }

    /// Stores `data` under `account`, replacing what was there. False when the Keychain refused it.
    @discardableResult
    public func set(_ data: Data, for account: String) -> Bool {
        delete(account)
        var query = base(account)
        query[kSecAttrAccessible as String] = kSecAttrAccessibleAfterFirstUnlock
        query[kSecValueData as String] = data
        return SecItemAdd(query as CFDictionary, nil) == errSecSuccess
    }

    /// The data stored under `account`, nil when there is none.
    public func data(for account: String) -> Data? {
        var query = base(account)
        query[kSecReturnData as String] = true
        query[kSecMatchLimit as String] = kSecMatchLimitOne
        var result: AnyObject?
        guard SecItemCopyMatching(query as CFDictionary, &result) == errSecSuccess else { return nil }
        return result as? Data
    }

    /// Stores a text under `account`.
    @discardableResult
    public func set(_ text: String, for account: String) -> Bool {
        set(Data(text.utf8), for: account)
    }

    /// The text stored under `account`, nil when there is none.
    public func string(for account: String) -> String? {
        data(for: account).map { String(decoding: $0, as: UTF8.self) }
    }

    /// Removes what is stored under `account`.
    public func delete(_ account: String) {
        SecItemDelete(base(account) as CFDictionary)
    }

    private func base(_ account: String) -> [String: Any] {
        [
            kSecClass as String: kSecClassGenericPassword,
            kSecAttrService as String: service,
            kSecAttrAccount as String: account,
        ]
    }
}
