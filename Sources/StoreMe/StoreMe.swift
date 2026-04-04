//
//  StoreMe.swift
//  StoreMe
//

import Foundation

// MARK: - StoreMe

/// Public facade for persisting `Codable` values.
///
/// Each key defines its own `StorageDestination` (UserDefaults or Keychain).
/// Encode/decode is handled here; backends only deal with raw `Data`.
///
/// ```swift
/// enum SettingsKey: String, StorageKey {
///     case username
///     case authToken
///
///     var storageDestination: StorageDestination {
///         switch self {
///         case .username: .userDefaults
///         case .authToken: .keychain
///         }
///     }
/// }
///
/// let store = StoreMe<SettingsKey>()
/// try await store.saveWithThrowing("john", forKey: .username)
/// let name: String? = await store.load(String.self, forKey: .username)
/// ```
public actor StoreMe<Key: StorageKey> {
    private let userDefaultsBackend: UserDefaultsBackend
    private let keychainBackend: KeychainBackend
    private let encoder: JSONEncoder
    private let decoder: JSONDecoder

    public init(
        defaults: UserDefaults = .standard,
        encoder: JSONEncoder = JSONEncoder(),
        decoder: JSONDecoder = JSONDecoder()
    ) {
        self.userDefaultsBackend = UserDefaultsBackend(defaults: defaults)
        self.keychainBackend = KeychainBackend()
        self.encoder = encoder
        self.decoder = decoder
    }

    // MARK: - Save

    /// Encodes and saves a `Codable` value to the backend defined by the key.
    public func saveWithThrowing<T: Codable & Sendable>(_ value: T, forKey key: Key) throws {
        let data: Data
        do {
            data = try encoder.encode(value)
        } catch {
            throw StorageError.encodingFailed(error.localizedDescription)
        }
        switch key.storageDestination {
        case .userDefaults:
            userDefaultsBackend.save(data, forKey: key.rawValue)
        case .keychain:
            try keychainBackend.save(data, forKey: key.rawValue)
        }
    }

    // MARK: - Load

    /// Loads and decodes a `Codable` value. Returns `nil` if not found or decoding fails.
    public func load<T: Codable & Sendable>(_ type: T.Type, forKey key: Key) -> T? {
        let data: Data?
        switch key.storageDestination {
        case .userDefaults:
            data = userDefaultsBackend.load(forKey: key.rawValue)
        case .keychain:
            data = keychainBackend.load(forKey: key.rawValue)
        }
        guard let data else {
            return nil
        }
        return try? decoder.decode(T.self, from: data)
    }

    // MARK: - Remove

    /// Removes the value associated with the key.
    public func remove(forKey key: Key) {
        switch key.storageDestination {
        case .userDefaults:
            userDefaultsBackend.remove(forKey: key.rawValue)
        case .keychain:
            keychainBackend.remove(forKey: key.rawValue)
        }
    }

    // MARK: - Exists

    /// Returns `true` if a value exists for the key.
    public func exists(forKey key: Key) -> Bool {
        switch key.storageDestination {
        case .userDefaults:
            userDefaultsBackend.exists(forKey: key.rawValue)
        case .keychain:
            keychainBackend.exists(forKey: key.rawValue)
        }
    }
}
