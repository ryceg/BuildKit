import Foundation

public struct GitHubTokens: Codable, Sendable, Equatable {
    public let accessToken: String
    public let refreshToken: String?
    /// Nil for a token that does not expire.
    public let expiresAt: Date?

    public init(accessToken: String, refreshToken: String?, expiresAt: Date?) {
        self.accessToken = accessToken
        self.refreshToken = refreshToken
        self.expiresAt = expiresAt
    }
}

/// Where the sign-in is kept. Synchronous, so that nothing can come between reading a token and starting to renew it.
public protocol TokenStore: Sendable {
    func load() throws -> GitHubTokens?
    func save(_ tokens: GitHubTokens) throws
    func clear() throws
}

#if canImport(Security)
import Security

/// Keeps the sign-in in the Keychain, on this phone only: not in backups moved to another, nor in iCloud.
public struct KeychainTokenStore: TokenStore {
    private let service: String

    public init(clientID: String) { service = "BuildKit.GitHub.\(clientID)" }

    private var item: [String: Any] {
        [kSecClass as String: kSecClassGenericPassword, kSecAttrService as String: service, kSecAttrAccount as String: "tokens"]
    }

    public func load() throws -> GitHubTokens? {
        var query = item
        query[kSecReturnData as String] = true
        var found: CFTypeRef?
        let status = SecItemCopyMatching(query as CFDictionary, &found)
        if status == errSecItemNotFound { return nil }
        guard status == errSecSuccess, let data = found as? Data else { throw BuildKitError.storage }
        return try? JSONDecoder().decode(GitHubTokens.self, from: data)
    }

    public func save(_ tokens: GitHubTokens) throws {
        let values: [String: Any] = [
            kSecValueData as String: try JSONEncoder().encode(tokens),
            kSecAttrAccessible as String: kSecAttrAccessibleAfterFirstUnlockThisDeviceOnly,
        ]
        var status = SecItemUpdate(item as CFDictionary, values as CFDictionary)
        if status == errSecItemNotFound {
            status = SecItemAdd(item.merging(values) { $1 } as CFDictionary, nil)
        }
        guard status == errSecSuccess else { throw BuildKitError.storage }
    }

    public func clear() throws {
        let status = SecItemDelete(item as CFDictionary)
        guard status == errSecSuccess || status == errSecItemNotFound else { throw BuildKitError.storage }
    }
}
#endif
