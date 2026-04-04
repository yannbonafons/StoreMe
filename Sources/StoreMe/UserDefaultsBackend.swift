//
//  UserDefaultsBackend.swift
//  StoreMe
//

import Foundation

// MARK: - UserDefaultsBackend

/// Internal backend for raw `Data` operations on `UserDefaults`.
struct UserDefaultsBackend: Sendable {
    nonisolated(unsafe) let defaults: UserDefaults

    nonisolated func save(_ data: Data, forKey key: String) {
        defaults.set(data, forKey: key)
    }

    nonisolated func load(forKey key: String) -> Data? {
        defaults.data(forKey: key)
    }

    nonisolated func remove(forKey key: String) {
        defaults.removeObject(forKey: key)
    }

    nonisolated func exists(forKey key: String) -> Bool {
        defaults.object(forKey: key) != nil
    }
}
