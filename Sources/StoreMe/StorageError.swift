//
//  StorageError.swift
//  StoreMe
//

import Foundation
import Security

// MARK: - StorageError

public enum StorageError: LocalizedError, Sendable {
    case noDataFound(key: String)
    case encodingFailed(String)
    case decodingFailed(String)
    case keychainError(status: Int32)

    public var errorDescription: String? {
        switch self {
        case .noDataFound(let key):
            return "No data found for key: \(key)"
        case .encodingFailed(let description):
            return "Encoding failed: \(description)"
        case .decodingFailed(let description):
            return "Decoding failed: \(description)"
        case .keychainError(let status):
            let message = SecCopyErrorMessageString(status, nil) as String? ?? "Unknown error"
            return "Keychain error: \(message) (status: \(status))"
        }
    }
}
