//
//  StorageKey.swift
//  StoreMe
//

// MARK: - StorageKey

/// Protocol for defining typed storage keys.
/// Conform with a `String` enum for automatic `rawValue` synthesis.
///
/// ```swift
/// enum MyKey: String, StorageKey {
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
/// ```
public protocol StorageKey: RawRepresentable, Sendable where RawValue == String {
    nonisolated var storageDestination: StorageDestination { get }
}

// MARK: - StorageDestination

public enum StorageDestination: Sendable {
    case userDefaults
    case keychain
}
