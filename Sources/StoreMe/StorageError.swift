//
//  StorageError.swift
//  UserDefaultsStorage
//
//  Created by Yann Bonafons on 23/02/2026.
//

import Foundation

// MARK: - Storage Error

extension UserDefaultsStorage {
    public enum StorageError: LocalizedError {
        case noDataFound(key: String)
        case encodingFailed(Error)
        case decodingFailed(Error)
        
        public var errorDescription: String? {
            switch self {
            case .noDataFound(let key):
                return "No data found for key: \(key)"
            case .encodingFailed(let error):
                return "Encoding failed: \(error.localizedDescription)"
            case .decodingFailed(let error):
                return "Decoding failed: \(error.localizedDescription)"
            }
        }
    }
}
