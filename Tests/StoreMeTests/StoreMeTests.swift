//
//  StoreMeTests.swift
//  StoreMe
//

import Foundation
import Security
import Testing
@testable import StoreMe

// MARK: - Test Helpers

private enum TestKey: String, StorageKey {
    case name
    case age
    case user

    nonisolated var storageDestination: StorageDestination { .userDefaults }
}

private enum KeychainTestKey: String, StorageKey {
    case secret
    case token
    case credential

    nonisolated var storageDestination: StorageDestination { .keychain }
}

private struct TestUser: Sendable, Equatable {
    let name: String
    let age: Int
}

extension TestUser: nonisolated Codable {}

// MARK: - StoreMe UserDefaults Tests

@Suite("StoreMe – UserDefaults")
struct StoreMeUserDefaultsTests {
    private let store: StoreMe<TestKey>

    init() {
        let suiteName = "com.storeMe.tests.\(UUID().uuidString)"
        let defaults = UserDefaults(suiteName: suiteName)!
        store = StoreMe<TestKey>(defaults: defaults)
    }

    @Test("Save and load a String")
    func saveAndLoadString() async throws {
        try await store.saveWithThrowing("john", forKey: .name)
        let result = await store.load(String.self, forKey: .name)
        #expect(result == "john")
    }

    @Test("Save and load a Codable struct")
    func saveAndLoadCodable() async throws {
        let user = TestUser(name: "john", age: 30)
        try await store.saveWithThrowing(user, forKey: .user)
        let result = await store.load(TestUser.self, forKey: .user)
        #expect(result == user)
    }

    @Test("Save and load an Int")
    func saveAndLoadInt() async throws {
        try await store.saveWithThrowing(42, forKey: .age)
        let result = await store.load(Int.self, forKey: .age)
        #expect(result == 42)
    }

    @Test("Load returns nil when key does not exist")
    func loadReturnsNilWhenMissing() async {
        let result = await store.load(String.self, forKey: .name)
        #expect(result == nil)
    }

    @Test("Load with wrong type returns nil")
    func loadWrongTypeReturnsNil() async throws {
        try await store.saveWithThrowing("john", forKey: .name)
        let result = await store.load(Int.self, forKey: .name)
        #expect(result == nil)
    }

    @Test("Remove deletes the value")
    func removeDeletesValue() async throws {
        try await store.saveWithThrowing("john", forKey: .name)
        await store.remove(forKey: .name)
        let result = await store.load(String.self, forKey: .name)
        #expect(result == nil)
    }

    @Test("Exists returns true after save")
    func existsTrueAfterSave() async throws {
        try await store.saveWithThrowing("john", forKey: .name)
        let exists = await store.exists(forKey: .name)
        #expect(exists)
    }

    @Test("Exists returns false when empty")
    func existsFalseWhenEmpty() async {
        let exists = await store.exists(forKey: .name)
        #expect(!exists)
    }

    @Test("Exists returns false after remove")
    func existsFalseAfterRemove() async throws {
        try await store.saveWithThrowing("john", forKey: .name)
        await store.remove(forKey: .name)
        let exists = await store.exists(forKey: .name)
        #expect(!exists)
    }

    @Test("Overwrite replaces the previous value")
    func overwriteValue() async throws {
        try await store.saveWithThrowing("john", forKey: .name)
        try await store.saveWithThrowing("jane", forKey: .name)
        let result = await store.load(String.self, forKey: .name)
        #expect(result == "jane")
    }

    @Test("Multiple keys are independent")
    func multipleKeysIndependent() async throws {
        try await store.saveWithThrowing("john", forKey: .name)
        try await store.saveWithThrowing(25, forKey: .age)
        let name = await store.load(String.self, forKey: .name)
        let age = await store.load(Int.self, forKey: .age)
        #expect(name == "john")
        #expect(age == 25)
    }
}

// MARK: - Keychain Availability

private enum KeychainAvailability {
    nonisolated static var isAccessible: Bool {
        let probeKey = "com.storeMe.tests.probe"
        let query: [String: Any] = [
            kSecClass as String: kSecClassGenericPassword,
            kSecAttrService as String: probeKey,
            kSecAttrAccount as String: probeKey,
            kSecValueData as String: Data([0x00])
        ]
        let status = SecItemAdd(query as CFDictionary, nil)
        if status == errSecSuccess || status == errSecDuplicateItem {
            let deleteQuery: [String: Any] = [
                kSecClass as String: kSecClassGenericPassword,
                kSecAttrService as String: probeKey,
                kSecAttrAccount as String: probeKey
            ]
            SecItemDelete(deleteQuery as CFDictionary)
            return true
        }
        return false
    }
}

// MARK: - StoreMe Keychain Tests

@Suite(
    "StoreMe – Keychain",
    .serialized,
    .enabled(if: KeychainAvailability.isAccessible, "Keychain not accessible (missing entitlements)")
)
struct StoreMeKeychainTests {
    private let store: StoreMe<KeychainTestKey>

    init() async {
        store = StoreMe<KeychainTestKey>()
        // Clean slate before each test
        await store.remove(forKey: .secret)
        await store.remove(forKey: .token)
        await store.remove(forKey: .credential)
    }

    @Test("Save and load a String")
    func saveAndLoadString() async throws {
        try await store.saveWithThrowing("s3cret", forKey: .secret)
        let result = await store.load(String.self, forKey: .secret)
        #expect(result == "s3cret")
    }

    @Test("Save and load a Codable struct")
    func saveAndLoadCodable() async throws {
        let user = TestUser(name: "john", age: 30)
        try await store.saveWithThrowing(user, forKey: .credential)
        let result = await store.load(TestUser.self, forKey: .credential)
        #expect(result == user)
    }

    @Test("Load returns nil when key does not exist")
    func loadReturnsNilWhenMissing() async {
        let result = await store.load(String.self, forKey: .secret)
        #expect(result == nil)
    }

    @Test("Remove deletes the value")
    func removeDeletesValue() async throws {
        try await store.saveWithThrowing("s3cret", forKey: .secret)
        await store.remove(forKey: .secret)
        let result = await store.load(String.self, forKey: .secret)
        #expect(result == nil)
    }

    @Test("Exists returns true after save")
    func existsTrueAfterSave() async throws {
        try await store.saveWithThrowing("s3cret", forKey: .secret)
        let exists = await store.exists(forKey: .secret)
        #expect(exists)
    }

    @Test("Exists returns false when empty")
    func existsFalseWhenEmpty() async {
        let exists = await store.exists(forKey: .secret)
        #expect(!exists)
    }

    @Test("Exists returns false after remove")
    func existsFalseAfterRemove() async throws {
        try await store.saveWithThrowing("s3cret", forKey: .secret)
        await store.remove(forKey: .secret)
        let exists = await store.exists(forKey: .secret)
        #expect(!exists)
    }

    @Test("Overwrite replaces the previous value")
    func overwriteValue() async throws {
        try await store.saveWithThrowing("old", forKey: .secret)
        try await store.saveWithThrowing("new", forKey: .secret)
        let result = await store.load(String.self, forKey: .secret)
        #expect(result == "new")
    }

    @Test("Multiple keys are independent")
    func multipleKeysIndependent() async throws {
        try await store.saveWithThrowing("s3cret", forKey: .secret)
        try await store.saveWithThrowing("tk_123", forKey: .token)
        let secret = await store.load(String.self, forKey: .secret)
        let token = await store.load(String.self, forKey: .token)
        #expect(secret == "s3cret")
        #expect(token == "tk_123")
    }
}
