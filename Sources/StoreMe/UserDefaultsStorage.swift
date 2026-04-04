//
//  StorageError.swift
//  UserDefaultsStorage
//
//  Created by Yann Bonafons on 23/02/2026.
//

import Foundation

public protocol StorageKey {
    var rawValue: String { get }
}

public protocol UserDefaultsStorageProtocol: Actor {
    func saveWithThrowing<T: Codable & Sendable>(_ value: T, forKey key: StorageKey) async throws
    func loadWithThrowing<T: Codable & Sendable>(_ type: T.Type, forKey key: StorageKey) async throws -> T
    func load<T: Codable & Sendable>(_ type: T.Type, forKey key: StorageKey) async -> T?
    func load<T: Codable & Sendable>(_ type: T.Type, forKey key: StorageKey, default defaultValue: T) async -> T
    func remove(forKey key: StorageKey) async
    func exists(forKey key: StorageKey) async -> Bool
}

actor UserDefaultsStorage: UserDefaultsStorageProtocol {
    private let defaults: UserDefaults
    private let encoder: JSONEncoder
    private let decoder: JSONDecoder
    
    init(defaults: UserDefaults = .standard,
         encoder: JSONEncoder = JSONEncoder(),
         decoder: JSONDecoder = JSONDecoder()) {
        self.defaults = defaults
        self.encoder = encoder
        self.decoder = decoder
    }
    
    // MARK: - Save
    /// Save a Codable value to UserDefaults
    func saveWithThrowing<T: Codable & Sendable>(_ value: T, forKey key: StorageKey) throws {
        let data = try encoder.encode(value)
        defaults.set(data, forKey: key.rawValue)
    }
    
    // MARK: - Load
    /// Load a Codable value from UserDefaults
    func loadWithThrowing<T: Codable & Sendable>(_ type: T.Type, forKey key: StorageKey) throws -> T {
        guard let data = defaults.data(forKey: key.rawValue) else {
            throw StorageError.noDataFound(key: key.rawValue)
        }
        return try decoder.decode(T.self, from: data)
    }
    
    /// Load a Codable value from UserDefaults with optional return
    func load<T: Codable & Sendable>(_ type: T.Type, forKey key: StorageKey) -> T? {
        try? loadWithThrowing(type, forKey: key)
    }
    
    /// Load a Codable value from UserDefaults with a default value
    func load<T: Codable & Sendable>(_ type: T.Type, forKey key: StorageKey, default defaultValue: T) -> T {
        (try? loadWithThrowing(type, forKey: key)) ?? defaultValue
    }
    
    // MARK: - Remove
    
    /// Remove a value from UserDefaults
    func remove(forKey key: StorageKey) {
        defaults.removeObject(forKey: key.rawValue)
    }
    
    /// Check if a key exists
    func exists(forKey key: StorageKey) -> Bool {
        defaults.object(forKey: key.rawValue) != nil
    }
    
    /// Remove all values (use with caution)
    func removeAll() {
        let dictionary = defaults.dictionaryRepresentation()
        dictionary.keys.forEach { key in
            defaults.removeObject(forKey: key)
        }
    }
}
