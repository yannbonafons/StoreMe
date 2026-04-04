# StoreMe

## Requirements

- iOS 17+
- Swift 6.0
- Xcode 26+

## Installation

### Swift Package Manager

```swift
dependencies: [
    .package(url: "https://github.com/yannbonafons/StoreMe", from: "1.0.0")
]
```

## Quick Start

### 1. Define your keys

Each key is a `String` enum conforming to `StorageKey`. Each case defines its storage destination.

```swift
import StoreMe

enum SettingsKey: String, StorageKey {
    case username
    case authToken

    var storageDestination: StorageDestination {
        switch self {
        case .username: .userDefaults
        case .authToken: .keychain
        }
    }
}
```

### 2. Create a store

```swift
let store = StoreMe<SettingsKey>()
```

### 3. Use it

```swift
// Save
try await store.saveWithThrowing("john", forKey: .username)

// Load (returns nil if not found)
let name: String? = await store.load(String.self, forKey: .username)

// Check existence
let exists = await store.exists(forKey: .authToken)

// Remove
await store.remove(forKey: .username)
```

Any `Codable & Sendable` type can be saved:

```swift
struct UserProfile: Codable, Sendable {
    let name: String
    let age: Int
}

try await store.saveWithThrowing(UserProfile(name: "john", age: 30), forKey: .username)
let profile = await store.load(UserProfile.self, forKey: .username)
```

## Example App: StoreMeApp

Launch the Example app located into `Example/` folder for more explanation.

## License

MIT — see [LICENSE](LICENSE).
